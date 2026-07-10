# =========================================================================
# DO'S REAL ACCESS CONTROL — 3 surfaces (side by side with AWS IAM):
#   1. PAT scope        -> a CREDENTIAL (env DIGITALOCEAN_TOKEN), NOT in this file.
#   2. Spaces key grant -> digitalocean_spaces_key {grant{bucket,permission}} below.
#   3. Project          -> digitalocean_project + project_resources: ADMINISTRATIVE grouping.
# DO has NONE of: assume-role, federation, org SCP, permission boundary, dedicated KMS.
# =========================================================================

# -------------------------------------------------------------------------
# SPACES BUCKET — S3-compatible object storage. These are the RESOURCES a
# Spaces key is granted access to. Two buckets to demonstrate per-bucket grants.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_bucket" "reports" {
  name   = "${var.name_prefix}-reports"
  region = var.spaces_region
  acl    = "private"

  # force_destroy=true so the lab can destroy even when the bucket still holds objects.
  force_destroy = true
}

resource "digitalocean_spaces_bucket" "archive" {
  name          = "${var.name_prefix}-archive"
  region        = var.spaces_region
  acl           = "private"
  force_destroy = true
}

# -------------------------------------------------------------------------
# SPACES KEY #1 — least-privilege grant: read ONLY on exactly the "reports" bucket.
# This is DO's REAL object-storage access-control surface: a dedicated Spaces key
# (access_key + secret_key) can be bound to EACH bucket at a given permission
# level. Unlike AWS: no IAM policy JSON, no condition key — only the
# {bucket, permission} triple, with permission in {read, readwrite, fullaccess}.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_key" "reports_readonly" {
  name = "${var.name_prefix}-reports-readonly"

  grant {
    bucket     = digitalocean_spaces_bucket.reports.name
    permission = "read"
  }
}

# -------------------------------------------------------------------------
# SPACES KEY #2 — readwrite grant on the "archive" bucket (writing backups) AND
# read on the "reports" bucket. One key can carry MULTIPLE grant blocks, each
# bound to one bucket. This is how DO does "least-privilege per bucket".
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
# SPACES KEY #3 — fullaccess: per the Registry, when permission is "fullaccess"
# the bucket MUST be an EMPTY string ("") -> the key has access to ALL of Spaces.
# This is the "not least-privilege" case — for contrast with keys #1/#2 that are
# bucket-scoped.
# -------------------------------------------------------------------------
resource "digitalocean_spaces_key" "full_access" {
  name = "${var.name_prefix}-spaces-fullaccess"

  grant {
    bucket     = ""
    permission = "fullaccess"
  }
}

# -------------------------------------------------------------------------
# PROJECT — ADMINISTRATIVE grouping. This is NOT a security boundary: a project
# merely groups resources for easier management/billing/audit, it does NOT grant
# or deny permissions. environment accepts only {Development, Staging, Production}.
# is_default defaults to false.
# -------------------------------------------------------------------------
resource "digitalocean_project" "lab" {
  name        = "${var.name_prefix}-foundations-lab"
  description = "Lab project: administrative grouping of the DO foundations lesson resources."
  purpose     = "Class project / Educational purposes"
  environment = var.project_environment
}

# -------------------------------------------------------------------------
# PROJECT_RESOURCES — attach resources (by URN) to a project. Kept separate from
# digitalocean_project so it can attach resources to a project THAT may be managed
# elsewhere. A Spaces bucket exports a `urn` attribute used as an element of `resources`.
# -------------------------------------------------------------------------
resource "digitalocean_project_resources" "lab_buckets" {
  project = digitalocean_project.lab.id
  resources = [
    digitalocean_spaces_bucket.reports.urn,
    digitalocean_spaces_bucket.archive.urn,
  ]
}
