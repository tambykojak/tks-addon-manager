variable "repository_name" {
  description = "Name of the ECR repository that holds the web app image."
  type        = string
  default     = "tkam-web"
}

variable "github_repository" {
  description = "GitHub repository (owner/name) allowed to push images."
  type        = string
  default     = "tambykojak/tks-addon-manager"
}

variable "untagged_expiry_days" {
  description = "Days before untagged images are expired."
  type        = number
  default     = 7
}

variable "tagged_image_limit" {
  description = "Number of most recent tagged images to keep."
  type        = number
  default     = 20
}
