# 1 — VPC and Network Isolation (DigitalOcean)

Private VPC per-region, attaching droplets via `vpc_uuid`, default VPC vs custom VPC,
and the honest truth that DO has **no subnet / AZ / route table / NAT Gateway** — a DO
VPC is one private network with one CIDR.

## Resources

- `data.digitalocean_vpc.default` — read the region's default VPC.
- `digitalocean_vpc.lab` — custom VPC with a self-chosen `/24` CIDR.
- `digitalocean_droplet.web[2]` — two droplets attached to the custom VPC via `vpc_uuid`.

## Offline (no credentials)

```bash
terraform fmt -check
terraform init
terraform validate
```

## Apply (needs credentials)

```bash
export DIGITALOCEAN_TOKEN=dop_v1_xxx   # PowerShell: $env:DIGITALOCEAN_TOKEN="dop_v1_xxx"
terraform apply -auto-approve
terraform destroy -auto-approve        # droplets are billable — always destroy
```

Only `digitalocean_droplet` is billable (~$0.009/h each). The VPC itself is free.
