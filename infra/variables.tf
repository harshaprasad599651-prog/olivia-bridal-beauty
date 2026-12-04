variable "project_name" {
  description = "Short name used in resource names."
  type        = string
  default     = "olivia"
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be \"dev\" or \"prod\"."
  }
}

variable "location" {
  description = "Azure region. Azure for Students subscriptions only allow some regions; change this if a policy blocks it."
  type        = string
  default     = "centralindia"
}

variable "image_tag" {
  description = "Tag of the olivia-backend and olivia-frontend images in the container registry."
  type        = string
  default     = "latest"
}

# --- Secrets: pass via TF_VAR_mongodb_uri / TF_VAR_jwt_secret or secrets.tfvars (git-ignored) ---

variable "mongodb_uri" {
  description = "MongoDB Atlas connection string."
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "Secret used to sign JWTs. Use a long random value."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.jwt_secret) >= 32
    error_message = "jwt_secret must be at least 32 characters (try: openssl rand -base64 48)."
  }
}

# --- Scaling ---

variable "backend_min_replicas" {
  description = "Minimum backend replicas. 0 lets it scale to zero (cheapest, slower first request)."
  type        = number
  default     = 0
}

variable "backend_max_replicas" {
  type    = number
  default = 2
}

variable "frontend_min_replicas" {
  type    = number
  default = 0
}

variable "frontend_max_replicas" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
