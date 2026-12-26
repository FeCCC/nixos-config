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
      # 只走 server 指定的那一个上游（dnsdist 做 mihomo / 备用的切换）
      no-resolv = true;
      server = [ "127.0.0.1#5335" ];

      # 不缓存，上游挂掉时立即失败
      cache-size = 0;

      # 域名及其所有子域都答这个地址
      address = [ "/feccc.site/192.168.200.200" ];

      dhcp-range = [ "192.168.0.1,192.168.255.254,255.255.0.0,12h" ];

      # .local 属于 mDNS；避免 .local 查询转发给上游
      local = [ "/local/" ];
    };
  };

  # mDNS：avahi 应答 router.local；nssmdns4 让本机解析 .local 走 mDNS
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = false;
    settings = {
      server.allow-interfaces = [ "br-lan" ];
      publish = {
        disable-publishing = false;
        publish-addresses = true;
      };
    };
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
