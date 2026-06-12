# variables.tf — tham so hoa ten/region/tag de tranh trung khi nhieu hoc vien chung 1 team DO.
variable "name_prefix" {
  description = "Tien to dat truoc ten droplet / firewall de tranh trung trong cung mot team DO."
  type        = string
  default     = "starci"
}

variable "region" {
  description = "Region tao droplet va reserved IP (vd sgp1, nyc3, fra1). Reserved IP gan vao mot region."
  type        = string
  default     = "sgp1"
}

variable "droplet_size" {
  description = "Slug size cua droplet. s-1vcpu-1gb la size re nhat du chay lab."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "droplet_image" {
  description = "Image slug cho droplet. ubuntu-22-04-x64 la LTS pho bien."
  type        = string
  default     = "ubuntu-22-04-x64"
}

variable "web_tag" {
  description = "Ten tag gom nhom cac droplet web. Firewall ap rule theo tag nay thay vi liet ke tung droplet ID."
  type        = string
  default     = "starci-web"
}

variable "admin_ip_cidr" {
  description = "CIDR IP cua admin duoc phep SSH (port 22). Mac dinh 0.0.0.0/0 CHI de lab chay duoc — production phai thu hep ve IP that."
  type        = string
  default     = "0.0.0.0/0"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint cua SSH key da add vao tai khoan DO (doctl compute ssh-key list). De rong neu chi tao droplet de test firewall."
  type        = string
  default     = ""
}
