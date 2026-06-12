# variables.tf — tham so hoa ten/region/CIDR de tranh trung khi nhieu hoc vien chung 1 team DO.
variable "name_prefix" {
  description = "Tien to dat truoc ten VPC / droplet de tranh trung trong cung mot team DO."
  type        = string
  default     = "starci"
}

variable "region" {
  description = "Region slug cua VPC va droplet (vd nyc3, sgp1). VPC cua DO la PER-REGION: mot VPC chi ton tai trong dung mot region."
  type        = string
  default     = "sgp1"
}

variable "vpc_ip_range" {
  description = "Dai IP private cua VPC theo CIDR (RFC1918). Theo Registry: KHONG lon hon /16 va KHONG nho hon /24, KHONG overlap voi VPC khac cung account."
  type        = string
  default     = "10.20.0.0/24"
}

variable "droplet_size" {
  description = "Slug size cua droplet. s-1vcpu-1gb la size nho nhat (~$6/thang ~ $0.009/h) du cho lab."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "droplet_image" {
  description = "Slug image OS cho droplet."
  type        = string
  default     = "ubuntu-24-04-x64"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint cua SSH key da import vao DO (tu lesson truoc). De rong de skip gan SSH key khi chi chay fmt/validate offline."
  type        = string
  default     = ""
}
