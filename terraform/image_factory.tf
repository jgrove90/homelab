# Talos Image Factory: one schematic per node, built from local.nodes (nodes.tf).
# SecureBoot (UKI) assets come from urls.iso_secureboot (boot media) and
# urls.installer_secureboot (machine.install.image). SecureBoot needs a fresh install
# and UEFI firmware in setup mode, see the migration journal.
locals {
  talos_version_tag = "v${var.talos_os_version}"

  # ucode matching the CPU vendor + the node's own extensions
  node_extensions = {
    for name, n in local.nodes :
    name => sort(distinct(concat(["siderolabs/${n.cpu_vendor}-ucode"], n.extensions)))
  }
}

# Resolves each name against the factory for this Talos version, so a typo or an
# extension that does not exist for v1.14.5 fails at plan time, not at boot time.
data "talos_image_factory_extensions_versions" "node" {
  for_each      = local.node_extensions
  talos_version = local.talos_version_tag
  exact_filters = {
    names = each.value
  }
}

resource "talos_image_factory_schematic" "node" {
  for_each = local.node_extensions
  schematic = yamlencode({
    customization = {
      systemExtensions = {
        officialExtensions = sort(data.talos_image_factory_extensions_versions.node[each.key].extensions_info[*].name)
      }
    }
  })
}

data "talos_image_factory_urls" "node" {
  for_each      = local.nodes
  talos_version = local.talos_version_tag
  schematic_id  = talos_image_factory_schematic.node[each.key].id
  platform      = "metal"
  architecture  = "amd64"
}
