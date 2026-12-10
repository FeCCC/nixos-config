{
  modulesPath,
  ...
}:
{
  # qemu-guest 提供 virtio，grub 走 EFI removable。
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  boot.loader = {
    efi.efiSysMountPoint = "/boot/efi";
    grub = {
      efiSupport = true;
      efiInstallAsRemovable = true;
      device = "nodev";
    };
  };

  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-uuid/A7EE-E805";
    fsType = "vfat";
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/dfe94699-c1e4-48a5-927d-91e25bd6963f";
    fsType = "ext4";
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 4096;
    }
  ];
}
