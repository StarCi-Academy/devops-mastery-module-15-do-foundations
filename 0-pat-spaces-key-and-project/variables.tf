# variables.tf — parameterize name/region to avoid clashes when many students share one team.
variable "name_prefix" {
  description = "Prefix placed before the project / bucket / Spaces key names to avoid clashes within the same DO team."
  type        = string
  default     = "starci"
}

variable "spaces_region" {
  description = "Region of the Spaces bucket (e.g. nyc3, sgp1). Spaces is S3-compatible object storage."
  type        = string
  default     = "sgp1"
}

variable "project_environment" {
  description = "Deployment stage of the project. DO allows only 3 values: Development, Staging, Production."
  type        = string
  default     = "Development"
}
