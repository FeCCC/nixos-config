{
  config,
  lib,
  inputs,
  ...
}:
{
  imports = [ inputs.freenet.nixosModules.default ];

  options.my_config.freenet.enable = lib.mkEnableOption "Freenet node";

  config = lib.mkIf config.my_config.freenet.enable {
    services.freenet-node = {
      enable = true;
      extraArgs = [
        "--ws-api-address"
        "::" # LAN 访问客户端 API
        "--allowed-host"
        "${config.networking.hostName}.local:7509" # Host 头须与浏览器发送的一致，含端口
      ];
    };
    networking.firewall.allowedTCPPorts = [ 7509 ]; # freenet-node 客户端 API
  };
}
