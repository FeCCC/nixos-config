{
  lib,
  config,
  pkgs,
  ...
}:
{
  # {
  users.users = {
    miku = {
      isNormalUser = true;
      uid = 1000;

      openssh.authorizedKeys.keys = [
        "cert-authority ${lib.removeSuffix "\n" (builtins.readFile ../../modules/common/ssh/feccc_ca.pub)}"
      ];
      extraGroups = [
        "wheel"
      ];
      hashedPasswordFile = config.sops.secrets.miku_password.path;
      shell = pkgs.zsh;
    };
  };
}
