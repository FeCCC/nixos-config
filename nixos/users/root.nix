{
  config,
  pkgs,
  ...
}:
{
  users.users.root = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsz1MFpoSAuJwToaEzRG32jzTxvt2cFYYsum0oGQi+A feccc"
    ];
    shell = pkgs.zsh;
  };

  sops.secrets.id_ed25519_default_pub = {
    path = "/root/.ssh/id_ed25519_default.pub";
  };
  sops.secrets.id_ed25519_default = {
    path = "/root/.ssh/id_ed25519_default";
  };
  sops.secrets.id_github_pub = {
    path = "/root/.ssh/id_github.pub";
  };
  sops.secrets.id_github = {
    path = "/root/.ssh/id_github";
  };
  sops.secrets.id_git_feccc_pub = {
    path = "/root/.ssh/id_git_feccc.pub";
  };
  sops.secrets.id_git_feccc = {
    path = "/root/.ssh/id_git_feccc";
  };
  sops.secrets.id_hexo_pub = {
    path = "/root/.ssh/id_hexo.pub";
  };
  sops.secrets.id_hexo = {
    path = "/root/.ssh/id_hexo";
  };
}
