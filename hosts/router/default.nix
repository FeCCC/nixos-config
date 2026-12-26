{ lib, ... }:
{
  imports = [
    ./hardware.nix
    ./net.nix
    ./wan.nix
    ./ipv6-pd.nix
    ./mihomo.nix
    ./dns.nix
    ./tunnels.nix
    ./admin.nix
  ];

  networking.hostName = "router";

  # 避免 NetworkManager 接管网卡并顶掉静态地址
  networking.networkmanager.enable = lib.mkForce false;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [
    "zswap.enabled=1"
    "zswap.compressor=zstd"
  ];

  boot.kernel.sysctl."vm.swappiness" = 100;

  my_config.desktop.enable = false;
  my_config.docker.enable = false;
  my_config.hermes-agent.enable = false;

  my_config.netdata = {
    enable = true;
    parentHost = "mikoto.local";
  };
}
