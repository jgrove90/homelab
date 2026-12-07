# Single description of the three bare-metal nodes. Image Factory schematics (image_factory.tf)
# are derived from this map, and talos_config.tf generates each node's network/install patch from it.
# patch/<node>.yaml holds only what is NOT hardware-derived (kubelet args, mounts, cluster tweaks).
#
# Every "TODO(hw)" below must be confirmed from the real hardware (lscpu, lspci -nnk, lsblk)
# before the first apply. See docs/blog/baremetal-migration-journal.md.
locals {
  nodes = {
    control-plane = {
      role     = "controlplane"
      ip       = var.talos_control_plane_ip_addr
      hostname = "control-plane"
      # Verified in maintenance mode (2026-12-06): HP ProDesk 400 G6 Desktop Mini, Intel Core i3-10100T
      # (4C/8T), 1x 256 GB SATA SSD (Micron MTFDDAK256MAM-1K), Intel e1000e NIC (eno1), SecureBoot true.
      cpu_vendor = "intel"
      # Driver/firmware extensions beyond ucode. The e1000e NIC needs no firmware extension.
      extensions = [
        "siderolabs/i915", # "just in case" (owner request); the i3-10100T has an Intel iGPU, unused on a control plane
      ]
      # install_disk is a CEL expression (UnattendedInstallConfig.provisioning.diskSelector.match).
      # SATA, not NVMe, on this box. The USB install stick reports transport "usb", so it cannot match.
      install_disk = "disk.transport == \"sata\""
      # DESTRUCTIVE, owner-approved 2026-12-06: erase the whole install disk (the HP SSD) at install time.
      wipe_install_disk = true
      nic               = { hardwareAddr = "30:24:a9:82:19:f5" } # eno1, e1000e
      labels            = {}
      # Extra patch files from patch/ appended after the node patch (volumes, etc.)
      extra_patches = []
    }

    worker-01 = {
      role     = "worker"
      ip       = var.talos_worker_01_ip_addr
      hostname = "intel-worker-1"
      # Verified on host severen (2026-12-06): Intel Core i5-12450H (12 threads), 31 GiB, UEFI, TPM 2.0 present,
      # 1x Lexar NM6A1 NVMe 512GB, 1x Intel I226-V 2.5GbE (igc) + RTL8852BE wifi,
      # Intel Alder Lake-P GT1 iGPU [8086:46a3] (currently bound to vfio-pci for the VM passthrough).
      cpu_vendor = "intel"
      extensions = [
        "siderolabs/i915",            # Alder Lake-P (gen12) is supported by i915; xe/mei not needed
        "siderolabs/kata-containers", # no glibc extension needed (confirmed by owner)
      ]
      install_disk      = "disk.transport == \"nvme\""           # the only disk
      wipe_install_disk = true                                   # DESTRUCTIVE, owner-approved 2026-12-06: erases severen's whole NVMe (Proxmox) at install time
      nic               = { hardwareAddr = "e0:51:d8:16:ad:eb" } # enp3s0 on the Proxmox host; MAC is unchanged on bare metal
      labels            = { "hardware.type" = "intel-gpu" }      # Plex/intel-gpu-plugin select on this
      # Extra patch files from patch/ appended after the node patch (volumes, etc.)
      extra_patches = []
    }

    worker-02 = {
      role     = "worker"
      ip       = var.talos_worker_02_ip_addr
      hostname = "amd-worker-2"
      # Verified on host imre (2026-12-06): AMD Ryzen 7 5825U (8C/16T), 28 GiB, UEFI,
      # 1x Lexar NM6A1 NVMe 512GB, 2x Realtek RTL8125 2.5GbE (r8169) + MediaTek MT7922 wifi, AMD Barcelo iGPU.
      cpu_vendor = "amd"
      extensions = [
        "siderolabs/amdgpu",
        "siderolabs/realtek-firmware", # RTL8125 needs firmware blobs; a node without network cannot be configured
        "siderolabs/kata-containers",  # no glibc extension needed (confirmed by owner)
      ]
      install_disk      = "disk.transport == \"nvme\"" # the only disk; Prometheus space must come from it (see ADR 0009 follow-up)
      wipe_install_disk = true                         # DESTRUCTIVE, owner-approved 2026-12-06: erases imre's whole NVMe (Proxmox) at install time
      # Two identical NICs, so "physical = true" would match both. Select the cabled port by MAC
      # (enp1s0 on the Proxmox host). The MAC is unchanged on bare metal.
      nic    = { hardwareAddr = "84:47:09:4a:7b:42" }
      labels = {}
      # Extra patch files from patch/ appended after the node patch (volumes, etc.)
      extra_patches = ["worker-02-ephemeral-cap.yaml", "worker-02-prometheus-volume.yaml"]
    }
  }
}
