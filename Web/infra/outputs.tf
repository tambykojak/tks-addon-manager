output "repository_url" {
  description = "ECR repository URL for the web app image."
  value       = aws_ecr_repository.web.repository_url
}

output "repository_arn" {
  description = "ECR repository ARN, for ECS task execution role policies."
  value       = aws_ecr_repository.web.arn
}

output "github_actions_role_arn" {
  description = "Role the image build workflow assumes through GitHub OIDC."
  value       = aws_iam_role.github_actions.arn
}
