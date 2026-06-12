# 2 — Cloud Firewall & Reserved IP (DigitalOcean)

Terraform lab: dung **Cloud Firewall** (inbound/outbound rule theo tag va droplet) bao ve hai droplet web, va mot **Reserved IP** (floating IP) gan cho primary de lam **failover**.

## Resource

- `digitalocean_tag.web` — tag gom nhom droplet web; firewall ap rule theo tag nay.
- `digitalocean_droplet.primary` / `.secondary` — hai droplet cung tag, primary giu reserved IP.
- `digitalocean_firewall.web` — mot resource gom `inbound_rule` (SSH/HTTP/HTTPS/internal) + `outbound_rule`, gan theo `tags`.
- `digitalocean_reserved_ip.web` — public IPv4 co dinh trong mot region.
- `digitalocean_reserved_ip_assignment.web` — gan reserved IP vao primary; doi `droplet_id` sang secondary de failover.

## Luong cuc bo (KHONG can credential)

```bash
terraform fmt -check -diff
terraform init
terraform validate
```

## Apply (can DIGITALOCEAN_TOKEN)

```bash
export DIGITALOCEAN_TOKEN=dop_v1_...
terraform apply -auto-approve
terraform output reserved_ip_address
```

## Cleanup

```bash
terraform destroy -auto-approve
```

> Reserved IP **unassigned** bi charge ~$4/thang; luon `terraform destroy` sau lab de tranh IP mo coi.
