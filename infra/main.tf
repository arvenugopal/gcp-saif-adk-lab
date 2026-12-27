terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "billing_account" {
  type        = string
  description = "GCP Billing Account ID for the $20/mo budget alert"
}

variable "region" {
  type    = string
  default = "us-central1"
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. VPC & Private Subnet + Cloud NAT
resource "google_compute_network" "vpc" {
  name                    = "saif-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "private" {
  name                     = "saif-private-subnet"
  ip_cidr_range            = "10.10.0.0/24"
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true
}

resource "google_compute_router" "router" {
  name    = "saif-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "saif-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# 2. Private GKE Autopilot Cluster
resource "google_container_cluster" "gke" {
  name             = "saif-gke"
  location         = var.region
  enable_autopilot = true
  network          = google_compute_network.vpc.id
  subnetwork       = google_compute_subnetwork.private.id

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }
}

# 3. Artifact Registry, Cloud KMS, Secret Manager, Workload Identity
resource "google_artifact_registry_repository" "repo" {
  location      = var.region
  repository_id = "saif-repo"
  format        = "DOCKER"
}

resource "google_kms_key_ring" "keyring" {
  name     = "saif-lab-keyring"
  location = var.region
}

resource "google_kms_crypto_key" "cmek" {
  name     = "saif-lab-cmek"
  key_ring = google_kms_key_ring.keyring.id
}

resource "google_secret_manager_secret" "config" {
  secret_id = "saif-adk-config"
  replication {
    auto {}
  }
}

resource "google_service_account" "adk_agent" {
  account_id   = "saif-adk-agent"
  display_name = "SAIF ADK Agent (Workload Identity)"
}

# 4. $20/month Lab Budget Alert
resource "google_billing_budget" "lab_budget" {
  billing_account = var.billing_account
  display_name    = "SAIF ADK Lab $20/mo Budget"

  budget_filter {
    projects = ["projects/${var.project_id}"]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = "20"
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 0.9
  }
}
