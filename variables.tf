variable "compartment_id" {
  description = "OCID from your tenancy page"
  type        = string
}

variable "region" {
  description = "region where you have OCI tenancy"
  type        = string
  default     = "ap-tokyo-1"
}

variable "cluster_name" {
  description = "OKE cluster name"
  type        = string
  default     = "learn-oke-cluster"
}

variable "kubernetes_version" {
  description = "Optional Kubernetes version for OKE cluster. Set null to auto-select."
  type        = string
  default     = null
}

variable "node_pool_name" {
  description = "OKE node pool name"
  type        = string
  default     = "learn-oke-node-pool"
}

variable "node_shape" {
  description = "Compute shape for OKE worker nodes"
  type        = string
  default     = "VM.Standard.E4.Flex"
}

variable "node_shape_ocpus" {
  description = "OCPUs for flex node shapes. Set null for fixed shapes."
  type        = number
  default     = 1
}

variable "node_shape_memory_in_gbs" {
  description = "Memory (GB) for flex node shapes. Set null for fixed shapes."
  type        = number
  default     = 16
}

variable "node_count" {
  description = "Worker node count"
  type        = number
  default     = 1
}

variable "api_allowed_cidr" {
  description = "CIDR allowed to access Kubernetes API server (port 6443)"
  type        = string
  default     = "0.0.0.0/0"
}
