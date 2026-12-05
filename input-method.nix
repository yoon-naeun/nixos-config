{ pkgs, ... }:

let
  grammar = pkgs.fetchurl {
    url = "https://github.com/OrdChaos/RIME-LMDG.snapshot/releases/download/20261118220543/wanxiang-lts-zh-hans.gram";
    sha256 = "e9ddd501b7d536bc5ea1346f8f900ae49a719a05be349e0a17cb27e717143ca5";
  };

  rimeDefault = pkgs.writeText "default.custom.yaml" ''
    patch:
      __include: wanxiang_suggested_default:/
  '';

  rimeDir = "%h/.local/share/fcitx5/rime";
in
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      waylandFrontend = true;

      addons = with pkgs; [
        (fcitx5-rime.override {
          rimeDataPkgs = [
            rime-data
            rime-wanxiang
          ];
        })
      ];

      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";

          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "rime";
          };

          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "rime";
        };

        addons.rime.globalSection = {
          SwitchInputMethodBehavior = "Commit raw input";
          PreeditCursorPositionAtBeginning = false;
        };
      };
    };
  };

  systemd.user.tmpfiles.users.naeun.rules = [
    "d ${rimeDir} 0700 - - -"
    "L+ ${rimeDir}/default.custom.yaml - - - - ${rimeDefault}"
    "L+ ${rimeDir}/wanxiang-lts-zh-hans.gram - - - - ${grammar}"
    "L+ ${rimeDir}/custom - - - - ${pkgs.rime-wanxiang.src}/custom"
  ];
}
