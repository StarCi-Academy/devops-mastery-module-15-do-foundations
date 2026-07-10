# =========================================================================
# DO NETWORK ISOLATION — the honest truth compared to an AWS VPC:
#   - A DO VPC = ONE per-region private network with exactly ONE CIDR. That's it.
#   - NO separate subnet: every resource in the VPC shares the VPC's IP range.
#   - NO separate Availability Zone to split subnets by AZ like AWS.
#   - NO manual route table / Internet Gateway / NAT Gateway resource:
#     every droplet gets a public NIC (eth0) for the internet and a private NIC (eth1)
#     to talk inside the VPC. DO handles routing — you do NOT declare routes.
#   - "Network isolation" = put resources in the same VPC; blocking traffic = Cloud Firewall (later lesson).
# =========================================================================

# EVERY DO region has ONE default VPC. A droplet that does NOT specify vpc_uuid
# will land in this default VPC. Passing `region` -> data source returns the default VPC.
data "digitalocean_vpc" "default" {
  region = var.region
}

# -------------------------------------------------------------------------
# CUSTOM VPC — a VPC created with a CIDR YOU choose. Per the Registry resource
# digitalocean_vpc: only 4 arguments (name, region Required; description,
# ip_range Optional). NO subnet block, NO az, NO route — because DO has none
# of those concepts at the VPC layer.
#   - name     (Required): unique within the account, only alphanumeric/dash/period.
#   - region   (Required): a VPC is per-region, not cross-region.
#   - ip_range (Optional): if OMITTED, DO auto-assigns a non-overlapping range. Here we
#                          set /24 explicitly to control addressing. RFC1918,
#                          no larger than /16, no smaller than /24.
#   - description (Optional): free-form text <= 255 characters.
# -------------------------------------------------------------------------
resource "digitalocean_vpc" "lab" {
  name        = "${var.name_prefix}-lab-vpc"
  region      = var.region
  ip_range    = var.vpc_ip_range
  description = "Lab VPC for network isolation lesson — private 10.20.0.0/24 per-region."
}

# -------------------------------------------------------------------------
# 2 DROPLETS in the CUSTOM VPC — attached to the VPC via the `vpc_uuid` argument
# (per the Registry resource digitalocean_droplet). This is the ONLY way to isolate
# a network on DO: reference vpc_uuid = digitalocean_vpc.lab.id. Two droplets in the
# same VPC talk over their private IP (eth1) WITHOUT crossing the internet.
#   - vpc_uuid: if OMITTED, the droplet lands in the region's DEFAULT VPC (see data source).
#   - ipv4_address_private (export): the private IP DO assigns within the VPC range.
# Note: ssh_keys is attached only when a fingerprint exists (lets fmt/validate run offline when empty).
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
