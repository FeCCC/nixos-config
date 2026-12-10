{
  config,
  lib,
  ...
}:
{
  sops.secrets.frp_token = { };
  sops.secrets.frp_admin_pwd = { };

  sops.templates."frps-env" = {
    content = lib.generators.toKeyValue { } {
      FRPS_TOKEN = config.sops.placeholder.frp_token;
      FRPS_WEB_PASSWORD = config.sops.placeholder.frp_admin_pwd;
    };
  };

  services.frp.instances.aliyun = {
    enable = true;
    role = "server";
    environmentFiles = [
      config.sops.templates."frps-env".path
    ];
    settings = {
      bindPort = 7000;
      kcpBindPort = 7001;
      quicBindPort = 7002;
      webServer = {
        addr = "0.0.0.0";
        port = 7500;
        user = "admin";
        password = "{{ .Envs.FRPS_WEB_PASSWORD }}";
      };
      auth = {
        method = "token";
        token = "{{ .Envs.FRPS_TOKEN }}";
      };
      log = {
        to = "console";
        level = "info";
      };
    };
  };

  # frps 端口
  networking.firewall.allowedTCPPorts = [
    7000 # tcp
    7500 # webui
  ];
  networking.firewall.allowedUDPPorts = [
    7001 # kcp
    7002 # quic
  ];
}
