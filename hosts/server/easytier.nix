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

  services.easytier.instances.default = {
    settings = {
      peers = lib.mkForce [ ];
      dhcp = lib.mkForce false;
      ipv4 = lib.mkForce "10.126.126.1/24";
    };
    extraArgs = [ "--relay-network-whitelist" ];
  };

  services.easytier.instances.gaming = {
    environmentFiles = [
      config.sops.templates."easytier-gaming-env".path
    ];

    settings = {
      hostname = config.networking.hostName;
      dhcp = false;
      ipv4 = "10.125.125.1/24";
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
