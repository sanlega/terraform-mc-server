# S3 Backup Cost Analysis

## Backup Presets Overview

| Preset | Frequency | Retention | Syncs/Month | Estimated Monthly Cost* |
|--------|-----------|-----------|-------------|-------------------------|
| **none** | Disabled | 7 days | 0 | ~$0.00 |
| **basic** | Daily (24h) | 7 days | ~30 | ~$0.25 - $1.00 |
| **premium** | Hourly (60min) | 30 days | ~720 | ~$5.00 - $15.00 |

\* Costs assume ~5GB Minecraft world size, S3 Standard storage in eu-south-2, and API request pricing. Actual costs vary by world size and region.

## Cost Breakdown (example: 5GB world)

### Storage Costs
- S3 Standard: ~$0.025/GB/month in eu-south-2
- **Basic**: 7 days × 5GB ≈ 5GB stored (daily overwrites) = **~$0.13/month**
- **Premium**: 30 days × 5GB (incremental) ≈ 10-15GB average = **~$0.25-$0.38/month**

### Request Costs
- PUT requests: $0.0054 per 1,000 requests
- **Basic**: ~30 syncs/month × ~100 objects = 3,000 PUT = **~$0.02/month**
- **Premium**: ~720 syncs/month × ~100 objects = 72,000 PUT = **~$0.39/month**

### Data Transfer
- S3 to EC2 in same region: **FREE**
- EC2 to S3 in same region: **FREE**

## Recommendations

### For Minimal Cost (Casual Play)
```hcl
backup_preset = "none"  # Manual backups only when needed
```
- **Cost**: Nearly $0
- **Risk**: No automatic recovery
- **Best for**: Testing, short-term servers

### For Budget Conscious (Regular Play)
```hcl
backup_preset = "basic"  # Default
```
- **Cost**: < $1/month
- **Risk**: Up to 24h data loss
- **Best for**: Personal servers, casual multiplayer

### For Peace of Mind (Active Community)
```hcl
backup_preset = "premium"
```
- **Cost**: ~$5-15/month
- **Risk**: Max 1h data loss
- **Best for**: Active communities, public servers

## Cost Optimization Tips

1. **Use S3 Intelligent-Tiering** (manual):
   - Enable after initial deployment for automatic cost savings
   - Can reduce storage costs by 68% for infrequently accessed backups

2. **Enable S3 Lifecycle Transitions**:
   - Move to S3 Glacier after 7 days (add to module if needed)
   - Reduces long-term storage from $0.025/GB to $0.004/GB

3. **Monitor Actual Usage**:
   ```bash
   aws s3 ls s3://your-backup-bucket --recursive --human-readable --summarize
   ```

4. **Compress Backups** (future enhancement):
   - Add tar.gz compression in user_data before sync
   - Can reduce storage by 30-50% for Minecraft worlds

## Example: 6-Month Total Cost Projection

| Scenario | Backup Preset | Storage | Requests | Total 6mo |
|----------|---------------|---------|----------|-----------|
| Minimal | none | $0 | $0 | **$0** |
| Budget | basic | $0.78 | $0.12 | **$0.90** |
| Active | premium | $2.28 | $2.34 | **$4.62** |

*Plus EC2 instance costs (~$15-30/month for t3.small running 24/7)*

## Monitoring S3 Costs

Enable S3 Storage Lens and Cost Allocation Tags:
```hcl
tags = {
  CostCenter = "minecraft-backups"
  Environment = "production"
}
```

View costs in AWS Cost Explorer filtered by tag.

