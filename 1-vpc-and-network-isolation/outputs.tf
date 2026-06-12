# outputs.tf — gia tri in ra sau apply de quan sat network isolation cua DO.

output "lab_vpc_id" {
  description = "ID (UUID) cua custom VPC — dung lam vpc_uuid khi gan droplet/LB/DB."
  value       = digitalocean_vpc.lab.id
}

output "lab_vpc_ip_range" {
  description = "CIDR thuc te cua custom VPC (dai private RFC1918 do minh chon)."
  value       = digitalocean_vpc.lab.ip_range
}

output "lab_vpc_urn" {
  description = "URN cua custom VPC — dung khi gan vao digitalocean_project."
  value       = digitalocean_vpc.lab.urn
}

output "default_vpc_id" {
  description = "ID cua DEFAULT VPC cua region (doc qua data source). Droplet khong chi dinh vpc_uuid se roi vao day."
  value       = data.digitalocean_vpc.default.id
}

output "default_vpc_ip_range" {
  description = "CIDR ma DO TU cap cho default VPC cua region (thuong /20)."
  value       = data.digitalocean_vpc.default.ip_range
}

output "web_private_ips" {
  description = "Private IP (eth1) cua 2 droplet trong custom VPC — chung noi nhau qua dai nay, khong qua internet."
  value       = digitalocean_droplet.web[*].ipv4_address_private
}

output "web_public_ips" {
  description = "Public IP (eth0) cua 2 droplet — DO cap san NIC public, khong can NAT Gateway nhu AWS."
  value       = digitalocean_droplet.web[*].ipv4_address
}
