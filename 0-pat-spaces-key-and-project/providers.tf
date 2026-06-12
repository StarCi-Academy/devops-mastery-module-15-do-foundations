# providers.tf — DigitalOcean foundations: access control THUC TE cua DO.
# Bai nay day SU THAT trung thuc ve DO so voi AWS/GCP/Azure:
#   - DO DON GIAN HON nhieu: KHONG co assume-role / workload-identity federation,
#     KHONG co org-level SCP, KHONG co permission boundary, KHONG co KMS rieng cho IAM.
#   - "Access control" thuc te cua DO = 3 thu:
#       1. PAT (Personal Access Token) scope  -> la CREDENTIAL, KHONG khai bao trong .tf
#       2. Spaces key + grant {bucket, permission} -> dieu khien quyen S3 API len Spaces
#       3. Project -> gom nhom HANH CHINH (grouping), KHONG phai security boundary
#   - It knob hon dong nghia it cho ban vao chan hon, nhung cung it lop phong thu hon.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# Provider digitalocean doc credential theo bien moi truong, KHONG hardcode trong .tf:
#   - token            <- DIGITALOCEAN_TOKEN  (PAT control-plane, BAT BUOC cho moi resource)
#   - spaces_access_id <- SPACES_ACCESS_KEY_ID  (chi can khi doc/ghi NOI DUNG bucket qua S3 API)
#   - spaces_secret_key<- SPACES_SECRET_ACCESS_KEY
# KHAC AWS/Azure: DO KHONG co assume-role / SP federation. Token = chia khoa, scope cua no
# (read-only hay full-access) la dieu DUY NHAT gioi han quyen control-plane — va scope do
# nam o CREDENTIAL, khong phai trong file Terraform.
provider "digitalocean" {
  # token / spaces_access_id / spaces_secret_key deu doc tu env (xem README).
}
