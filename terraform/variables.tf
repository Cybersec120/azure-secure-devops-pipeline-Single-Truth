variable "location" {
  description = "Primary Azure region"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment identifier"
  type        = string
  default     = "prod"
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version"
  type        = string
  default     = "1.29"
}

variable "aks_node_count" {
  description = "System node pool count"
  type        = number
  default     = 2
}

variable "aks_vm_size" {
  description = "AKS node VM size"
  type        = string
  default     = "Standard_D2s_v5"
}

variable "github_org" {
  description = "GitHub org or username"
  type        = string
  default     = "Cybersec120"
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = "azure-secure-devops-pipeline"
}

variable "alert_email" {
  description = "Email for monitoring alerts"
  type        = string
  sensitive   = true
}
