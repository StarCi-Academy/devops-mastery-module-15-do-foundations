# main.tf — Cloud Firewall (inbound/outbound theo tag + droplet) + Reserved IP (failover).
#
# Cay phu thuoc:
#   tag(web) ----> droplet(primary, secondary)  <---- firewall (gan theo TAG)
#   droplet(primary) <---- reserved_ip_assignment <---- reserved_ip
# Failover = doi droplet_id trong reserved_ip_assignment tu primary sang secondary.

# Tag gom nhom droplet web. Firewall se ap rule theo tag nay -> them droplet moi
# vao tag la TU DONG duoc firewall bao ve, KHONG phai sua firewall.
resource "digitalocean_tag" "web" {
  name = var.web_tag
}

# Hai droplet cung tag web: mot primary (giu reserved IP), mot secondary (hot standby).
# ssh_keys de rong neu khong truyen fingerprint — droplet van tao duoc de test firewall.
resource "digitalocean_droplet" "primary" {
  name     = "${var.name_prefix}-web-primary"
  region   = var.region
  size     = var.droplet_size
  image    = var.droplet_image
  tags     = [digitalocean_tag.web.id]
  ssh_keys = var.ssh_key_fingerprint == "" ? [] : [var.ssh_key_fingerprint]
}

resource "digitalocean_droplet" "secondary" {
  name     = "${var.name_prefix}-web-secondary"
  region   = var.region
  size     = var.droplet_size
  image    = var.droplet_image
  tags     = [digitalocean_tag.web.id]
  ssh_keys = var.ssh_key_fingerprint == "" ? [] : [var.ssh_key_fingerprint]
}

# Cloud Firewall: mot resource DUY NHAT gom inbound + outbound rule.
# Gan vao droplet theo TAGS (khong liet ke droplet_ids) -> bao ve ca primary lan
# secondary, va moi droplet moi mang tag web sau nay cung tu dong duoc ap.
resource "digitalocean_firewall" "web" {
  name = "${var.name_prefix}-web-fw"

  # Gan firewall theo tag thay vi droplet_ids: rule khong phu thuoc vong doi tung droplet.
  tags = [digitalocean_tag.web.id]

  # --- INBOUND: default-deny, chi mo dung cong can ---

  # SSH (22) chi tu CIDR admin. Production phai thu hep admin_ip_cidr ve IP that.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = [var.admin_ip_cidr]
  }

  # HTTP (80) tu moi noi — day la web public.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # HTTPS (443) tu moi noi.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # Traffic noi bo giua cac droplet cung tag web (vd healthcheck, gossip):
  # nguon la source_tags = chinh tag web -> khong can biet IP cua nhau.
  inbound_rule {
    protocol    = "tcp"
    port_range  = "1-65535"
    source_tags = [digitalocean_tag.web.id]
  }

  # --- OUTBOUND: cho phep ra ngoai de update goi / goi API ---
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "53"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

# Reserved IP: mot public IPv4 co dinh, dat o mot region. KHONG gan droplet ngay
# trong resource nay — de viec gan cho resource assignment rieng (de failover).
resource "digitalocean_reserved_ip" "web" {
  region = var.region
}

# Reserved IP assignment: tach rieng de FAILOVER chi can doi mot dong droplet_id
# (primary -> secondary) ma KHONG phai destroy/re-create chinh reserved IP.
# Khong duoc dong thoi set droplet_id tren digitalocean_reserved_ip va o day.
resource "digitalocean_reserved_ip_assignment" "web" {
  ip_address = digitalocean_reserved_ip.web.ip_address
  droplet_id = digitalocean_droplet.primary.id
}
