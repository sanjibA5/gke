# Secure SSH Access to Private GKE Worker Nodes

## Approach
Direct inbound SSH from the public internet is blocked. Access is brokered securely using:

1. **Identity-Aware Proxy (IAP) Tunneling:** Ingress traffic on port 22 is allowed *only* from Google's IAP backend (`35.235.240.0/20`).
2. **Google OS Login:** Bypasses manual SSH key management, relying on IAM roles.

## Execution
```bash
gcloud compute ssh <NODE_NAME> \
    --project=<PROJECT_ID> \
    --zone=<ZONE> \
    --tunnel-through-iap
