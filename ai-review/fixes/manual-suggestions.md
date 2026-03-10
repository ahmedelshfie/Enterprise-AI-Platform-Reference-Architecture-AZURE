## 🔧 Manual Fixes Required

### Security Improvements
- [ ] Add `storage_encrypted = true` to all RDS resources
- [ ] Add `sse_algorithm = "aws:kms"` to S3 bucket encryption
- [ ] Restrict security group ingress from `0.0.0.0/0` to specific CIDRs
- [ ] Enable CloudTrail log file validation

### Compliance Improvements
- [ ] Add `deletion_protection = true` to production RDS
- [ ] Set CloudWatch log retention >= 90 days
- [ ] Enable MFA delete on critical S3 buckets

### Cost Improvements
- [ ] Add `lifecycle_rule` to S3 buckets for archival
- [ ] Consider Reserved Instances for steady-state RDS/ECS
- [ ] Enable S3 Intelligent-Tiering for variable-access patterns

### Quality Improvements
- [ ] Add `description` to all variable declarations
- [ ] Use `nullable = false` where appropriate
- [ ] Add `precondition` blocks for input validation
