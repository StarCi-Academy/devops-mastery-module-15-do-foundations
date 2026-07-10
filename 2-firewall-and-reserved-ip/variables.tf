# variables.tf — parameterize name/region/tag to avoid collisions when many learners share one DO team.
variable "name_prefix" {
  description = "Prefix placed before droplet / firewall names to avoid collisions within one DO team."
  type        = string
  default     = "starci"
}

variable "region" {
  description = "Region to create the droplets and reserved IP (e.g. sgp1, nyc3, fra1). A reserved IP is bound to one region."
  type        = string
  default     = "sgp1"
}

variable "droplet_size" {
  description = "Droplet size slug. s-1vcpu-1gb is the cheapest size sufficient to run the lab."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "droplet_image" {
  description = "Image slug for the droplet. ubuntu-22-04-x64 is a common LTS."
  type        = string
  default     = "ubuntu-22-04-x64"
}

variable "web_tag" {
  description = "Name of the tag grouping the web droplets. The firewall applies rules by this tag instead of listing each droplet ID."
  type        = string
  default     = "starci-web"
}

variable "admin_ip_cidr" {
  description = "CIDR of the admin IP allowed to SSH (port 22). Default 0.0.0.0/0 ONLY so the lab runs — production must narrow to the real IP."
  type        = string
  default     = "0.0.0.0/0"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint of the SSH key added to the DO account (doctl compute ssh-key list). Leave empty to just create droplets to test the firewall."
  type        = string
  default     = ""
}
