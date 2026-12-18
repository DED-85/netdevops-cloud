# ECR image repository + a lifecycle rule that removes old images.
# Called by: envs/lab/main.tf (module "ecr")

# 1) The repository
resource "aws_ecr_repository" "ded-ecr" {
  name                 = var.ecr_repo_name
  image_tag_mutability = "MUTABLE" # a tag may be pushed again (lab)
  force_delete         = true      # destroy works even if images are left (lab)

  image_scanning_configuration {
    scan_on_push = true # vulnerability scan for every new image
  }

  encryption_configuration {
    encryption_type = "AES256" # images are encrypted at rest
  }

  tags = var.common_tags
}

# 2) Lifecycle: keep the newest 10 images, expire the rest
resource "aws_ecr_lifecycle_policy" "ded-ecr-cleanup" {
  repository = aws_ecr_repository.ded-ecr.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the newest 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}
