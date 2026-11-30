{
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
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsz1MFpoSAuJwToaEzRG32jzTxvt2cFYYsum0oGQi+A feccc"
      ];
      extraGroups = [
        "wheel"
      ];
      hashedPasswordFile = config.sops.secrets.miku_password.path;
      shell = pkgs.zsh;
    };
  };
}
