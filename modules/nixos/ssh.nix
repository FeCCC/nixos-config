{
  ...
}:
{
  services.openssh.settings = {
    TrustedUserCAKeys = "/etc/ssh/feccc_ca.pub";
    RevokedKeys = "/etc/ssh/revoked_keys";
  };

  environment.etc."ssh/feccc_ca.pub".source = ../common/ssh/feccc_ca.pub;
  environment.etc."ssh/revoked_keys".source = ../common/ssh/revoked_keys;
}
