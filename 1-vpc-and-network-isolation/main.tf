# =========================================================================
# DO NETWORK ISOLATION — SU THAT trung thuc doi chieu voi AWS VPC:
#   - DO VPC = MOT private network per-region voi DUY NHAT mot CIDR. Het.
#   - KHONG co subnet rieng: moi resource trong VPC dung chung dai IP cua VPC.
#   - KHONG co Availability Zone tach biet de chia subnet theo AZ nhu AWS.
#   - KHONG co route table thu cong / Internet Gateway / NAT Gateway resource:
#     moi droplet co san NIC public (eth0) de ra internet, va NIC private (eth1)
#     de noi nhau trong VPC. DO tu lo routing — ban KHONG khai bao route.
#   - "Network isolation" = dat resource vao cung VPC; chan traffic = Cloud Firewall (bai sau).
# =========================================================================

# -------------------------------------------------------------------------
# DEFAULT VPC (data source) — MOI region cua DO co san MOT default VPC.
# Bat ky droplet nao KHONG chi dinh vpc_uuid se roi vao default VPC cua region do.
# Ta doc no qua data source de QUAN SAT: attribute `default = true` va xem CIDR
# ma DO tu cap (thuong /20). Day la doi chieu voi VPC tu tao ben duoi.
# -------------------------------------------------------------------------
data "digitalocean_vpc" "default" {
  # Truyen `region` -> data source tra ve DEFAULT VPC cua region do (theo Registry).
  region = var.region
}

# -------------------------------------------------------------------------
# CUSTOM VPC — VPC tu tao voi CIDR do MINH chon. Theo Registry resource
# digitalocean_vpc: chi co 4 argument (name, region Required; description,
# ip_range Optional). KHONG he co subnet block, KHONG az, KHONG route — vi DO
# khong co cac khai niem do o tang VPC.
#   - name     (Required): duy nhat trong account, chi alphanumeric/dash/period.
#   - region   (Required): VPC la per-region, khong cross-region.
#   - ip_range (Optional): neu BO TRONG, DO TU cap mot dai khong overlap. O day ta
#                          chi dinh tuong minh /24 de kiem soat dia chi. RFC1918,
#                          khong lon hon /16, khong nho hon /24.
#   - description (Optional): mo ta tu do <= 255 ky tu.
# -------------------------------------------------------------------------
resource "digitalocean_vpc" "lab" {
  name        = "${var.name_prefix}-lab-vpc"
  region      = var.region
  ip_range    = var.vpc_ip_range
  description = "Lab VPC for network isolation lesson — private 10.20.0.0/24 per-region."
}

# -------------------------------------------------------------------------
# 2 DROPLET trong CUSTOM VPC — gan vao VPC qua argument `vpc_uuid` (theo Registry
# resource digitalocean_droplet). Day la CACH DUY NHAT de isolate network o DO:
# tham chieu vpc_uuid = digitalocean_vpc.lab.id. Hai droplet cung VPC se noi nhau
# qua private IP (eth1) ma KHONG di qua internet.
#   - vpc_uuid: neu BO TRONG, droplet roi vao DEFAULT VPC cua region (xem data source).
#   - ipv4_address_private (export): private IP DO cap trong dai cua VPC.
# Luu y: ssh_keys chi gan khi co fingerprint (cho phep fmt/validate offline khi rong).
# -------------------------------------------------------------------------
resource "digitalocean_droplet" "web" {
  count = 2

  name     = "${var.name_prefix}-web-${count.index + 1}"
  region   = var.region
  size     = var.droplet_size
  image    = var.droplet_image
  vpc_uuid = digitalocean_vpc.lab.id

  ssh_keys = var.ssh_key_fingerprint == "" ? [] : [var.ssh_key_fingerprint]

  tags = ["starci-lab", "role:web"]
}
