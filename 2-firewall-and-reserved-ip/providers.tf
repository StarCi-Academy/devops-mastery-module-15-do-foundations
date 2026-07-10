# providers.tf — DigitalOcean foundations: Cloud Firewall + Reserved IP.
# This lesson teaches the honest TRUTH about DO versus AWS/GCP/Azure:
#   - DO's network access control = Cloud Firewall: ONE single resource holding
#     inbound_rule + outbound_rule, attached to droplets by droplet_ids OR tags.
#     NO two-tier Security Group + NACL like AWS, NO NSG + ASG like Azure.
#   - Reserved IP (formerly floating IP) = a FIXED public IPv4, re-assignable
#     between droplets for failover — NO need to request a new IP.
#   - Fewer knobs = fewer ways to shoot yourself in the foot: DO's firewall is
#     default-deny inbound, allow-all outbound; you open only the ports you need.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# The provider reads credentials from environment variables, NOT hardcoded in .tf:
#   - token <- DIGITALOCEAN_TOKEN  (control-plane PAT, REQUIRED for every resource).
# The fmt/validate/init flow only downloads the provider plugin, does NOT call DO and costs nothing.
# Only terraform apply creates real droplets + firewall + reserved IP and needs the token.
provider "digitalocean" {
  # token is read from the DIGITALOCEAN_TOKEN env var (see README).
}
