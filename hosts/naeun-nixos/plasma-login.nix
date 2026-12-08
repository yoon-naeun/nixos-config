{ config, lib, pkgs, ... }:

let
  sourceConfig = config.home-manager.users.naeun.xdg.configHome;
  greeterConfig = "${config.users.users.plasmalogin.home}/.config";
in
{
  # 开机及 Home Manager 重新应用配置后，同步登录界面的常用 KDE 设置。
  systemd.services.plasma-login-sync = {
    description = "Synchronize KDE settings to Plasma Login Manager";
    wantedBy = [ "multi-user.target" ];
    requires = [ "home-manager-naeun.service" ];
    after = [ "home-manager-naeun.service" "systemd-tmpfiles-setup.service" ];
    before = [ "plasmalogin.service" ];
    partOf = [ "home-manager-naeun.service" ];

    path = [ pkgs.coreutils pkgs.util-linux ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "45s";
    };

    script = ''
      set -o pipefail
      sourceConfig=${lib.escapeShellArg sourceConfig}
      greeterConfig=${lib.escapeShellArg greeterConfig}

      # 以各自账户权限读取和写入，避免以 root 权限访问用户配置。
      asUser() { runuser -u naeun -- "$@"; }
      asGreeter() { runuser -u plasmalogin -- "$@"; }

      # 仅同步官方同步功能所使用的常用配置文件，不复制整个目录。
      for file in kcminputrc kxkbrc plasma-localerc kdeglobals plasmarc kwinoutputconfig.json fontconfig/fonts.conf; do
        src="$sourceConfig/$file"
        dst="$greeterConfig/$file"
        if ! asUser test -f "$src"; then
          continue
        fi

        dir="$(dirname "$dst")"
        asGreeter mkdir -p -- "$dir"
        tmp="$(asGreeter mktemp "$dir/.sync.XXXXXX")"
        if asUser cat -- "$src" | asGreeter tee "$tmp" >/dev/null; then
          asGreeter mv -fT -- "$tmp" "$dst"
        else
          asGreeter rm -f -- "$tmp"
          exit 1
        fi
      done
    '';
  };
}
