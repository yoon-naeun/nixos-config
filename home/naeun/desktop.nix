{ config, lib, pkgs, ... }:

{
  # KDE 配置必须保持可写，仅更新本模块负责的配置项。
  home.activation.configureDesktop = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    (
      configDir=${lib.escapeShellArg config.xdg.configHome}
      readConfig=${pkgs.kdePackages.kconfig}/bin/kreadconfig6
      writeConfig=${pkgs.kdePackages.kconfig}/bin/kwriteconfig6

      setConfig() {
        local file="$1"
        shift
        run "$writeConfig" --file "$configDir/$file" "$@"
      }

      run ${pkgs.coreutils}/bin/mkdir -p "$configDir"

      # 登录时使用空会话，不恢复上次退出时打开的应用。
      setConfig ksmserverrc --group General --key loginMode emptySession

      # 键盘：登录 Plasma 时开启 NumLock；保留无关的 XKB 选项。
      setConfig kcminputrc --group Keyboard --key NumLock 0
      currentOptions=$("$readConfig" --file "$configDir/kxkbrc" --group Layout --key Options --default "")
      IFS=, read -r -a xkbOptions <<< "$currentOptions"
      options="caps:escape_shifted_capslock"
      for option in "''${xkbOptions[@]}"; do
        case "$option" in
          caps:*|"") ;;
          *) options="$options,$option" ;;
        esac
      done
      setConfig kxkbrc --group Layout --key Options "$options"
      setConfig kxkbrc --group Layout --key ResetOldOptions true

      # Wayland 输入法由 KWin 启动，使用系统已安装且带插件的 Fcitx5。
      setConfig kwinrc --group Wayland --key InputMethod /run/current-system/sw/share/applications/org.fcitx.Fcitx5.desktop
      setConfig kwinrc --group Wayland --key VirtualKeyboardEnabled true

      # 仅触控板使用自然滚动，鼠标保持传统滚动方向。
      setConfig kcminputrc --group Libinput --group Defaults --group Pointer --key NaturalScroll false
      setConfig kcminputrc --group Libinput --group Defaults --group Touchpad --key NaturalScroll true

      # 清除已有设备的滚动方向覆盖，让 KWin 按设备类型使用上述默认值。
      deviceGroup='^\[Libinput\]\[([0-9]+)\]\[([0-9]+)\]\[(.*)\]$'
      vendor=
      if [ -f "$configDir/kcminputrc" ]; then
        while IFS= read -r line; do
          if [[ "$line" =~ $deviceGroup ]]; then
            vendor="''${BASH_REMATCH[1]}"
            product="''${BASH_REMATCH[2]}"
            device="''${BASH_REMATCH[3]}"
          elif [[ "$line" == \[* ]]; then
            vendor=
          elif [[ -n "$vendor" && "$line" == NaturalScroll=* ]]; then
            setConfig kcminputrc --group Libinput --group "$vendor" --group "$product" --group "$device" --key NaturalScroll --delete
          fi
        done < "$configDir/kcminputrc"
      fi

      # 界面使用英文，其他区域格式使用中国大陆。
      setConfig plasma-localerc --group Translations --key LANGUAGE en_US
      setConfig plasma-localerc --group Formats --key LANG en_US.UTF-8
      setConfig plasma-localerc --group Formats --key LC_MESSAGES en_US.UTF-8
      setConfig plasma-localerc --group Formats --key LC_ALL --delete
      for category in ADDRESS COLLATE CTYPE IDENTIFICATION MEASUREMENT MONETARY NAME NUMERIC PAPER TELEPHONE TIME; do
        setConfig plasma-localerc --group Formats --key "LC_$category" zh_CN.UTF-8
      done

      # 新建时钟默认使用区域时间格式；现有数字时钟明确设置为 24 小时制。
      clockGroup='^\[Containments\]\[([0-9]+)\]\[Applets\]\[([0-9]+)\]$'
      containment=
      appletsConfig=plasma-org.kde.plasma.desktop-appletsrc
      if [ -f "$configDir/$appletsConfig" ]; then
        while IFS= read -r line; do
          if [[ "$line" =~ $clockGroup ]]; then
            containment="''${BASH_REMATCH[1]}"
            applet="''${BASH_REMATCH[2]}"
          elif [[ "$line" == \[* ]]; then
            containment=
          elif [[ -n "$containment" && "$line" == plugin=org.kde.plasma.digitalclock ]]; then
            setConfig "$appletsConfig" --group Containments --group "$containment" --group Applets --group "$applet" --group Configuration --group Appearance --key use24hFormat 2
          fi
        done < "$configDir/$appletsConfig"
      fi
    )
  '';
}
