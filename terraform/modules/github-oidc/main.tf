# GitHub Actions -> AWS without stored keys (OIDC).
# Called by: envs/lab/main.tf (module "github-oidc")

# 1) Identity provider: AWS trusts tokens issued by GitHub Actions
resource "aws_iam_openid_connect_provider" "ded-github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  tags           = var.common_tags
}

# 2) Role: only the main branch of github_repo may assume it
resource "aws_iam_role" "ded-github-ci" {
  name = "netdevops-github-ci"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.ded-github.arn }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:ref:refs/heads/main"
        }
      }
    }]
  })

  tags = var.common_tags
}

# 3) Permissions: log in to ECR and push to ONE repository only (least privilege)
resource "aws_iam_role_policy" "ded-github-ecr-push" {
  name = "ecr-push"
  role = aws_iam_role.ded-github-ci.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:BatchGetImage"
        ]
        Resource = var.ecr_repo_arn
      }
    ]
  })
}
