# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    outputs.nixosModules

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd
    ./sops.nix

    # You can also split up your configuration and import pieces of it here:
    ./users

    ./home-manager.nix

    # Import default hardware configuration
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  my_config.install.enable = false;

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      outputs.overlays.additions
      outputs.overlays.modifications
      outputs.overlays.unstable-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
  };

  nix =
    let
      flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
    in
    {
      settings = {
        # Enable flakes and new 'nix' command
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        # Opinionated: disable global registry
        flake-registry = "";
        # Workaround for https://github.com/NixOS/nix/issues/9574
        nix-path = config.nix.nixPath;

        substituters = [
          "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
        ];

        trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];

        trusted-users = [
          "root"
          "miku"
        ];

        # Optimise storage
        # you can also optimise the store manually via:
        #    nix-store --optimise
        # https://nixos.org/manual/nix/stable/command-ref/conf-file.html#conf-auto-optimise-store
        auto-optimise-store = true;
      };
      # Opinionated: disable channels
      channel.enable = false;

      # Opinionated: make flake registry and nix path match flake inputs
      registry = lib.mapAttrs (_: flake: { inherit flake; }) {
        inherit (flakeInputs) nixpkgs nixpkgs-unstable home-manager;
      };
      nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;

      # do garbage collection weekly to keep disk usage low
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };
    };

  security.sudo.wheelNeedsPassword = false;

  programs.zsh.enable = true;
  programs.gnupg.agent = {
    enable = true;
  };

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";
  # This setups a SSH server. Very important if you're setting up a headless system.
  # Feel free to remove if you don't need it.
  services.openssh = {
    enable = true;
    settings = {
      # Opinionated: forbid root login through SSH.
      PermitRootLogin = "prohibit-password";
      # Opinionated: use keys only.
      # Remove if you want to SSH using passwords
      PasswordAuthentication = true;
    };
  };

  services.chrony = {
    enable = true;
    servers = [
      "ntp.aliyun.com"
      "ntp.tencent.com"
      "ntp.tuna.tsinghua.edu.cn"
      "cn.ntp.org.cn"
    ];
    extraConfig = ''
      initstepslew 0.5 ntp.aliyun.com ntp.tencent.com
      cmdallow 127.0.0.1
      cmdallow ::1
    '';
  };

  boot.kernel.sysctl = {
    # 开启 BBR 拥塞控制算法
    "net.ipv4.tcp_congestion_control" = "bbr";
    # 配合 BBR 一起使用的队列规则 (Fair Queueing)
    "net.core.default_qdisc" = "fq";
  };

  networking.networkmanager.enable = true;
  networking.nftables.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
