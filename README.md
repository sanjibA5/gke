# Secure Private GKE Infrastructure & Application Stack

This repository contains Infrastructure as Code (Terraform) and Kubernetes manifests to provision a highly secure, private-only Google Kubernetes Engine (GKE) environment on GCP, and deploy an internally routed HAProxy and Tomcat application stack.

The architecture adheres to strict enterprise security standards: worker nodes and the GKE control plane have **no public IP addresses**, and operational SSH access is securely managed via Google Cloud Identity-Aware Proxy (IAP) and OS Login.

---

## 🏗️ Architecture Overview

1. **Network:** Custom VPC, isolated regional subnets, Cloud Router, and Cloud NAT for secure outbound internet access.
2. **Compute:** Private GKE Cluster with Shielded Nodes, Workload Identity, and a custom least-privilege Service Account.
3. **Application:** A scalable Tomcat deployment fronted by an HAProxy load balancer, utilizing native Kubernetes Service Discovery (Internal ClusterIP & NodePort).
4. **Security:** Zero public ingress. All administrative SSH access to worker nodes is tunneled through GCP IAP.

---

## 📋 Prerequisites

Before you begin, ensure you have the following tools installed and configured:

* [Git](https://git-scm.com/downloads)
* [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install)
* [Terraform](https://developer.hashicorp.com/terraform/downloads) (v1.3.0+)
* [Kubernetes CLI (`kubectl`)](https://kubernetes.io/docs/tasks/tools/)
* A Google Cloud Project with billing enabled.

---

## 🚀 Step 1: Clone the Repository

Clone this repository to your local machine and navigate into the project directory:

```bash
git clone [https://github.com/your-username/gcp-private-gke-assessment.git](https://github.com/sanjibA5/gke.git)

# Login to Google Cloud
gcloud auth login

# Set your target project
gcloud config set project YOUR_GCP_PROJECT_ID

# Generate Application Default Credentials for Terraform
gcloud auth application-default login

cd terraform

terraform init

terraform plan \
  -var="project_id=YOUR_GCP_PROJECT_ID" \
  -var-file="environments/dev/terraform.tfvars"

  terraform apply \
  -var="project_id=YOUR_GCP_PROJECT_ID" \
  -var-file="environments/dev/terraform.tfvars"

gcloud compute ssh YOUR_BASTION_INSTANCE_NAME \
    --zone=YOUR_BASTION_ZONE \
    --tunnel-through-iap

gcloud container clusters get-credentials dev-cluster \
    --region=us-central1 \
    --internal-ip \
    --project=YOUR_GCP_PROJECT_ID    

cd ../k8s

kubectl apply -f tomcat.yaml

kubectl apply -f haproxy.yaml

# Check if pods are running
kubectl get pods

# Check if services are registered
kubectl get svc

# Check HAProxy logs to ensure it discovered the Tomcat backend
kubectl logs -l app=haproxy