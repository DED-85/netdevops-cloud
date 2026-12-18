# netdevops-cloud

Infrastructure for the **NetDevOps demo**: an AWS lab where a demo copy of my network automation tool runs on Kubernetes with fake data.

Everything is code: **Terraform** builds AWS, a **Helm** chart deploys the app, and the app repository's **GitHub Actions** pipeline (lint, ~900 tests, gitleaks) pushes images to ECR through **OIDC** (no stored AWS keys).

## The tool

A web tool I built and run in production at an ISP: **800+ access switches** (Cisco / HP / Eltex), core routers and GPON OLTs. Stack: Python, Django, Celery + Redis, PostgreSQL, Netmiko, Ansible, Docker.
The source code is private; I am happy to walk through it in an interview. The screenshots below are from the demo copy: **fake data only** (`198.18.0.0/15`, `DEMO-*` names), it never connects to a real device.

![Home: Switch_L2, Core_Devices, OLT](docs/img/tool-home.png)

**Core_Devices → Health** - every 5 min: link load, PPPoE sessions, CPU/RAM, BGP, LAG, NAT, optics; 24 h history, Excel export, maintenance mode (no alarms during planned work).

![Core health](docs/img/tool-core-health.png)

**Core_Devices → Topology** - built nightly from CDP/LLDP; LAG links are thick, a lost or new link goes to Telegram.

![Core topology](docs/img/tool-core-topology.png)

**Switch_L2 → Smart config** - bulk VLAN / preset changes on many switches: preview first, then a pilot on 3 switches, the rest only if 3/3 are verified; uplink ports are locked.

![Smart config](docs/img/tool-l2-smart-config.png)

**Switch_L2 → Changes** - night-vs-night config diff of every switch from the nightly backups.

![Changes](docs/img/tool-l2-changes.png)

Also: nightly config backup + full-text search, DHCP snooping monitor and a rogue-DHCP hunter that traces the MAC and shuts the access port (with strict safety rules), compliance rules, syslog, live multi-terminal in the browser, roles and an audit log.

## Architecture

```mermaid
flowchart LR
  dev["git push (app repo, private)"] --> gha["GitHub Actions: lint, ~900 tests, gitleaks"]
  gha -- "OIDC role" --> ecr[("ECR: netdevops-demo:sha")]
  subgraph aws["AWS eu-central-1"]
    s3[("S3 state + lock file")]
    ecr
    subgraph vpc["VPC 10.20.0.0/16, 2 AZ"]
      subgraph eks["EKS 1.35, 2 nodes"]
        web["web: Django + gunicorn"] --> pg[("postgres")]
        web --> rd[("redis")]
      end
      elb["AWS load balancer"]
    end
  end
  ecr --> web
  elb --> web
  user["browser"] --> elb
```

| Part | What | Lives |
| --- | --- | --- |
| `terraform/modules/s3-backend` | state bucket: versioned, encrypted, no public access | always |
| `terraform/modules/vpc` | VPC across 2 AZs, public + private subnets, **no NAT** (cost) | always |
| `terraform/modules/ecr` | image registry, scan on push, keeps the newest 10 images | always |
| `terraform/modules/github-oidc` | OIDC provider + CI role: only `main` of the app repo, push to one ECR repo | always |
| `terraform/modules/eks` | EKS 1.35, 2 × `m7i-flex.large`, core add-ons | **only during a demo** |
| `terraform/envs/lab` | wires the modules together (module outputs → inputs) | — |
| `helm/netdevops-demo` | Postgres, Redis, web (readiness probe), LoadBalancer service | during a demo |
| `k8s/01-namespace.yaml` | the namespace | during a demo |

The permanent part costs under 1 USD/month. EKS and the load balancer run only for a demo (~0.25 USD/hour) and are destroyed afterwards.

## Design choices

- **Modules + one environment folder**: each module is a closed box (variables → resources → outputs); `envs/lab` only wires them. A `prod` folder would reuse the same modules.
- **Remote state** in S3 with the native lock file (`use_lockfile`), no DynamoDB table.
- **No account ID in Git**: the bucket name is passed with `backend.hcl` and `terraform.tfvars` (both git-ignored); the image repository is read from `terraform output` at install time.
- **OIDC instead of keys**: the role's trust policy matches the token subject exactly. GitHub now puts immutable IDs into it (`repo:owner@id/repo@id:ref:refs/heads/main`), which also protects against a deleted and re-created repo with the same name.
- **Least privilege**: the CI role can log in to ECR and push to one repository, nothing else.
- **No NAT gateway**: nodes sit in public subnets for the lab; production would use private subnets with NAT or VPC endpoints.

## Use

Requirements: Terraform ≥ 1.10, AWS CLI v2 (`aws login`), kubectl, Helm, an AWS account.

```bash
# once per machine
cd terraform/envs/lab
cp backend.hcl.example backend.hcl            # fill in the state bucket name
cp terraform.tfvars.example terraform.tfvars  # same name
terraform init -backend-config=backend.hcl
```

**Bring the demo up** (~25 min, most of it EKS):

```bash
aws login
cd terraform/envs/lab
terraform plan          # expect: N to add, 0 to change, 0 to destroy
terraform apply
aws eks update-kubeconfig --name netdevops-lab-eks --region eu-central-1
kubectl get nodes       # 2 x Ready

kubectl apply -f ../../../k8s/01-namespace.yaml
kubectl create secret generic netdevops-demo-env -n netdevops-demo --from-env-file=<app repo>/demo/.env.demo
kubectl create configmap netdevops-demo-inventory -n netdevops-demo --from-file=<app repo>/demo/private/core/

helm install netdevops-demo ../../../helm/netdevops-demo -n netdevops-demo \
  --set image.repository=$(terraform output -raw ecr_repo_url) \
  --set image.tag=<commit sha of a green CI build>

kubectl get pods -n netdevops-demo -w        # postgres, redis, web: 1/1 Running
kubectl get svc web -n netdevops-demo        # EXTERNAL-IP = the link (http://)
```

**Tear it down** (order matters: the load balancer belongs to Kubernetes, not Terraform):

```bash
helm uninstall netdevops-demo -n netdevops-demo
kubectl get svc -n netdevops-demo            # wait until web is gone
terraform destroy -target=module.eks
aws elb describe-load-balancers --region eu-central-1 --query "LoadBalancerDescriptions[].DNSName"   # []
```

**Upgrade / roll back**: `helm upgrade ... --set image.tag=<new sha>`, `helm history`, `helm rollback netdevops-demo <revision>`.

## Lessons from building it

- AWS Free plan accounts only allow some instance types: a node group with `t3.medium` hung in "creating" with no error; `m7i-flex.large` worked.
- Uninstall Helm before destroying EKS, or the load balancer is orphaned.
- GitHub's OIDC subject now contains owner and repository IDs; a trust policy written for `repo:owner/name:...` is denied. Printing the token claims (not the token) in a debug step showed it.
