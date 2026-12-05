
{ config, lib, pkgs, ... }:

let
  grammar = pkgs.fetchurl {
    url = "https://github.com/OrdChaos/RIME-LMDG.snapshot/releases/download/20261118220543/wanxiang-lts-zh-hans.gram";
    sha256 = "e9ddd501b7d536bc5ea1346f8f900ae49a719a05be349e0a17cb27e717143ca5";
  };
in
{
  xdg.enable = true;

  # Rime 输入方案配置
  xdg.dataFile = {
    "fcitx5/rime/default.custom.yaml".source =
      ./rime/default.custom.yaml;

    "fcitx5/rime/wanxiang.custom.yaml".source =
      ./rime/wanxiang.custom.yaml;

    "fcitx5/rime/wanxiang-lts-zh-hans.gram".source =
      grammar;
  };

  # Fcitx5 可写配置文件
  home.activation.configureInputMethod =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.coreutils}/bin/install -D -m 600 -T \
        ${./fcitx5/profile} \
        "${config.xdg.configHome}/fcitx5/profile"

      run ${pkgs.coreutils}/bin/install -D -m 600 -T \
        ${./fcitx5/rime.conf} \
        "${config.xdg.configHome}/fcitx5/conf/rime.conf"
    '';
}

