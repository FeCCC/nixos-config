{
  config,
  lib,
  ...
}:
{
  sops.secrets.easytier_gaming_net_secret = { };

  sops.templates."easytier-gaming-env" = {
    content = lib.generators.toKeyValue { } {
      ET_NETWORK_NAME = "gaming-net";
      ET_NETWORK_SECRET = config.sops.placeholder.easytier_gaming_net_secret;
    };
  };

  services.easytier.instances.default.extraArgs = [ "--relay-network-whitelist" ];

  services.easytier.instances.gaming = {
    environmentFiles = [
      config.sops.templates."easytier-gaming-env".path
    ];

    settings = {
      hostname = config.networking.hostName;
      dhcp = true;
      listeners = [
        "tcp://0.0.0.0:11020"
        "udp://0.0.0.0:11020"
        "wg://0.0.0.0:11021"
      ];
    };
    extraSettings = {
      flags = {
        private_mode = false;
      };
    };
    extraArgs = [
      "--relay-network-whitelist"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    11020
    11021
  ];
  networking.firewall.allowedUDPPorts = [
    11020
    11021
  ];
}
