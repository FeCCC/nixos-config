{
  ...
}:
{
  services.openssh.openFirewall = false;

  networking.nameservers = [
    "127.0.0.1"
    "223.5.5.5"
    "119.29.29.29"
  ];

  my_config.fail2ban.enable = true;

  networking.firewall.interfaces.br-lan.allowedTCPPorts = [ 19999 ]; # netdata
}
