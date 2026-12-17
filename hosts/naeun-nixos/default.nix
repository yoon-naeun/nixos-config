
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix

    ../../modules/nix.nix
    ../../modules/desktop.nix
    ../../modules/network.nix
    ../../modules/packages.nix
    ../../modules/input-method.nix
  ];

  # 主机名称
  networking.hostName = "naeun-nixos";

  # 系统引导
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Btrfs 文件系统压缩
  fileSystems."/".options = [ "compress=zstd" ];
  fileSystems."/home".options = [ "compress=zstd" ];
  fileSystems."/nix".options = [ "compress=zstd" ];

  # Docker 数据使用独立子卷，挂载失败不阻塞系统启动。
  fileSystems."/var/lib/docker" = {
    device = "/dev/disk/by-uuid/303d7497-ccde-4377-9061-e61ccd8754ca";
    fsType = "btrfs";
    options = [ "subvol=@docker" "compress=zstd" "nofail" ];
  };

  # Docker 必须在数据子卷挂载成功后启动。
  virtualisation.docker.enable = true;
  systemd.services.docker.unitConfig.RequiresMountsFor = "/var/lib/docker";

  # 交换空间
  swapDevices = [
    {
      device = "/swap/swapfile";
    }
  ];

  # 系统休眠
  boot.resumeDevice = "/dev/disk/by-uuid/303d7497-ccde-4377-9061-e61ccd8754ca";
  boot.kernelParams = [
    "resume_offset=533760"
  ];

  # 时区与语言
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [ "zh_CN.UTF-8/UTF-8" ];

  # 用户账户
  users.users.naeun = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
    ];
  };

  # 系统状态版本
  system.stateVersion = "26.11";
}

