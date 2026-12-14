{
  pkgs,
}:

# 钉在 2.7.1 之后的 main：含 #2854（Magic DNS 转发查询卡死 TUN 数据面的修复）
pkgs.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "easytier";
  version = "2.7.1-fix-20261214";

  src = pkgs.fetchFromGitHub {
    owner = "EasyTier";
    repo = "EasyTier";
    rev = "f16ab65b325728aaa216937b005c1fa520317346";
    hash = "sha256-y/yQ8mL7G4je/g6sVjBebM+y+Uv2kZ8ZIeiXm0Dt3GM=";
  };

  cargoHash = "sha256-Am1SBgTJ3L0OzP7W9+FcQEe854+6iioX+MFWcn1Gb9M=";

  nativeBuildInputs = with pkgs; [
    protobuf
    rustPlatform.bindgenHook
    installShellFiles
    mold
    pkg-config
  ];

  buildInputs = with pkgs; [
    aws-lc
    zstd
    sqlite
  ];

  buildFeatures = [ "system-certificates" ];

  doCheck = false;
})
