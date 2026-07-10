# main.tf — Cloud Firewall (inbound/outbound by tag + droplet) + Reserved IP (failover).
#
# Dependency graph:
#   tag(web) ----> droplet(primary, secondary)  <---- firewall (attached by TAG)
#   droplet(primary) <---- reserved_ip_assignment <---- reserved_ip
# Failover = change droplet_id in reserved_ip_assignment from primary to secondary.

# Tag grouping the web droplets. The firewall applies rules by this tag -> adding a new
# droplet to the tag is AUTOMATICALLY protected by the firewall, with NO firewall edit.
resource "digitalocean_tag" "web" {
  name = var.web_tag
}

# Two droplets sharing the web tag: one primary (holds the reserved IP), one secondary (hot standby).
# ssh_keys stays empty when no fingerprint is passed — the droplet still creates fine to test the firewall.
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

# Cloud Firewall: ONE single resource holding both inbound and outbound rules.
# Attached to droplets by TAGS (not a droplet_ids list) -> protects both primary and
# secondary, and any new droplet carrying the web tag later is applied automatically.
resource "digitalocean_firewall" "web" {
  name = "${var.name_prefix}-web-fw"

  # Attach firewall by tag instead of droplet_ids: rules are not tied to any single droplet lifecycle.
  tags = [digitalocean_tag.web.id]

  # --- INBOUND: default-deny, open only required ports ---

  # SSH (22) from admin CIDR only. In production narrow admin_ip_cidr to the real IP.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = [var.admin_ip_cidr]
  }

  # HTTP (80) from anywhere — this is a public web server.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # HTTPS (443) from anywhere.
  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # Internal traffic among droplets sharing the web tag (e.g. healthcheck, gossip):
  # source is source_tags = this web tag -> no need to know each other's IPs.
  inbound_rule {
    protocol    = "tcp"
    port_range  = "1-65535"
    source_tags = [digitalocean_tag.web.id]
  }

  # --- OUTBOUND: allow outbound for package updates / API calls ---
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

# Reserved IP: a fixed public IPv4, placed in one region. Do NOT bind a droplet here
# in this resource — leave the binding to a separate assignment resource (for easy failover).
resource "digitalocean_reserved_ip" "web" {
  region = var.region
}

# Reserved IP assignment: split out so FAILOVER only needs to change one droplet_id line
# (primary -> secondary) WITHOUT destroying/re-creating the reserved IP itself.
# Do not set droplet_id on both digitalocean_reserved_ip and here at the same time.
resource "digitalocean_reserved_ip_assignment" "web" {
  ip_address = digitalocean_reserved_ip.web.ip_address
  droplet_id = digitalocean_droplet.primary.id
}
