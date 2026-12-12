{
  config,
  lib,
  pkgs,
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
          IdentityFile = "~/.ssh/id_ssh_default";
        };
      };
    };

    # 不存在默认ssh key时自动生成
    home.activation.sshDefaultKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      key="$HOME/.ssh/id_ssh_default"
      if [ ! -s "$key" ]; then
        mkdir -p "$HOME/.ssh"
        chmod 700 "$HOME/.ssh"
        rm -f "$key" "$key.pub"
        ${pkgs.openssh}/bin/ssh-keygen \
          -t mldsa44-ed25519 \
          -C "${config.home.username}@$(${pkgs.coreutils}/bin/uname -n)" \
          -N "" \
          -f "$key"
        chmod 600 "$key"
      fi
    '';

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
  };
}
