# outputs.tf — gia tri in ra sau apply de quan sat 3 be mat access-control cua DO.
output "project_id" {
  description = "ID cua project gom nhom hanh chinh (grouping, KHONG phai security boundary)."
  value       = digitalocean_project.lab.id
}

output "project_owner_uuid" {
  description = "UUID cua chu so huu project (export attribute owner_uuid)."
  value       = digitalocean_project.lab.owner_uuid
}

output "reports_bucket_urn" {
  description = "URN cua bucket reports — dung lam phan tu trong project_resources."
  value       = digitalocean_spaces_bucket.reports.urn
}

output "reports_readonly_access_key" {
  description = "Access key ID cua Spaces key chi-doc bucket reports (least-privilege per bucket)."
  value       = digitalocean_spaces_key.reports_readonly.access_key
}

# secret_key la NHAY CAM (sensitive): chi in qua `terraform output -raw`, khong lo trong log.
output "reports_readonly_secret_key" {
  description = "Secret access key cua Spaces key chi-doc (sensitive)."
  value       = digitalocean_spaces_key.reports_readonly.secret_key
  sensitive   = true
}

output "full_access_key_id" {
  description = "Access key ID cua Spaces key fullaccess (bucket rong = quyen toan bo Spaces)."
  value       = digitalocean_spaces_key.full_access.access_key
}
