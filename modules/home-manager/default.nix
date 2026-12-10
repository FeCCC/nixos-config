{ config, lib, ... }:
let
  scanPacks = import ../common/packs.nix;
in
{
  options.my_config.aiTools.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "启用 AI 编码工具";
  };

  imports = [
    ./common.nix
    ./sops.nix
    ./helix.nix
    ./zsh.nix
    ./ssh.nix
    ./neovim
    ./yazi.nix
    ./simple.nix
    ./opencode
    ./omp
    ./nh.nix
  ]
  ++ scanPacks ../packs "home";
}
