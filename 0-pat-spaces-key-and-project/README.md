# PAT, Spaces Key and Project (DigitalOcean foundations)

Lab Terraform minh hoa **access control THUC TE** cua DigitalOcean — doi chieu thang
voi IAM AWS de thay DO **thieu** gi va **don gian** o cho nao:

- **PAT (Personal Access Token) scope** = CREDENTIAL (env `DIGITALOCEAN_TOKEN`), **KHONG** o trong `.tf`.
- **Spaces key + grant `{bucket, permission}`** = quyen S3 API len Spaces, least-privilege theo TUNG bucket.
- **Project + project_resources** = GOM NHOM hanh chinh, **KHONG** phai security boundary.

DO **KHONG co**: assume-role, workload-identity federation, org-level SCP,
permission boundary, KMS rieng cho IAM. It knob hon = it cho vao chan hon.

## Files

| File | Vai tro |
| --- | --- |
| `providers.tf` | digitalocean provider + version pin; doc token/spaces key tu env |
| `variables.tf` | name_prefix, spaces_region, project_environment |
| `main.tf` | 2 Spaces bucket + 3 Spaces key (grant khac nhau) + project + project_resources |
| `outputs.tf` | project id/owner, bucket urn, access key (secret = sensitive) |

## Chay luong cuc bo (khong can credential)

```bash
terraform fmt -check -diff
terraform init
terraform validate
```

## Apply (can credential DigitalOcean)

```bash
export DIGITALOCEAN_TOKEN=...           # PAT control-plane (bat buoc)
export SPACES_ACCESS_KEY_ID=...         # chi can de tao/doc Spaces
export SPACES_SECRET_ACCESS_KEY=...

terraform apply -auto-approve
terraform output reports_readonly_access_key
terraform output -raw reports_readonly_secret_key
```

## Cleanup

```bash
terraform destroy -auto-approve
```
