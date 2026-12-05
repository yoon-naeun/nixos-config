
{ pkgs, ... }:

{
  networking.networkmanager.enable = true;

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
}

