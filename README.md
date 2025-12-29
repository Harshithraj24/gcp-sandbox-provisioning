# GCP Sandbox Provisioning System

A Terraform-based solution for provisioning isolated sandbox environments on Google Cloud Platform.

## Prerequisites

- Terraform >= 1.0
- Google Cloud SDK (gcloud CLI)
- GCP Project with the following APIs enabled:
  - Compute Engine API
  - Cloud Resource Manager API
  - Identity and Access Management (IAM) API
  - Cloud Storage API
  - Secret Manager API
  - Cloud Build API (for CI/CD)
- A GCS bucket for Terraform state storage

## Assumptions

1. Single GCP project deployment model
2. Sandbox isolation at VPC level (no cross-VPC communication)
3. VM-based workloads (Option A chosen over BigQuery)
4. IAP-based access model (no external IPs by default)
5. Maximum 100 sandboxes per project (quota considerations)
6. Sensitive data stored in Secret Manager (no raw credentials in outputs)

## GCP Credentials Configuration

### Option 1: Using gcloud CLI (Recommended)
```bash
# Authenticate with GCP
gcloud auth login

# Set application default credentials
gcloud auth application-default login

# Set your project
gcloud config set project YOUR_PROJECT_ID
```

### Option 2: Using Service Account
```bash
# Set environment variable
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account-key.json"
```

### Option 3: Using Terraform Variables
```hcl
# In terraform.tfvars
credentials = "/path/to/service-account-key.json"
```

## Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd terraform
   ```

2. **Create state bucket** (if not exists)
   ```bash
   gsutil mb -p YOUR_PROJECT_ID gs://pavo-terraform-state
   gsutil versioning set on gs://pavo-terraform-state
   ```

3. **Initialize Terraform**
   ```bash
   terraform init
   ```

4. **Create terraform.tfvars**
   ```hcl
   project_id = "your-gcp-project-id"
   region     = "us-central1"
   ```

5. **Plan the deployment**
   ```bash
   terraform plan -var="sandbox_count=3"
   ```

6. **Apply the configuration**
   ```bash
   terraform apply -var="sandbox_count=3"
   ```

## Usage Examples

### Provision 5 sandboxes
```bash
terraform apply -var="sandbox_count=5" -var="environment=dev"
```

### Provision sandboxes with external IPs
```bash
# First, modify terraform.tfvars or use -var
terraform apply -var="sandbox_count=3" -var='enable_external_ip=true'
```

### Scale up existing deployment
```bash
# From 3 to 7 sandboxes
terraform apply -var="sandbox_count=7"
```

### Destroy all sandboxes
```bash
terraform destroy
```

## Connecting to Sandboxes

### Using Identity-Aware Proxy (Recommended)
```bash
# Get instance details from terraform output
terraform output -json sandbox_details

# Connect via IAP
gcloud compute ssh --zone us-central1-a sandbox-dev-1-abc123-vm \
  --tunnel-through-iap \
  --project YOUR_PROJECT_ID
```

### Required IAM Permissions
Users need the following roles to access sandboxes:
- `roles/compute.osLogin` - For SSH access
- `roles/iap.tunnelResourceAccessor` - For IAP tunnel access
- `roles/compute.viewer` - To list instances
- `roles/secretmanager.secretAccessor` - For accessing secrets (with conditions)

Grant access:
```bash
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="user:developer@example.com" \
  --role="roles/iap.tunnelResourceAccessor"
```

### Using Service Accounts
Service account keys are stored securely in Secret Manager:
```bash
# Access service account key from Secret Manager
gcloud secrets versions access latest \
  --secret=sandbox-dev-1-abc123-sa-key \
  --project=YOUR_PROJECT_ID > sa-key.json

# Activate the service account
gcloud auth activate-service-account --key-file=sa-key.json
```


## Architecture Overview

Each sandbox includes:
- Isolated VPC with private subnets
- Compute instance (Debian 12)
- NAT gateway for outbound connectivity
- Service account with scoped permissions
- Cloud Storage bucket
- Comprehensive firewall rules
- Secret Manager for encrypted credential storage

## Monitoring and Troubleshooting

### View sandbox details
```bash
terraform output sandbox_details
```

### Check instance status
```bash
gcloud compute instances list --filter="name:sandbox-*"
```

### View firewall rules
```bash
gcloud compute firewall-rules list --filter="network:sandbox-*"
```

### Logs
```bash
# View startup script logs
gcloud compute ssh sandbox-dev-1-abc123-vm --command="sudo journalctl -u google-startup-scripts"

# View system logs
gcloud logging read "resource.type=gce_instance AND resource.labels.instance_id:sandbox-*" --limit 50
```

## Bonus Features

### Secret Manager Integration
All sensitive data is encrypted and stored securely:
- Service account keys stored as encrypted secrets
- Conditional IAM access ensuring sandbox isolation
- Easy retrieval via gcloud CLI commands

### CI/CD Pipeline with Cloud Build
Automated deployment pipeline includes:
```bash
# Deploy using Cloud Build
gcloud builds submit --config=cloudbuild.yaml

# Pipeline includes:
# - Terraform validation and formatting checks
# - Security scanning with tfsec
# - Environment-aware deployments
# - Manual approval for production
```

## Security Considerations

1. No cross-sandbox communication by design
2. Default deny-all ingress firewall rules
3. IAP-based access (no public IPs by default)
4. Isolated service accounts per sandbox
5. VPC Flow Logs enabled for audit
6. Shielded VM features enabled
7. Service account keys encrypted in Secret Manager
8. Conditional IAM bindings for secret access

## Cost Optimization

- Uses `e2-micro` instances by default
- Standard persistent disks
- Regional resources only
- Auto-cleanup rules for storage buckets

## Future Enhancements

### Selective Sandbox Management
Currently, the solution uses a `sandbox_count` parameter with `for_each` pattern that requires sequential numbering (sandbox-1, sandbox-2, etc.). Future enhancements could include:

**Individual Sandbox Targeting:**
```hcl
# Future capability - target specific sandboxes
terraform destroy -target='module.sandbox["sandbox-2"]'
```

**Challenges to Address:**
- **Gap Management**: Deleting sandbox-2 creates gaps in numbering (sandbox-1, sandbox-3, sandbox-4)
- **CIDR Reallocation**: VPC CIDR blocks (10.2.0.0/16) would need intelligent reassignment
- **State Consistency**: Terraform state management with non-sequential resource keys

**Potential Solutions:**
1. **Named Sandboxes**: Replace numeric indexing with custom sandbox names
   ```hcl
   sandboxes = {
     "dev-team-a"    = { vpc_cidr = "10.1.0.0/16" }
     "dev-team-b"    = { vpc_cidr = "10.2.0.0/16" }
     "testing-env"   = { vpc_cidr = "10.3.0.0/16" }
   }
   ```

2. **CIDR Pool Management**: Implement CIDR allocation/deallocation logic
3. **Separate Terraform Workspaces**: Individual state files per sandbox

### Other Future Features
- **Multi-region Support**: Deploy sandboxes across different GCP regions
- **Resource Templating**: Configurable VM sizes and disk types per sandbox
- **Automated Cleanup**: TTL-based sandbox expiration and cleanup
- **Monitoring Integration**: Cloud Monitoring dashboards for sandbox metrics
- **Cost Allocation**: Per-sandbox cost tracking and budgets

## Support

For issues or questions:
1. Check Terraform state: `terraform show`
2. Validate configuration: `terraform validate`
3. Review GCP quotas and limits
4. Check IAM permissions
