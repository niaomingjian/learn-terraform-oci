terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
    }
  }
}

provider "oci" {
  region              = var.region
  auth                = "SecurityToken"
  config_file_profile = "learn-terraform"
}

data "oci_containerengine_cluster_option" "oke" {
  cluster_option_id = "all"
  compartment_id    = var.compartment_id
}

locals {
  cluster_kubernetes_version = coalesce(
    var.kubernetes_version,
    data.oci_containerengine_cluster_option.oke.kubernetes_versions[0]
  )
}

resource "oci_core_vcn" "internal" {
  dns_label      = "internal"
  cidr_block     = "172.16.0.0/20"
  compartment_id = var.compartment_id
  display_name   = "My internal VCN"
}

resource "oci_core_internet_gateway" "oke_igw" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.internal.id
  display_name   = "oke-igw"
  enabled        = true
}

resource "oci_core_route_table" "oke_public_rt" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.internal.id
  display_name   = "oke-public-rt"

  route_rules {
    network_entity_id = oci_core_internet_gateway.oke_igw.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }
}

resource "oci_core_security_list" "oke_public_sl" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.internal.id
  display_name   = "oke-public-sl"

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  ingress_security_rules {
    protocol = "6"
    source   = var.api_allowed_cidr

    tcp_options {
      min = 6443
      max = 6443
    }
  }

  ingress_security_rules {
    protocol = "all"
    source   = oci_core_vcn.internal.cidr_block
  }
}

resource "oci_core_subnet" "oke_api" {
  vcn_id                     = oci_core_vcn.internal.id
  cidr_block                 = "172.16.0.0/24"
  compartment_id             = var.compartment_id
  display_name               = "oke-api-subnet"
  prohibit_public_ip_on_vnic = false
  dns_label                  = "okeapi"
  route_table_id             = oci_core_route_table.oke_public_rt.id
  security_list_ids          = [oci_core_security_list.oke_public_sl.id]
}

resource "oci_core_subnet" "oke_nodes" {
  vcn_id                     = oci_core_vcn.internal.id
  cidr_block                 = "172.16.1.0/24"
  compartment_id             = var.compartment_id
  display_name               = "oke-node-subnet"
  prohibit_public_ip_on_vnic = false
  dns_label                  = "okenode"
  route_table_id             = oci_core_route_table.oke_public_rt.id
  security_list_ids          = [oci_core_security_list.oke_public_sl.id]
}

resource "oci_containerengine_cluster" "oke_cluster" {
  compartment_id     = var.compartment_id
  name               = var.cluster_name
  vcn_id             = oci_core_vcn.internal.id
  kubernetes_version = local.cluster_kubernetes_version
  type               = "BASIC_CLUSTER"

  endpoint_config {
    is_public_ip_enabled = true
    subnet_id            = oci_core_subnet.oke_api.id
  }

  options {
    service_lb_subnet_ids = [oci_core_subnet.oke_api.id]
  }
}

data "oci_containerengine_node_pool_option" "oke" {
  compartment_id        = var.compartment_id
  node_pool_option_id   = oci_containerengine_cluster.oke_cluster.id
  node_pool_k8s_version = oci_containerengine_cluster.oke_cluster.kubernetes_version
}

resource "oci_containerengine_node_pool" "oke_node_pool" {
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  name           = var.node_pool_name
  node_shape     = var.node_shape

  kubernetes_version  = oci_containerengine_cluster.oke_cluster.kubernetes_version
  subnet_ids          = [oci_core_subnet.oke_nodes.id]
  quantity_per_subnet = var.node_count

  node_source_details {
    image_id    = data.oci_containerengine_node_pool_option.oke.sources[0].image_id
    source_type = "IMAGE"
  }

  dynamic "node_shape_config" {
    for_each = var.node_shape_ocpus != null && var.node_shape_memory_in_gbs != null ? [1] : []
    content {
      ocpus         = var.node_shape_ocpus
      memory_in_gbs = var.node_shape_memory_in_gbs
    }
  }
}
