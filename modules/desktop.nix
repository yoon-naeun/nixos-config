
{ ... }:

{
  # KDE Plasma 6
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  # 保留现有西文字体，优先使用简体中文地区字形。
  fonts.fontconfig.defaultFonts = {
    sansSerif = [
      "Noto Sans"
      "Noto Sans CJK SC"
    ];

    serif = [
      "Noto Serif"
      "Noto Serif CJK SC"
    ];

    monospace = [
      "Hack"
      "Noto Sans Mono CJK SC"
    ];

    emoji = [
      "Noto Color Emoji"
    ];
  };

  # 音频
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}

