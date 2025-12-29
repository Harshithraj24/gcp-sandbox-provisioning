# Thinking Questions - Answers

## Question 1: Scaling & Multi-Tenancy

### Current Limitations at 100+ Sandboxes:

When reaching 100+ sandboxes in a single project, several challenges emerge:

1. **VPC Quota Limits**: Default quota is ~50 VPCs per project
2. **Firewall Rule Complexity**: Managing 600+ rules becomes error-prone
3. **IAM Policy Size**: Policy documents have size limits that get exceeded

### Proposed Architecture Changes:

#### Phase 1: Project-Based Isolation (50-100 sandboxes)
```
Organization
├── Sandbox Projects Folder
│   ├── sandbox-group-1 (25 sandboxes)
│   ├── sandbox-group-2 (25 sandboxes)
│   └── sandbox-group-3 (25 sandboxes)
└── Shared Services Project
    ├── Centralized Logging
    ├── Monitoring
    └── Security Scanning
```

#### Phase 2: Hierarchical Structure (100+ sandboxes)
```
Organization
├── Environment Folders (Dev/Staging/Prod)
│   └── Team Folders
│       └── Sandbox Projects (5-10 sandboxes each)
└── Platform Services Folder
    └── Shared Services Project
```

### Implementation Strategy:

1. **When to Introduce Projects**: 
   - Start at 40-45 sandboxes to avoid quota issues
   - One project per 20-25 sandboxes for manageable scope

2. **Why Projects over VPCs**:
   - Hard isolation boundary
   - Independent quotas and billing
   - Cleaner IAM boundaries
   - Better compliance and audit trails

### Shared Services Architecture:

1. **Centralized Logging**:
   ```terraform
   resource "google_logging_organization_sink" "central_sink" {
     name         = "central-sandbox-logs"
     destination  = "logging.googleapis.com/projects/${shared_project}/logs"
     filter       = "resource.labels.project_id:\"sandbox-*\""
     include_children = true
   }
   ```

2. **Cross-Project Connectivity**:
   - Use Private Service Connect for shared services
   - Implement hub-and-spoke VPN for management access
   - Deploy Cloud Armor for centralized security policies

## Question 2: Kubernetes Alternative

### Single GKE Cluster Isolation Strategy:

#### 1. Namespace-Based Isolation:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: sandbox-1
  labels:
    sandbox-id: "1"
    isolation: "strict"
```

#### 2. Multi-Layer Security Model:

**Network Policies**:
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: sandbox-isolation
  namespace: sandbox-1
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          sandbox-id: "1"
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          sandbox-id: "1"
  - to:
    - namespaceSelector: {}
    ports:
    - protocol: TCP
      port: 53  # DNS
```


### Google Managed Services Integration:

#### 1. BigQuery Access via Workload Identity:

```terraform
resource "google_service_account" "sandbox_k8s_sa" {
  account_id = "sandbox-${var.sandbox_id}-k8s"
}

resource "google_project_iam_member" "bigquery_user" {
  role   = "roles/bigquery.dataEditor"
  member = "serviceAccount:${google_service_account.sandbox_k8s_sa.email}"
  
  condition {
    title      = "sandbox_dataset_only"
    expression = "resource.name.startsWith(\"projects/${var.project}/datasets/sandbox_${var.sandbox_id}\")"
  }
}

resource "kubernetes_service_account" "sandbox_ksa" {
  metadata {
    name      = "sandbox-workload"
    namespace = "sandbox-${var.sandbox_id}"
    annotations = {
      "iam.gke.io/gcp-service-account" = google_service_account.sandbox_k8s_sa.email
    }
  }
}
```

#### 2. Additional Isolation Measures:

- **OPA/Gatekeeper**: For policy enforcement
- **Node Pool Isolation**: Dedicated node pools with taints/tolerations for high-security sandboxes
