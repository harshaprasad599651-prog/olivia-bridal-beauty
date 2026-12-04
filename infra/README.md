# Olivia on Azure (Terraform)

Deploys the app to **Azure Container Apps**:

```
Internet ──HTTPS──▶ ca-olivia-<env>-web   (nginx + React build, public)
                         │  /api/*
                         ▼
                    ca-olivia-<env>-api   (Express, internal only) ──▶ MongoDB Atlas
```

| Resource | Purpose |
|---|---|
| `rg-olivia-<env>` | Resource group for the environment |
| Container Registry (Basic) | Stores the `olivia-backend` / `olivia-frontend` images |
| User-assigned identity + `AcrPull` | Apps pull images without registry passwords |
| Log Analytics workspace | Container logs (30-day retention) |
| Container Apps environment | Shared network for both apps |
| `ca-olivia-<env>-api` | Backend, internal ingress on port 5000, secrets `MONGODB_URI` / `JWT_SECRET` |
| `ca-olivia-<env>-web` | Frontend, public HTTPS URL, proxies `/api/` to the backend |

MongoDB stays on Atlas; Terraform doesn't manage it.

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli), logged in: `az login`
- [Terraform](https://developer.hashicorp.com/terraform/install) 1.6+
- Owner (or User Access Administrator) on the subscription, so Terraform can create the `AcrPull` role assignment
- Docker is **not** needed; images build in the cloud with `az acr build`

## First-time setup

```bash
cd infra

# 1. Storage for Terraform state (once per subscription)
./scripts/bootstrap-state.sh centralindia
# copy the printed values into infra/backend.hcl

# 2. Secrets (git-ignored)
cp secrets.tfvars.example secrets.tfvars
# edit: mongodb_uri, jwt_secret (openssl rand -base64 48)
```

**MongoDB Atlas network access:** Container Apps on the consumption plan has no fixed outbound IP,
so under Atlas → Network Access you'll need to allow `0.0.0.0/0` and rely on a strong database password.
(A fixed IP needs a NAT gateway with a workload-profile environment, which costs extra.)

## Deploy

```bash
cd infra
./scripts/deploy.sh dev     # or: prod
```

This builds both images tagged with the current git commit, applies Terraform, and prints the site URL.
Run it again after every code change.

`dev` scales to zero when idle (cheapest; the first request after a quiet spell takes a few seconds).
`prod` keeps one replica of each app warm.

## Everyday commands

```bash
terraform plan  -var-file=envs/dev.tfvars -var-file=secrets.tfvars   # preview changes
terraform output                                                      # URLs and names
az containerapp logs show -g rg-olivia-dev -n ca-olivia-dev-api --follow   # backend logs
terraform destroy -var-file=envs/dev.tfvars -var-file=secrets.tfvars  # remove everything
```

## Notes

- If `terraform apply` fails with a policy error about the region (common on Azure for Students),
  set `location = "<allowed region>"` in `envs/<env>.tfvars`.
- Terraform state contains the secrets, which is why it lives in a private storage account and never in git.
- The frontend's nginx config is now `frontend/nginx.conf.template`; `BACKEND_URL` defaults to
  `http://backend:5000`, so `docker compose up` works as before.
