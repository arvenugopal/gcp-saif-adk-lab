# `gcp-saif-adk-lab`

## Description

A standalone, hands-on **Google Cloud Lab** for **SAIF (Secure AI Framework) + ADK (Agent Development Kit) + Vertex AI + GKE + VPC**. Includes complete Terraform, a sample ADK agent, step-by-step lab instructions, estimated hourly/monthly cost, and 1-command teardown.

## Objective

Give engineers a reproducible, secure GCP lab environment with private networking, GKE Autopilot, Vertex AI, Cloud KMS, Secret Manager, Workload Identity, and a `$20/month` budget guard.

---

## Execution Order (Lab First → SAIF Second)

1. **Step 1 (This Repo — Infrastructure Lab):** Provision the VPC, GKE Autopilot, KMS, Secret Manager, and Budget Alert here first.
2. **Step 2 ([`gcp-saif-demo`](https://github.com/arvenugopal/gcp-saif-demo)):** Run the SAIF Security Gateway & Demo (Model Armor, OPA policy gate, PCI-DSS / OWASP LLM / SOX controls, SHA-256 audit log) on top of this lab.
3. **Step 3 (Teardown):** Run `terraform destroy` in `infra/` when finished.

---

## Estimated Lab Cost

| Resource | Est. Cost (while running) | Notes |
|---|---|---|
| **GKE Autopilot** | ~$0.10/hr control plane + pod vCPU/RAM | Free tier covers 1 Autopilot/Zonal cluster control plane credit |
| **Cloud NAT** | ~$0.045/hr + data | Minimal for lab traffic |
| **Vertex AI (Gemini)** | Pay-per-token (~$0.01–$0.05/lab) | Includes `$20/month` Budget Alert |
| **VPC / KMS / Secret Manager** | <$1/month | Destroy immediately after lab (`$0`) |

> **Tip:** Run `terraform destroy` as soon as you finish the lab to stop all charges.

---

## Quick Start

1. Follow [docs/LAB_GUIDE.md](docs/LAB_GUIDE.md) step by step.
2. Provision infra:
   ```bash
   cd infra
   terraform init
   terraform apply -var="project_id=<YOUR_GCP_PROJECT_ID>" -var="billing_account=<YOUR_BILLING_ACCOUNT_ID>"
   ```
3. Teardown when done:
   ```bash
   terraform destroy -var="project_id=<YOUR_GCP_PROJECT_ID>" -var="billing_account=<YOUR_BILLING_ACCOUNT_ID>"
   ```

Licensed under Apache-2.0.
