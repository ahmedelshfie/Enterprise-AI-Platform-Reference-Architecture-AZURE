variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID"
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

variable "primary_location" {
  description = "Primary Azure region"
  type        = string
  default     = "East US"
}

variable "dr_location" {
  description = "DR Azure region"
  type        = string
  default     = "Brazil South"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default = {
    managed_by = "terraform"
    workload   = "enterprise-ai-platform"
  }
}
