# Architecture Notes

This Terraform starter follows the uploaded Azure enterprise AI reference diagram.

## What maps well from the diagram

- Edge: Azure DNS, Front Door / WAF
- Integration: APIM is represented as a future extension point; add a dedicated module if you want it deployed in this repo
- Hub network: firewall, bastion, private DNS, shared services
- Production spoke: AKS, App Service, Functions
- AI/ML: Azure ML, Azure OpenAI, model storage
- Data: Redis, Storage, Cosmos DB, Azure SQL
- Security/Observability: Key Vault, Defender, Log Analytics, App Insights
- DR: separate DR environment composition and module scaffold

## Design recommendations

- Add a dedicated `apim/` module if API Management is a hard requirement for day-1 deployment
- Add private endpoints for SQL, Storage, Key Vault, OpenAI, Cosmos DB, Redis, and App Service if you want fully private east-west access
- Refine DR with service-native replication features instead of only mirrored compute scaffolding
- Add diagnostic settings for every service to Log Analytics
- Add policy as code for naming, regions, tagging, private link, and public network restrictions
