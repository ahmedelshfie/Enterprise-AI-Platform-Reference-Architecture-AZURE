# Terraform Azure Enterprise

Starter Terraform layout for an Azure enterprise AI platform based on the provided reference diagram.

## Structure

- Root: shared providers, versions, variables, and common locals
- `modules/`: reusable capability-focused modules
- `environments/production`: primary region deployment composition
- `environments/dr`: disaster recovery region composition

## Notes

This is a strong starter structure, not a finished production rollout.
Some resources in the architecture diagram are represented as practical Terraform approximations:
- Azure Front Door WAF is modeled with Azure Front Door Standard/Premium profile + WAF policy module placeholder
- Defender for Cloud and some PIM/Entra governance flows are represented as baseline scaffolding
- Azure OpenAI and Azure ML are included as starter resources and should be adapted to your org's approvals, quotas, and networking model

## Typical workflow

```bash
terraform -chdir=environments/production init \
  -backend-config="resource_group_name=rg-tfstate" \
  -backend-config="storage_account_name=sttfstate123" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=enterprise-ai-production.tfstate"

terraform -chdir=environments/production plan -var-file=terraform.tfvars
terraform -chdir=environments/production apply -var-file=terraform.tfvars
```

## Recommended next steps

1. Replace placeholder values in `terraform.tfvars`
2. Decide whether APIM stays external or fully private behind Front Door private link/origin patterns
3. Refine AKS, App Service, and Functions into the exact runtime mix you need
4. Add private endpoints for all PaaS resources that require private access
5. Add diagnostic settings everywhere required by policy
6. Add CI/CD secrets and remote-state bootstrap
