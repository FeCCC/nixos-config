{
  config,
  lib,
  pkgs,
  ...
}:
let
  domain = "feccc.site";
in
{
  security.acme = {
    acceptTerms = true;
    certs.${domain} = {
      extraDomainNames = [ "*.${domain}" ];
      dnsProvider = "tencentcloud";
      # 直查权威 NS，避开内网/递归缓存的假已传播
      dnsAuthoritativePropagationCheck = true;
      environmentFile = config.sops.templates."acme-env".path;
      postRun = ''
        CERT_DOMAIN=${domain} ${pkgs.bash}/bin/bash ${config.sops.secrets.cert_deploy_script.path}
      '';
    };
  };

  sops.secrets = {
    tencentcloud_secret_id = { };
    tencentcloud_secret_key = { };
    deploy_env = {
      sopsFile = ../../secrets/cert-deploy.yaml;
    };
    cert_deploy_script = {
      sopsFile = ../../secrets/cert-deploy.yaml;
      mode = "0400";
    };
  };

  sops.templates."acme-env" = {
    owner = "acme";
    content =
      lib.generators.toKeyValue { } {
        TENCENTCLOUD_SECRET_ID = config.sops.placeholder.tencentcloud_secret_id;
        TENCENTCLOUD_SECRET_KEY = config.sops.placeholder.tencentcloud_secret_key;
        TENCENTCLOUD_PROPAGATION_TIMEOUT = "600";
        TENCENTCLOUD_POLLING_INTERVAL = "10";
      }
      + config.sops.placeholder.deploy_env;
  };
}
