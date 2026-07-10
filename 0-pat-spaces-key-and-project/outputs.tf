# outputs.tf — values printed after apply to observe DO's 3 access-control surfaces.
output "project_id" {
  description = "ID of the administrative-grouping project (grouping, NOT a security boundary)."
  value       = digitalocean_project.lab.id
}

output "project_owner_uuid" {
  description = "UUID of the project owner (exported owner_uuid attribute)."
  value       = digitalocean_project.lab.owner_uuid
}

output "reports_bucket_urn" {
  description = "URN of the reports bucket — used as an element inside project_resources."
  value       = digitalocean_spaces_bucket.reports.urn
}

output "reports_readonly_access_key" {
  description = "Access key ID of the read-only Spaces key on the reports bucket (least-privilege per bucket)."
  value       = digitalocean_spaces_key.reports_readonly.access_key
}

# secret_key is SENSITIVE: only printed via `terraform output -raw`, never leaked into logs.
output "reports_readonly_secret_key" {
  description = "Secret access key of the read-only Spaces key (sensitive)."
  value       = digitalocean_spaces_key.reports_readonly.secret_key
  sensitive   = true
}

output "full_access_key_id" {
  description = "Access key ID of the fullaccess Spaces key (empty bucket = access to all of Spaces)."
  value       = digitalocean_spaces_key.full_access.access_key
}
