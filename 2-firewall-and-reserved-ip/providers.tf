# providers.tf — DigitalOcean foundations: Cloud Firewall + Reserved IP.
# Bai nay day SU THAT trung thuc ve DO so voi AWS/GCP/Azure:
#   - Network access control cua DO = Cloud Firewall: mot resource DUY NHAT gom
#     inbound_rule + outbound_rule, gan vao droplet theo droplet_ids HOAC tags.
#     KHONG co Security Group + NACL hai tang nhu AWS, KHONG co NSG + ASG nhu Azure.
#   - Reserved IP (truoc goi floating IP) = mot public IPv4 CO DINH, re-assign
#     duoc giua cac droplet de lam failover — KHONG can xin IP moi.
#   - It knob hon = it cho ban vao chan hon: firewall DO default-deny inbound,
#     allow-all outbound; ban chi mo dung cong can.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# Provider doc credential tu bien moi truong, KHONG hardcode trong .tf:
#   - token <- DIGITALOCEAN_TOKEN  (PAT control-plane, BAT BUOC cho moi resource).
# Luong fmt/validate/init chi tai plugin provider, KHONG goi DO va KHONG ton tien.
# Chi terraform apply moi tao droplet + firewall + reserved IP that va can token.
provider "digitalocean" {
  # token doc tu env DIGITALOCEAN_TOKEN (xem README).
}
