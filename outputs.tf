output "vcn_state" {
  description = "The state of the VCN."
  value       = oci_core_vcn.internal.state
}

output "vcn_cidr" {
  description = "CIDR block of the core VCN"
  value       = oci_core_vcn.internal.cidr_block
}

output "oke_cluster_id" {
  description = "OKE cluster OCID"
  value       = oci_containerengine_cluster.oke_cluster.id
}

output "oke_cluster_kubernetes_version" {
  description = "Kubernetes version used by OKE cluster"
  value       = oci_containerengine_cluster.oke_cluster.kubernetes_version
}

output "oke_cluster_public_endpoint" {
  description = "Public Kubernetes API endpoint"
  value       = try(oci_containerengine_cluster.oke_cluster.endpoints[0].public_endpoint, null)
}

output "oke_node_pool_id" {
  description = "OKE node pool OCID"
  value       = oci_containerengine_node_pool.oke_node_pool.id
}
