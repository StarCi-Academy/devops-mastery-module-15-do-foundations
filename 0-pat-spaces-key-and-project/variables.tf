# variables.tf — tham so hoa ten/region de tranh trung khi nhieu hoc vien chung 1 team.
variable "name_prefix" {
  description = "Tien to dat truoc ten project / bucket / Spaces key de tranh trung trong cung mot team DO."
  type        = string
  default     = "starci"
}

variable "spaces_region" {
  description = "Region cua Spaces bucket (vd nyc3, sgp1). Spaces la object storage tuong thich S3 API."
  type        = string
  default     = "sgp1"
}

variable "project_environment" {
  description = "Giai doan trien khai cua project. DO chi cho 3 gia tri: Development, Staging, Production."
  type        = string
  default     = "Development"
}
