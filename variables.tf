variable "Environment" {
    description = "The environment for which the infrastructure is being provisioned (e.g., Dev, Staging, Prod)"
    type        = string
    default     = "Dev"
  
}
variable "bucket-name" {
  default = "my-static-website-bucket-1234509876"
  type = string
}