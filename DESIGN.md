# GCP Sandbox Provisioning System - Design Document

## High-Level Architecture

The solution provisions isolated sandbox environments within a single GCP project. Each sandbox is completely isolated at the network level using separate VPCs, ensuring no cross-sandbox communication is possible.

### Key Components per Sandbox:

1. **VPC Network**: Dedicated VPC with custom CIDR block (10.X.0.0/16 where X is sandbox number)
2. **Subnet**: Private subnet with secondary ranges for services
3. **Compute Instance**: Debian-based VM with startup configuration
4. **Service Account**: Isolated identity with minimal required permissions
5. **Cloud Storage Bucket**: Dedicated storage with versioning and lifecycle policies
6. **NAT Gateway**: For outbound internet connectivity without external IPs
7. **Firewall Rules**: Comprehensive security policies enforcing isolation
8. **Secret Manager**: Encrypted storage for service account keys (Bonus)
9. **CI/CD Pipeline**: Cloud Build configuration for automated deployments (Bonus)

### Scaling Model:

- Linear scaling with sandbox count (N sandboxes = N VPCs)
- Each sandbox gets unique /16 CIDR block from 10.0.0.0/8 range
- Resource naming includes sandbox number and random suffix for uniqueness
- Parallel provisioning possible due to independent resource creation

## Isolation Strategy

### Network Isolation:

1. **VPC Level Separation**: Each sandbox has its own VPC - no peering, no shared VPC
2. **CIDR Block Assignment**: Non-overlapping ranges (10.1.0.0/16, 10.2.0.0/16, etc.)
3. **No Inter-VPC Routing**: VPCs are completely isolated at the routing level

### Firewall Rule Enforcement:

1. **Deny All Ingress (Priority 1000)**: Blocks all external traffic by default
2. **Allow Internal Only (Priority 100)**: Permits traffic within the same VPC CIDR
3. **Block Cross-Sandbox (Priority 500)**: Explicitly denies 10.0.0.0/8 traffic between VPCs
4. **IAP Access (Priority 200)**: Allows SSH via Google's Identity-Aware Proxy only
5. **Health Checks (Priority 300)**: Permits Google Cloud health check ranges

### Identity Isolation:

- Each sandbox has a dedicated service account
- Custom IAM roles scoped to sandbox-specific resources
- Conditional IAM bindings prevent cross-sandbox access
- Principle of least privilege applied throughout

## Client Access Strategy

### Primary Access Method - Identity-Aware Proxy (IAP):

```bash
gcloud compute ssh --zone us-central1-a <instance-name> --tunnel-through-iap --project <project-id>
```

**Benefits:**
- No external IPs required
- Authentication via Google Identity
- Audit logging of all access
- Works through corporate firewalls
- MFA support via Google account

### Alternative Access Methods:

1. **External IP (Optional)**: Can be enabled per sandbox if needed
2. **Service Account Keys**: For programmatic access to sandbox resources
3. **Cloud Console**: Web-based access for resource management

### Security Considerations:

- All access is logged and auditable
- IAP requires proper IAM permissions (roles/iap.tunnelResourceAccessor)
- Network egress through NAT for internet access
- No direct inbound internet access by default
- Service account keys encrypted and access-controlled
- Conditional IAM bindings ensure sandbox-only secret access

## Bonus Features Implementation

### Secret Manager Integration

Sensitive data is never exposed in Terraform outputs:
- **Service account keys**: JSON keys stored securely
- **Access control**: Conditional IAM ensures sandbox isolation
- **Helper commands**: Easy secret retrieval via gcloud CLI
- **Automatic replication**: Secrets available across regions

### CI/CD Pipeline with Cloud Build

Automated deployment pipeline includes:
- **Code validation**: Terraform fmt, validate, and security scanning (tfsec)
- **Environment awareness**: Branch-based deployment strategies
- **Manual approval**: Production deployments require explicit approval
- **Artifact storage**: Plans and deployment summaries preserved
- **Security scanning**: Infrastructure-as-code security validation

### Enhanced VM Configuration

VMs come pre-configured with essential tools:
- **Basic tools**: htop, curl, wget, git, jq for system management
- **Google Cloud SDK**: Pre-installed for GCP service interaction
- **Environment info**: Sandbox details in `~/sandbox-info.txt`
- **Secret access**: gcloud CLI configured for Secret Manager access