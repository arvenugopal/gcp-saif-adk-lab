# Step-by-Step GCP SAIF + ADK + Vertex AI Lab Guide

## Prerequisites
- `gcloud` CLI authenticated (`gcloud auth login` & `gcloud auth application-default login`)
- `terraform` >= 1.6.0
- `kubectl`

## Step 1: Enable Required GCP APIs

```bash
export PROJECT_ID="<YOUR_GCP_PROJECT_ID>"
gcloud config set project $PROJECT_ID
gcloud services enable \
  compute.googleapis.com \
  container.googleapis.com \
  aiplatform.googleapis.com \
  modelarmor.googleapis.com \
  artifactregistry.googleapis.com \
  cloudkms.googleapis.com \
  secretmanager.googleapis.com \
  billingbudgets.googleapis.com
```

## Step 2: Provision VPC, GKE Autopilot, KMS & Budget Alert

```bash
cd infra
terraform init
terraform apply \
  -var="project_id=$PROJECT_ID" \
  -var="billing_account=<YOUR_BILLING_ACCOUNT_ID>"
```

## Step 3: Connect `kubectl` to Private GKE

```bash
gcloud container clusters get-credentials saif-gke --region us-central1 --project $PROJECT_ID
kubectl get nodes
```

## Step 4: Run the Sample ADK + Vertex AI Agent

```bash
cd ../agent
python3 app.py
```

## Step 5: Teardown (Stop All Lab Charges)

```bash
cd ../infra
terraform destroy \
  -var="project_id=$PROJECT_ID" \
  -var="billing_account=<YOUR_BILLING_ACCOUNT_ID>"
```
