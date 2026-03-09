variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "enterprise-ai"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default = {
    managed_by = "terraform"
    workload   = "enterprise-ai-platform"
  }
}