# 网络基础：网桥 / 静态地址 / IPv4 转发 / NAT / nftables 策略 / 端口转发。
{ lib, ... }:
{
  # 用 networkd 管理接口，IPv6 PD 需要
  networking.useNetworkd = true;

  # networkd 重启时保留其他程序（mihomo TUN）加的路由规则
  systemd.network.config.networkConfig.ManageForeignRoutingPolicyRules = false;

  # 避免 resolved 占用 53 端口
  services.resolved.enable = lib.mkForce false;

  # 保持 eth* 命名，桥成员才对得上
  networking.usePredictableInterfaceNames = false;

  # eth0 只做 PPPoE 裸口，不分配地址
  networking.interfaces.eth0.useDHCP = false;

  networking.bridges.br-lan.interfaces = [
    "eth1"
    "eth2"
    "eth3"
  ];

  networking.interfaces.br-lan = {
    useDHCP = false;
    ipv4.addresses = [
      {
        address = "192.168.0.10";
        prefixLength = 16;
      }
    ];
  };

  # 内核网络栈调优：网关承担 NAT 与代理流量，按角色放宽默认值。
  # nf_conntrack 是模块，开机预加载后 net.netfilter.* sysctl 才存在。
  boot.kernelModules = [ "nf_conntrack" ];
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;

    # NAT 连接跟踪表：放宽容积，ESTABLISHED 空闲 2 小时即过期，避免失效会话占满表
    "net.netfilter.nf_conntrack_max" = 262144;
    "net.netfilter.nf_conntrack_tcp_timeout_established" = 7440;

    # 多队列收包与软中断预算
    "net.core.netdev_max_backlog" = 16384;
    "net.core.netdev_budget" = 600;
    "net.core.netdev_budget_usecs" = 8000;

    # NAT 与代理连接的源端口池、TCP 监听队列与长连接行为
    "net.ipv4.ip_local_port_range" = "10240 65000";
    "net.ipv4.tcp_max_syn_backlog" = 4096;
    "net.ipv4.tcp_slow_start_after_idle" = 0;
    "net.ipv4.tcp_fastopen" = 3;
    "net.ipv4.tcp_mtu_probing" = 1;

    # 邻居表（ARP / NDP）回收阈值，避免设备多时 neighbour table overflow
    "net.ipv4.neigh.default.gc_thresh1" = 512;
    "net.ipv4.neigh.default.gc_thresh2" = 2048;
    "net.ipv4.neigh.default.gc_thresh3" = 4096;
    "net.ipv6.neigh.default.gc_thresh1" = 512;
    "net.ipv6.neigh.default.gc_thresh2" = 2048;
    "net.ipv6.neigh.default.gc_thresh3" = 4096;
  };

  networking.nat = {
    enable = true;
    internalInterfaces = [ "br-lan" ];
    externalInterface = "pppoe-wan";
    forwardPorts = [
      {
        sourcePort = 6881;
        destination = "192.168.42.16:6881";
        proto = "tcp";
      }
      {
        sourcePort = 6881;
        destination = "192.168.42.16:6881";
        proto = "udp";
      }
    ];
  };

  networking.nftables.enable = true;

  # PPPoE 出口 MTU 小于 LAN：在 postrouting mangle 钩子把转发 TCP 的 MSS 钳到路由 MTU，
  # 避免 LAN 侧按 1500 协商的大包只能靠对端响应 ICMP frag-needed 才能收敛。
  networking.nftables.tables."mss-clamp" = {
    family = "inet";
    content = ''
      chain postrouting {
        type filter hook postrouting priority mangle; policy accept;
        oifname "pppoe-wan" tcp flags syn tcp option maxseg size set rt mtu
      }
    '';
  };

  networking.firewall = {
    enable = true;
    # 用 ICMP/RST 拒绝，不静默丢弃
    rejectPackets = true;

    # forward 链默认 drop，放行已建立/相关连接、DNAT 端口转发、ICMPv6，以及下列源接口的流量
    filterForward = true;
    extraForwardRules = ''
      iifname { "br-lan", "wg0", "tun0" } accept
    '';

    # 端口按接口声明（interfaces.<iface>）；全局列表固定为空，覆盖共享模块追加的全局端口（例如 netdata、easytier）
    allowedTCPPorts = lib.mkForce [ ];
    allowedUDPPorts = lib.mkForce [ ];

    interfaces.br-lan = {
      allowedTCPPorts = [ 22 ];
      allowedUDPPorts = [ 67 ];
    };

    # 11010 监听在本机 0.0.0.0，从 WAN 到达时不需要地址转换
    interfaces.pppoe-wan = {
      allowedTCPPorts = [ 11010 ];
      allowedUDPPorts = [ 11010 ];
    };
  };

  # 接受 tun0 进来的流量
  networking.firewall.extraInputRules = ''
    iifname "tun0" counter accept comment "easytier: input from tun0"
  '';
}
