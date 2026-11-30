{
  config,
  lib,
  ...
}:
{
  options.my_config.ssh.enable = lib.mkEnableOption "my ssh";

  config = lib.mkIf config.my_config.ssh.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "github.com" = {
          HostName = "ssh.github.com";
          User = "git";
          Port = 443;
          IdentityFile = "~/.ssh/id_github";
        };
        "git.feccc.site" = {
          HostName = "git.feccc.site";
          User = "git";
          Port = 222;
          IdentityFile = "~/.ssh/id_git_feccc";
        };
        "*" = {
          ForwardAgent = false;
          AddKeysToAgent = "yes";
          Compression = false;
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          HashKnownHosts = true;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "auto";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
          IdentityFile = "~/.ssh/id_ed25519_default";
        };
      };
    };

    sops.secrets.id_rsa_default_pub = {
      path = "${config.home.homeDirectory}/.ssh/id_rsa_default.pub";
    };
    sops.secrets.id_rsa_default = {
      path = "${config.home.homeDirectory}/.ssh/id_rsa_default";
    };
    sops.secrets.id_ed25519_default_pub = {
      path = "${config.home.homeDirectory}/.ssh/id_ed25519_default.pub";
    };
    sops.secrets.id_ed25519_default = {
      path = "${config.home.homeDirectory}/.ssh/id_ed25519_default";
    };
    sops.secrets.id_github_pub = {
      path = "${config.home.homeDirectory}/.ssh/id_github.pub";
    };
    sops.secrets.id_github = {
      path = "${config.home.homeDirectory}/.ssh/id_github";
    };
    sops.secrets.id_git_feccc_pub = {
      path = "${config.home.homeDirectory}/.ssh/id_git_feccc.pub";
    };
    sops.secrets.id_git_feccc = {
      path = "${config.home.homeDirectory}/.ssh/id_git_feccc";
    };
    sops.secrets.id_hexo_pub = {
      path = "${config.home.homeDirectory}/.ssh/id_hexo.pub";
    };
    sops.secrets.id_hexo = {
      path = "${config.home.homeDirectory}/.ssh/id_hexo";
    };
  };
}
