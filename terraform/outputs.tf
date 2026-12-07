output "talosconfig" {
  value     = data.talos_client_configuration.talos_config.talos_config
  sensitive = true
}

output "kubeconfig" {
  value     = talos_cluster_kubeconfig.kubeconfig.kubeconfig_raw
  sensitive = true
}

output "talosconfig_path" {
  value = local.talosconfig_file_path
}

output "kubeconfig_path" {
  value = local.kubeconfig_file_path
}

output "control_plane_ip" {
  value = local.control_plane.ip
}

output "worker_ips" {
  value = [for n in local.nodes : n.ip if n.role == "worker"]
}

output "machineconfigs" {
  value     = { for name, c in data.talos_machine_configuration.node : name => c.machine_configuration }
  sensitive = true
}

output "node_images" {
  description = "Image Factory schematic ID, SecureBoot ISO and SecureBoot installer per node"
  value = {
    for name, u in data.talos_image_factory_urls.node : name => {
      schematic_id         = talos_image_factory_schematic.node[name].id
      iso_secureboot       = u.urls.iso_secureboot
      installer_secureboot = u.urls.installer_secureboot
    }
  }
}
