
{ pkgs, pkgsUnstable, ... }:

let
  # WPS 在 Wayland 下使用 Fcitx5 的 Qt 输入法模块，仅影响 WPS。
  wpsoffice-cn-fcitx = pkgs.symlinkJoin {
    name = "wpsoffice-cn-fcitx";
    paths = [ pkgs.wpsoffice-cn ];
    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      wrapProgram "$out/bin/wps" --set QT_IM_MODULE fcitx

      for program in wpp et wpspdf; do
        if [ -x "$out/bin/$program" ]; then
          wrapProgram "$out/bin/$program" --set QT_IM_MODULE fcitx
        fi
      done
    '';
  };
in
{
  home.packages = [
    # 浏览器
    pkgs.google-chrome

    # 开发工具
    pkgs.vscode
    pkgs.neovim
    pkgs.nodejs_22
    pkgs.corepack_22
    pkgs.codex

    # 办公软件
    wpsoffice-cn-fcitx
    pkgs.obsidian

    # 网络安全工具
    (pkgs.callPackage ../../pkgs/yakit.nix { })

    # 社交通讯
    pkgs.wechat
    pkgsUnstable.qq
  ];
}

