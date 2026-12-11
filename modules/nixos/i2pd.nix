{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.my_config.i2pd = {
    enable = lib.mkEnableOption "use i2pd" // {
      default = false;
    };
  };

  config = lib.mkIf config.my_config.i2pd.enable {
    services.i2pd = {
      enable = true;
      settings = {
        loglevel = "info";
        ipv4 = true;
        ipv6 = true;
        floodfill = true;

        # reseed.verify = true;
        meshnets.yggdrasil = config.my_config.yggdrasil.enable;

        http = {
          enabled = true;
          address = "0.0.0.0";
          port = 7070;
          strictheaders = false;
        };

        httpproxy = {
          enabled = true;
          address = "0.0.0.0";
          port = 4444;
          outproxy = "http://outproxy.acetone.i2p";
        };

        socksproxy = {
          enabled = true;
          address = "0.0.0.0";
          port = 4447;
          # outproxy.enabled 与地址键 outproxy 同名，同名不能既是标量又是集合，只能写成字符串键
          "outproxy.enabled" = true;
          outproxy = "localhost";
          outproxyport = 9050;
        };

        sam = {
          enabled = true;
          port = 7656;
        };

        i2cp = {
          enabled = true;
          port = 7654;
        };
      };
    };

    # 模块不随包安装 contrib/certificates，reseed.verify 需要它们；
    # 服务以 DynamicUser 运行，switch 阶段没有静态 i2pd 用户，文件只需可读
    system.activationScripts.i2pd-certs = {
      text = ''
        mkdir -p /var/lib/i2pd/certificates
        cp -r ${pkgs.i2pd.src}/contrib/certificates/. /var/lib/i2pd/certificates/
        chmod -R a+r /var/lib/i2pd/certificates
      '';
      deps = [ ];
    };
  };
}
