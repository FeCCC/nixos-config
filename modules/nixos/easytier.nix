{
  config,
  lib,
  pkgs,
  ...
}:

{

  sops.secrets.easytier_network_secret = { };

  sops.templates."easytier-env" = {
    content = lib.generators.toKeyValue { } {
      ET_NETWORK_NAME = "feccc-net";
      ET_NETWORK_SECRET = config.sops.placeholder.easytier_network_secret;
    };
  };

  # Magic DNS 的域名由 100.100.100.101 应答，其余域名仍走 NetworkManager 的下发 DNS
  services.resolved.enable = true;
  networking.networkmanager.dns = "systemd-resolved";
  networking.useHostResolvConf = false;

  services.resolved.settings.Resolve = {
    DNS = [ "100.100.100.101" ];
    Domains = [ "~et.internal" ];
  };

  services.easytier = {
    enable = true;
    package = pkgs.easytier-fix;
    instances.default = {
      environmentFiles = [
        config.sops.templates."easytier-env".path
      ];

      settings = {
        hostname = config.networking.hostName;
        dhcp = true;
        listeners = [
          "tcp://0.0.0.0:11010"
          "udp://0.0.0.0:11010"
          "wg://0.0.0.0:11011"
          "wss://0.0.0.0:11012"
        ];
        peers = [
          "udp://192.168.0.10:11010"
          "tcp://${config.my_config.fabric.vps}:11010"
          "udp://${config.my_config.fabric.vps}:11010"
        ];
      };
      extraSettings = {
        flags = {
          private_mode = true;
        }
        # 避免超过 WSL 的 MTU 被静默丢弃
        // lib.optionalAttrs (config.wsl.enable or false) { mtu = 1200; };
      };
      extraArgs = [
        "--secure-mode"
        "--accept-dns"
        "true"
        "--tld-dns-zone"
        "et.internal."
      ];
    };
  };

  # ---- firewall ----
  networking.firewall.allowedTCPPorts = [
    11010
    11011
    11012
  ];
  networking.firewall.allowedUDPPorts = [
    11010
    11011
  ];
}
