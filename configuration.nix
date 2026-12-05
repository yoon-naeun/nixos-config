
{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./input-method.nix
  ];

  # Nix 实验特性
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Btrfs 文件系统压缩
  fileSystems."/".options = [ "compress=zstd" ];
  fileSystems."/home".options = [ "compress=zstd" ];
  fileSystems."/nix".options = [ "compress=zstd" ];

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

  # 系统引导
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # 网络
  networking.hostName = "naeun-nixos";
  networking.networkmanager.enable = true;

  # 时区与语言
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";

  # 音频
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # 用户账户
  users.users.naeun = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  # Firefox
  programs.firefox.enable = true;

  # Clash Verge
  programs.clash-verge = {
    enable = true;
    serviceMode = true;

    package = pkgs.clash-verge-rev.override {
      v2ray-domain-list-community =
        pkgs.runCommand "loyalsoldier-geosite" {} ''
          install -Dm644 ${pkgs.fetchurl {
            url = "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/download/202611222203/geosite.dat";
            sha256 = "94e6f902cfa9d4d70ebf3c0138d9cc24175b51885c490cb673ee54f5e1b6ce6f";
          }} $out/share/v2ray/geosite.dat
        '';
    };
  };

  # 系统软件包
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    gh
    curl
  ];

  # KDE Plasma 6 桌面环境
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  # 系统状态版本
  system.stateVersion = "26.11";
}

