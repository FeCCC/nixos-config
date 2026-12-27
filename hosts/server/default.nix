{
  config,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./frps.nix
    ./easytier.nix
  ];

  networking.hostName = "nixos-server";

  my_config.docker.enable = true;
  my_config.desktop.enable = false;
  my_config.fail2ban.enable = true;

  home-manager.users = lib.genAttrs (config.my_config.normalUsers ++ [ "root" ]) (_: {
    my_config.aiTools.enable = false;
  });

  networking.firewall.allowedTCPPorts = [
    25 # 25-SMTP
    80
    443
    222
    465 # 465-ESMTP
    993 # 993-IMAP4
    995 # 995-POP3S
    9090 # wol
  ];
  networking.firewall.allowedUDPPorts = [
    51820
  ];
}
