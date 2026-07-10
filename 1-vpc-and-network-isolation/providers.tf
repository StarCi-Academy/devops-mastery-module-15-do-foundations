# providers.tf — DigitalOcean VPC & network isolation.
# DO networking is SIMPLER than AWS/GCP/Azure: NO subnet, NO separate AZ,
# NO manual route table, NO Internet/NAT Gateway resource.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# Token read from DIGITALOCEAN_TOKEN (PAT control-plane), NEVER hardcode.
provider "digitalocean" {
  # token <- DIGITALOCEAN_TOKEN (see README).
}
