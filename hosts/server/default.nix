{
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

}
