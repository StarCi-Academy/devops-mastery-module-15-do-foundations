# outputs.tf — gia tri de verify firewall + reserved IP sau khi apply.
output "firewall_id" {
  description = "ID cua Cloud Firewall — dung de tra cuu trang thai va rule qua doctl/API."
  value       = digitalocean_firewall.web.id
}

output "firewall_status" {
  description = "Trang thai hien tai cua firewall (vd succeeded/waiting)."
  value       = digitalocean_firewall.web.status
}

output "reserved_ip_address" {
  description = "Public IPv4 co dinh — tro DNS hoac client vao day; failover doi droplet ben duoi ma IP khong doi."
  value       = digitalocean_reserved_ip.web.ip_address
}

output "reserved_ip_assigned_droplet_id" {
  description = "ID cua droplet dang giu reserved IP (primary). Doi gia tri nay sang secondary de failover."
  value       = digitalocean_reserved_ip_assignment.web.droplet_id
}

output "primary_droplet_id" {
  description = "ID droplet primary."
  value       = digitalocean_droplet.primary.id
}

output "secondary_droplet_id" {
  description = "ID droplet secondary (hot standby cho failover)."
  value       = digitalocean_droplet.secondary.id
}
