# PAT, Spaces Key and Project (DigitalOcean foundations)

A Terraform lab illustrating the **REAL access control** of DigitalOcean — side by
side with AWS IAM to show what DO **lacks** and where it is **simpler**:

- **PAT (Personal Access Token) scope** = a CREDENTIAL (env `DIGITALOCEAN_TOKEN`), **NOT** in `.tf`.
- **Spaces key + grant `{bucket, permission}`** = S3 API permission on Spaces, least-privilege per bucket.
- **Project + project_resources** = ADMINISTRATIVE grouping, **NOT** a security boundary.

DO has **NONE of**: assume-role, workload-identity federation, org-level SCP,
permission boundary, dedicated KMS for IAM. Fewer knobs means fewer ways to shoot your own foot.

## Files

| File | Role |
| --- | --- |
| `providers.tf` | digitalocean provider + version pin; reads token/spaces key from env |
| `variables.tf` | name_prefix, spaces_region, project_environment |
| `main.tf` | 2 Spaces buckets + 3 Spaces keys (different grants) + project + project_resources |
| `outputs.tf` | project id/owner, bucket urn, access key (secret = sensitive) |

## Run the local flow (no credentials needed)

```bash
terraform fmt -check -diff
terraform init
terraform validate
```

## Apply (requires DigitalOcean credentials)

```bash
export DIGITALOCEAN_TOKEN=...           # control-plane PAT (required)
export SPACES_ACCESS_KEY_ID=...         # only needed to create/read Spaces
export SPACES_SECRET_ACCESS_KEY=...

terraform apply -auto-approve
terraform output reports_readonly_access_key
terraform output -raw reports_readonly_secret_key
```

## Cleanup

```bash
terraform destroy -auto-approve
```
