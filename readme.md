# On-Prem Kubernetes Topology and Inventory (Terraform)

This repository models an on-prem bare metal Kubernetes cluster as an inventory and topology source-of-truth using Terraform.
It does NOT provision servers. The nodes are assumed to be manually maintained bare metal.

## project layout 
![alt text](image.png)

## What this models

- A cluster name (intended for later GKE on-prem bare metal adoption).
- 10 racks (configurable).
- Each rack has:
  - A ToR switch with two physical uplinks for redundancy (uplink_a and uplink_b).
  - Blade capacity: 5 frontend slots and 5 backend slots (configurable).
- Two node pools:
  - Frontend: 5 nodes
  - Backend: 10 nodes
- Deterministic node placement across racks (round-robin) to avoid ambiguity.
- Optional node-specific metadata supplied via terraform.tfvars:
  - serial_number
  - bmc_ip
  - node_ip
  - node_ip_uplink_a
  - node_ip_uplink_b

If node metadata is not provided, those fields remain null.

## Why Terraform

Terraform is used here as a consistent, version-controlled way to describe topology and inventory and to output a structured JSON object.
The output can later be consumed by other automation systems (PXE, Ansible, Cluster API, bmctl workflows).

## How node placement works

Nodes are assigned to racks using a simple round-robin placement across all rack IDs:
- frontend nodes 01..N are placed on rack-01, rack-02, ... (wrapping as needed)
- backend nodes 01..N follow the same pattern

A capacity validation ensures no rack exceeds per-rack blade capacity for frontend or backend.

## Getting started

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and adjust as needed.
2. Run:

   terraform init
   terraform plan
   terraform apply

3. Inspect outputs:

   terraform output
   terraform output -json cluster_inventory > cluster_inventory.json

## Customizing node details (optional)

Edit `terraform.tfvars` to include overrides keyed by node name:

frontend_node_overrides = {
  "kdp-onprem-gke-bm-frontend-01" = {
    serial_number    = "FNT-0001"
    bmc_ip           = "10.10.1.11"
    node_ip_uplink_a = "172.16.10.11"
    node_ip_uplink_b = "172.16.20.11"
  }
}

backend_node_overrides = {
  "kdp-onprem-gke-bm-backend-01" = {
    serial_number    = "BCK-0001"
    bmc_ip           = "10.10.2.21"
    node_ip_uplink_a = "172.16.10.21"
    node_ip_uplink_b = "172.16.20.21"
  }
}

Any field can be omitted, omitted fields remain null.

## Key outputs

- racks: Rack map keyed by rack id, with ToR uplinks and blade capacity
- node_pools: Frontend and backend node lists with rack placement and network uplinks
- cluster_inventory: One structured object containing racks, node pools, and totals

## Notes and next steps

- This project intentionally avoids binding to a specific on-prem bare metal provisioning provider.
- If you want, it can be extended to render bmctl-ready YAML artifacts using templatefile() and the cluster_inventory output.
