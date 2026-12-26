{ lib, ... }:
{
  # systemd-resolved 的 mDNS 应答（<hostname>.local），以及它需要的 UDP 5353 入站
  services.resolved.enable = lib.mkDefault true;
  services.resolved.settings.Resolve.MulticastDNS = true;
  networking.firewall.allowedUDPPorts = [ 5353 ];
}
