# variables.tf — parameterize name/region/CIDR to avoid clashes when many students share one DO team.
variable "name_prefix" {
  description = "Prefix placed before the VPC / droplet name to avoid clashes within the same DO team."
  type        = string
  default     = "starci"
}

variable "region" {
  description = "Region slug for the VPC and droplets (e.g. nyc3, sgp1). A DO VPC is PER-REGION: one VPC exists in exactly one region."
  type        = string
  default     = "sgp1"
}

variable "vpc_ip_range" {
  description = "Private IP range of the VPC in CIDR notation (RFC1918). Per the Registry: no larger than /16 and no smaller than /24, non-overlapping with other VPCs in the same account."
  type        = string
  default     = "10.20.0.0/24"
}

variable "droplet_size" {
  description = "Droplet size slug. s-1vcpu-1gb is the smallest size (~$6/month ~ $0.009/h), enough for the lab."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "droplet_image" {
  description = "OS image slug for the droplet."
  type        = string
  default     = "ubuntu-24-04-x64"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint of an SSH key already imported into DO (from a previous lesson). Leave empty to skip attaching an SSH key when only running fmt/validate offline."
  type        = string
  default     = ""
}
