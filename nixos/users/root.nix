{
  lib,
  pkgs,
  ...
}:
{
  users.users.root = {
    openssh.authorizedKeys.keys = [
      "cert-authority ${lib.removeSuffix "\n" (builtins.readFile ../../modules/common/ssh/feccc_ca.pub)}"
    ];
    shell = pkgs.zsh;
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
}
