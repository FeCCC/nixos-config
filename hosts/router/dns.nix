{
  config,
  lib,
  ...
}:
{
  # dnsmasq 的唯一上游：dnsdist 按健康检查在 mihomo 与 223.5.5.5 之间选择
  services.dnsdist = {
    enable = true;
    listenAddress = "127.0.0.1";
    listenPort = 5335;

    extraConfig = ''
      setACL({'127.0.0.1/32'})

      newServer({
        address = '127.0.0.1:7874',
        name = 'mihomo',
        order = 1,
        checkName = 'www.baidu.com',
        checkType = 'A',
        checkInterval = 3,
        checkTimeout = 1000,
        maxCheckFailures = 3,
        rise = 2,
        mustResolve = true,
      })

      newServer({
        address = '223.5.5.5:53',
        name = 'alidns',
        order = 2,
        checkName = 'www.baidu.com',
        checkType = 'A',
        checkInterval = 10,
        checkTimeout = 1000,
        maxCheckFailures = 3,
        rise = 2,
        mustResolve = true,
      })

      setServerPolicy(firstAvailable)
    '';
  };

  services.dnsmasq = {
    enable = true;

    settings = {
      # 只监听 LAN / WG / 回环地址；bind-dynamic 真正按接口绑定，
      # 不占 0.0.0.0:53，把 127.0.0.53:53 留给 systemd-resolved
      "bind-dynamic" = true;
      interface = [
        "br-lan"
        "wg0"
        "lo"
      ];

      # 只走 server 指定的上游（dnsdist 做 mihomo / 备用的切换）
      no-resolv = true;
      server = [
        "127.0.0.1#5335"
        "/local/127.0.0.53"
      ];

      # 不缓存，上游挂掉时立即失败
      cache-size = 0;

      # 域名及其所有子域都答这个地址
      address = [ "/feccc.site/192.168.200.200" ];

      dhcp-range = [ "192.168.0.1,192.168.255.254,255.255.0.0,12h" ];
    };
  };

  # mDNS 由 systemd-resolved 承担（mdns.nix 已开 MulticastDNS），
  # dnsmasq 把 .local 查询转给 resolved 的 stub，由它去 br-lan 上发 mDNS 查询
  services.resolved.settings.Resolve = {
    DNS = lib.mkForce [ "127.0.0.1" ];
    Domains = lib.mkForce [ ];
    FallbackDNS = [ ];
  };

  # 本机解析不绕回 dnsmasq
  services.dnsmasq.resolveLocalQueries = false;

  networking.firewall.interfaces.br-lan = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [
      53
      5353
    ];
  };
}
