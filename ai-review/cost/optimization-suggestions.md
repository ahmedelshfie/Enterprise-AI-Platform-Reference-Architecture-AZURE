## 💰 Cost Optimization Suggestions

### Instance Rightsizing
- Review `db.t3.medium` → consider `db.t3.small` for non-prod
- Use `cache.t3.micro` instead of `cache.t3.medium` for dev Redis

### Reserved Instances / Savings Plans
- RDS: 1-year No Upfront saves ~40%
- EC2/ECS: Compute Savings Plan for steady workloads

### Storage Optimization
- S3: Enable Intelligent-Tiering for infrequent access
- Add lifecycle rules to move old logs to Glacier

### Serverless Opportunities
- Replace always-on ECS tasks with Lambda for event-driven workloads
- Use Fargate Spot for non-critical batch jobs
