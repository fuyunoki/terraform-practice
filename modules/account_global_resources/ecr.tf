locals {
  name_prefix = "${var.service_name}-${var.account_name}"
}

# NOTE: ECR は「アカウントに 1 つあれば足りる」リソースなので envs/ ではなく accounts/ で管理する。
#       同じアカウントに同居する msdev / xldev / uatdev が同じリポジトリを共有する。
resource "aws_ecr_repository" "main" {
  for_each = toset(var.ecr_repositories)

  name                 = "${var.service_name}/${each.value}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "main" {
  for_each = aws_ecr_repository.main

  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "keep last ${var.ecr_image_retention_count} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.ecr_image_retention_count
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
