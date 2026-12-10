{
  config,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "nixos-server";

  my_config.docker.enable = true;
  my_config.desktop.enable = false;
  home-manager.users = lib.genAttrs (config.my_config.normalUsers ++ [ "root" ]) (_: {
    my_config.aiTools.enable = false;
  });
}
