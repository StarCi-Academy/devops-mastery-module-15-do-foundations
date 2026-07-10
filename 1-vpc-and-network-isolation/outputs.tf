# outputs.tf — values printed after apply to observe DO's network isolation.

output "lab_vpc_id" {
  description = "ID (UUID) of the custom VPC — used as vpc_uuid when attaching droplets/LBs/DBs."
  value       = digitalocean_vpc.lab.id
}

output "lab_vpc_ip_range" {
  description = "Actual CIDR of the custom VPC (the private RFC1918 range you chose)."
  value       = digitalocean_vpc.lab.ip_range
}

output "lab_vpc_urn" {
  description = "URN of the custom VPC — used when attaching to a digitalocean_project."
  value       = digitalocean_vpc.lab.urn
}

output "default_vpc_id" {
  description = "ID of the region's DEFAULT VPC (read via the data source). A droplet without vpc_uuid lands here."
  value       = data.digitalocean_vpc.default.id
}

output "default_vpc_ip_range" {
  description = "CIDR DO auto-assigns to the region's default VPC (usually /20)."
  value       = data.digitalocean_vpc.default.ip_range
}

output "web_private_ips" {
  description = "Private IPs (eth1) of the 2 droplets in the custom VPC — they talk over this range, not the internet."
  value       = digitalocean_droplet.web[*].ipv4_address_private
}

output "web_public_ips" {
  description = "Public IPs (eth0) of the 2 droplets — DO provisions a public NIC, no NAT Gateway needed like AWS."
  value       = digitalocean_droplet.web[*].ipv4_address
}
