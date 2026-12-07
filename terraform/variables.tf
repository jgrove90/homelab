variable "talos_os_version" {
  description = "The version of Talos Linux to use"
  type        = string
  default     = "1.14.5"
}

variable "kubernetes_version" {
  description = "The version of Kubernetes to run on the cluster"
  type        = string
  default     = "1.37.1"
}

variable "cluster_name" {
  description = "The name of the cluster"
  type        = string
  default     = "homelab"
}

variable "default_gateway" {
  description = "The gateway for the network"
  type        = string
  default     = "192.168.1.1"
}

variable "talos_control_plane_ip_addr" {
  description = "The IP address of the control plane node (severen)"
  type        = string
  default     = "192.168.1.19"
}

variable "talos_worker_01_ip_addr" {
  description = "The IP address of the first worker node (severen)"
  type        = string
  default     = "192.168.1.20"
}

variable "talos_worker_02_ip_addr" {
  description = "The IP address of the second worker node (imre)"
  type        = string
  default     = "192.168.1.15"
}

variable "talosconfig_output_path" {
  description = "Optional override for the generated talosconfig path on the machine running Terraform"
  type        = string
  default     = "~/.talos/talosconfig"
}

variable "kubeconfig_output_path" {
  description = "Optional override for the generated kubeconfig path on the machine running Terraform"
  type        = string
  default     = "~/.talos/kubeconfig"
}

variable "kubeconfig_certificate_renewal_duration" {
  description = "How far ahead of expiry Terraform should renew the generated kubeconfig certificate"
  type        = string
  default     = "8760h"
}

variable "talos_cluster_health_timeout" {
  description = "How long Terraform should wait for the Talos cluster health check"
  type        = string
  default     = "10m"
}

variable "talos_cluster_health_skip_kubernetes_checks" {
  description = "Skip Kubernetes component checks during the Talos cluster health gate"
  type        = bool
  default     = false
}

variable "sops_age_key_file_path" {
  description = "Path to the local Age private key that Flux should use for SOPS decryption"
  type        = string
  default     = "~/.sops/age.agekey"
}

variable "reconcile_flux_sops_age_secret" {
  description = "When true, Terraform will apply or update the Flux sops-age secret using kubectl after kubeconfig generation"
  type        = bool
  default     = true
}

variable "flux_sops_secret_namespace" {
  description = "Namespace that contains the Flux SOPS decryption secret"
  type        = string
  default     = "flux-system"
}

variable "flux_sops_secret_name" {
  description = "Name of the Flux SOPS decryption secret"
  type        = string
  default     = "sops-age"
}

variable "enabled_nodes" {
  description = "Nodes Terraform should configure in this run. Install bare metal one node at a time: boot a node from its SecureBoot ISO, then apply with just that node (plus control-plane, which is always required)."
  type        = set(string)
  default     = ["control-plane", "worker-01", "worker-02"]

  validation {
    condition     = contains(var.enabled_nodes, "control-plane")
    error_message = "control-plane must always be in enabled_nodes: it hosts the cluster endpoint and is the bootstrap node."
  }
}

variable "node_nameservers" {
  description = "DNS servers written into every node's Talos network config"
  type        = list(string)
  default     = ["75.75.75.75", "8.8.8.8"]
}
