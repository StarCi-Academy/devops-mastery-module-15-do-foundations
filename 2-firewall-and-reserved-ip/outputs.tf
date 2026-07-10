# outputs.tf — values to verify the firewall + reserved IP after apply.
output "firewall_id" {
  description = "ID of the Cloud Firewall — used to look up status and rules via doctl/API."
  value       = digitalocean_firewall.web.id
}

output "firewall_status" {
  description = "Current status of the firewall (e.g. succeeded/waiting)."
  value       = digitalocean_firewall.web.status
}

output "reserved_ip_address" {
  description = "Fixed public IPv4 — point DNS or clients here; failover changes the droplet below with the IP unchanged."
  value       = digitalocean_reserved_ip.web.ip_address
}

output "reserved_ip_assigned_droplet_id" {
  description = "ID of the droplet currently holding the reserved IP (primary). Change this value to secondary to fail over."
  value       = digitalocean_reserved_ip_assignment.web.droplet_id
}

output "primary_droplet_id" {
  description = "Primary droplet ID."
  value       = digitalocean_droplet.primary.id
}

output "secondary_droplet_id" {
  description = "Secondary droplet ID (hot standby for failover)."
  value       = digitalocean_droplet.secondary.id
}
