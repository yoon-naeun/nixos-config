
{ pkgs, pkgsUnstable, ... }:

{
  home.packages = [
    # 浏览器
    pkgs.google-chrome

    # 开发工具
    pkgs.vscode
    pkgs.neovim

    # 社交通讯
    pkgs.wechat
    pkgsUnstable.qq
  ];
}

