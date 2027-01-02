{
  lib,
  modulesPath,
  ...
}:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  boot.supportedFilesystems = [ "nfs" ];
  services.rpcbind.enable = true; # needed for NFS

  # zswap
  boot.kernelParams = [
    "zswap.enabled=1"
    "zswap.compressor=zstd"
  ];
  boot.kernel.sysctl."vm.swappiness" = 100;
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];

  hardware.cpu.amd.updateMicrocode = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/17537f34-25e4-4449-b504-457fa537f7f0";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/9FD7-2344";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
    "/mnt/NAS/appdata" = {
      device = "truenas.local:/mnt/NAS/appdata/docker";
      fsType = "nfs";
    };
    "/mnt/NAS/docker-storage" = {
      device = "truenas.local:/mnt/NAS/docker-storage";
      fsType = "nfs";
    };
    "/mnt/NAS/share" = {
      device = "truenas.local:/mnt/NAS/share";
      fsType = "nfs";
    };
  };

  systemd.services.docker = {
    # 'requires' 表示强依赖：如果挂载失败，Docker 不会启动
    requires = [
      "mnt-NAS-appdata.mount"
      "mnt-NAS-docker\\x2dstorage.mount"
      "mnt-NAS-share.mount"
    ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
