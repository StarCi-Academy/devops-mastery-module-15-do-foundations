# =========================================================================
# DO ACCESS CONTROL THUC TE — 3 be mat (doi chieu thang voi IAM AWS):
#   1. PAT scope        -> CREDENTIAL (env DIGITALOCEAN_TOKEN), KHONG o trong file nay.
#   2. Spaces key grant -> digitalocean_spaces_key {grant{bucket,permission}} duoi day.
#   3. Project          -> digitalocean_project + project_resources: GOM NHOM hanh chinh.
# DO KHONG co: assume-role, federation, org SCP, permission boundary, KMS rieng.
# =========================================================================

# -------------------------------------------------------------------------
# SPACES BUCKET — object storage tuong thich S3 API. Day la TAI NGUYEN ma
# Spaces key se duoc grant quyen len. Tao 2 bucket de minh hoa grant theo bucket.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_bucket" "reports" {
  name   = "${var.name_prefix}-reports"
  region = var.spaces_region
  acl    = "private"

  # force_destroy=true de lab destroy duoc ngay ca khi bucket con object.
  force_destroy = true
}

resource "digitalocean_spaces_bucket" "archive" {
  name          = "${var.name_prefix}-archive"
  region        = var.spaces_region
  acl           = "private"
  force_destroy = true
}

# -------------------------------------------------------------------------
# SPACES KEY #1 — grant least-privilege: CHI read len dung bucket "reports".
# Day la be mat access-control THAT cua DO cho object storage: mot Spaces key
# rieng (access_key + secret_key) co the bi rang vao TUNG bucket voi tung muc
# permission. KHAC AWS: khong co IAM policy JSON, khong co condition key — chi
# co bo ba {bucket, permission} voi permission thuoc {read, readwrite, fullaccess}.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_key" "reports_readonly" {
  name = "${var.name_prefix}-reports-readonly"

  grant {
    bucket     = digitalocean_spaces_bucket.reports.name
    permission = "read"
  }
}

# -------------------------------------------------------------------------
# SPACES KEY #2 — grant readwrite len bucket "archive" (ghi backup), VA read
# len bucket "reports". Mot key co the mang NHIEU grant block, moi grant rang
# vao mot bucket. Day la cach DO lam "least-privilege per bucket".
# -------------------------------------------------------------------------
resource "digitalocean_spaces_key" "archive_writer" {
  name = "${var.name_prefix}-archive-writer"

  grant {
    bucket     = digitalocean_spaces_bucket.archive.name
    permission = "readwrite"
  }

  grant {
    bucket     = digitalocean_spaces_bucket.reports.name
    permission = "read"
  }
}

# -------------------------------------------------------------------------
# SPACES KEY #3 — fullaccess: theo Registry, permission "fullaccess" thi
# bucket PHAI la chuoi RONG ("") -> key co quyen len TOAN BO Spaces. Day la
# "khong least-privilege" — de doi chieu voi key #1/#2 bi gioi han theo bucket.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_key" "full_access" {
  name = "${var.name_prefix}-spaces-fullaccess"

  grant {
    bucket     = ""
    permission = "fullaccess"
  }
}

# -------------------------------------------------------------------------
# PROJECT — GOM NHOM HANH CHINH. Day KHONG phai security boundary: mot project
# chi gom resource lai cho de quan ly/billing/audit, KHONG cap hay tu choi quyen.
# environment chi nhan {Development, Staging, Production}. is_default mac dinh false.
# -------------------------------------------------------------------------
resource "digitalocean_project" "lab" {
  name        = "${var.name_prefix}-foundations-lab"
  description = "Lab project: nhom nhom hanh chinh cac resource cua bai DO foundations."
  purpose     = "Class project / Educational purposes"
  environment = var.project_environment
}

# -------------------------------------------------------------------------
# PROJECT_RESOURCES — gan resource (qua URN) vao project. Tach rieng khoi
# digitalocean_project de gan resource MA project co the duoc quan ly noi khac.
# Spaces bucket export attribute `urn` dung lam phan tu trong `resources`.
# -------------------------------------------------------------------------
resource "digitalocean_project_resources" "lab_buckets" {
  project = digitalocean_project.lab.id
  resources = [
    digitalocean_spaces_bucket.reports.urn,
    digitalocean_spaces_bucket.archive.urn,
  ]
}
