# providers.tf — DigitalOcean foundations: the REAL access control of DO.
# This lab teaches the honest TRUTH about DO versus AWS/GCP/Azure:
#   - DO is MUCH SIMPLER: NO assume-role / workload-identity federation,
#     NO org-level SCP, NO permission boundary, NO dedicated KMS for IAM.
#   - DO's real "access control" is only 3 things:
#       1. PAT (Personal Access Token) scope  -> a CREDENTIAL, NOT declared in .tf
#       2. Spaces key + grant {bucket, permission} -> controls S3 API access to Spaces
#       3. Project -> ADMINISTRATIVE grouping, NOT a security boundary
#   - Fewer knobs means fewer ways to shoot your own foot, but also fewer layers of defense.
terraform {
  required_version = ">= 1.5"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.40"
    }
  }
}

# The digitalocean provider reads credentials from environment variables, never hardcoded in .tf:
#   - token            <- DIGITALOCEAN_TOKEN  (control-plane PAT, REQUIRED for every resource)
#   - spaces_access_id <- SPACES_ACCESS_KEY_ID  (only needed to read/write bucket CONTENT via the S3 API)
#   - spaces_secret_key<- SPACES_SECRET_ACCESS_KEY
# Unlike AWS/Azure: DO has NO assume-role / SP federation. The token is the key, and its scope
# (read-only or full-access) is the ONLY thing limiting control-plane permission — and that scope
# lives in the CREDENTIAL, not in the Terraform files.
provider "digitalocean" {
  # token / spaces_access_id / spaces_secret_key are all read from env (see README).
}
