{
  pkgs,
  config,
  ...
}:
{
  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs.forceImportRoot = true;

  fileSystems."/" = {
    device = "rpool/local/root";
    fsType = "zfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/BOOT";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
      "nofail"
    ];
  };

  fileSystems."/data/appdata" = {
    device = "rpool/appdata";
    fsType = "zfs";
  };

  fileSystems."/tmp" = {
    device = "rpool/local/scratch/tmp";
    fsType = "zfs";
  };
  fileSystems."/var/tmp" = {
    device = "rpool/local/scratch/vartmp";
    fsType = "zfs";
  };
  environment.systemPackages = [ pkgs.efibootmgr ];

  boot.loader.systemd-boot.extraInstallCommands = ''
    export PATH=${
      pkgs.lib.makeBinPath (
        with pkgs;
        [
          coreutils
          util-linux
          gnugrep
          rsync
          efibootmgr
          systemd
        ]
      )
    }:$PATH

    BOOT_DEV=$(findmnt -n -o SOURCE /boot)
    if echo "$BOOT_DEV" | grep -q sda1; then
      TARGET=/dev/sdb1
      TARGET_DISK=/dev/sdb
      TARGET_PART=1
    elif echo "$BOOT_DEV" | grep -q sdb1; then
      TARGET=/dev/sda1
      TARGET_DISK=/dev/sda
      TARGET_PART=1
    else
      echo "Unknown boot device: $BOOT_DEV" >&2
      exit 0
    fi
    if [ -b "$TARGET" ]; then
      mount "$TARGET" /mnt
      rsync -a --delete /boot/ /mnt/
      bootctl install --esp-path=/mnt
      efibootmgr -c -d "$TARGET_DISK" -p "$TARGET_PART" -L "NixOS (fallback)" || true
      umount /mnt
    fi
  '';

  # 快照管理
  services.sanoid = {
    enable = true;
    interval = "*:0/10"; # 每 10 分钟触发
    templates."default" = {
      frequent_period = 10; # 每10分钟
      frequently = 6; # 保留6个 = 1小时
      hourly = 24; # 保留24个 = 1天
      daily = 14; # 保留14个 = 2周
      weekly = 6; # 保留6个，1个半月
      monthly = 0;
      autoprune = true;
    };
    # 白名单式：只快照列出的数据集，未列出的不拍
    datasets."rpool/local/root" = {
      useTemplate = [ "default" ];
      recursive = true;
    };
    datasets."rpool/appdata" = {
      useTemplate = [ "default" ];
      recursive = true;
    };
  };

  sops.secrets.id_syncoid = { };
  sops.templates."syncoid-ssh-key" = {
    content = config.sops.placeholder.id_syncoid;
    owner = "syncoid";
    mode = "0600";
  };

  # 发送到 TrueNAS
  services.syncoid = {
    enable = true;
    interval = "*-*-* *:2/10"; # 每10分钟的快照拍完后2分钟发送（02,12,22...）
    sshKey = config.sops.templates.syncoid-ssh-key.path;
    commonArgs = [
      "--sshoption=StrictHostKeyChecking=accept-new"
    ];
    commands."appdata-to-truenas" = {
      source = "rpool/appdata";
      target = "miku@truenas.local:NAS/appdata/mikoto";
      extraArgs = [
        "--no-sync-snap" # 不额外创建同步快照，用 sanoid 已有的
        "--delete-target-snapshots" # 清理远端过期快照
      ];
    };
  };
}
