# UPnP IGD / NAT-PMP / PCP：LAN 设备向路由器请求动态端口映射。
{ ... }:

{
  services.miniupnpd = {
    enable = true;
    externalInterface = "pppoe-wan";
    internalIPs = [ "br-lan" ];
    natpmp = true;
    appendConfig = ''
      http_port=5000
      allow 1024-65535 192.168.0.0/16 1024-65535
      deny 0-65535 0.0.0.0/0 0-65535
    '';
  };

  networking.firewall.interfaces.br-lan = {
    allowedTCPPorts = [ 5000 ]; # UPnP HTTP/SOAP
    allowedUDPPorts = [
      1900
      5351
    ]; # SSDP 发现 / NAT-PMP
  };
}
