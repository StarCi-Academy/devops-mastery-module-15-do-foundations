# providers.tf — DigitalOcean VPC & network isolation.
# Bai nay day SU THAT trung thuc: networking cua DO DON GIAN HON AWS/GCP/Azure nhieu.
#   - DO KHONG co subnet rieng, KHONG co Availability Zone tach biet, KHONG co route table
#     thu cong, KHONG co Internet Gateway / NAT Gateway resource, KHONG co network ACL.
#   - VPC cua DO = MOT private network per-region voi DUY NHAT mot CIDR. Het.
#   - "Network isolation" cua DO = dat resource vao cung mot VPC; muon ngan traffic thi
#     dung Cloud Firewall (bai sau), KHONG phai subnet/route table nhu AWS.
#   - It knob hon = it cho ban vao chan hon, nhung cung it lop dieu chinh fine-grained hon.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# Provider doc token tu bien moi truong DIGITALOCEAN_TOKEN (PAT control-plane), KHONG hardcode.
# Tao/sua VPC + droplet CHI can token nay — KHONG can Spaces key (Spaces key chi cho object storage).
provider "digitalocean" {
  # token <- DIGITALOCEAN_TOKEN (xem README).
}
