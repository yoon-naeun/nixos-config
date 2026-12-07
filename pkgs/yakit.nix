{ appimageTools, fetchurl, makeDesktopItem }:

let
  pname = "yakit";
  version = "1.4.9-1204";

  src = fetchurl {
    url = "https://github.com/yaklang/yakit/releases/download/v${version}/Yakit-${version}-linux-amd64.AppImage";
    sha256 = "2a5ae4a284fdd37ccbad0d8de02d2a74024935925bbeb463350415a1857b83d8";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Yakit";
    exec = "yakit";
    icon = pname;
    categories = [ "Development" "Network" ];
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # 原工作目录在 FHS 环境中不可用时，允许 Bubblewrap 回退。
  chdirToPwd = false;

  extraInstallCommands = ''
    install -Dm644 ${desktopItem}/share/applications/yakit.desktop \
      "$out/share/applications/yakit.desktop"

    # 优先复用官方 AppImage 内的图标。
    if [ -d ${appimageContents}/usr/share/icons ]; then
      mkdir -p "$out/share/icons"
      cp -r ${appimageContents}/usr/share/icons/. "$out/share/icons/"
    fi

    if [ -f ${appimageContents}/yakit.png ]; then
      install -Dm644 ${appimageContents}/yakit.png "$out/share/pixmaps/yakit.png"
    fi
  '';

  meta = {
    description = "Graphical interface for the Yak security toolkit";
    homepage = "https://github.com/yaklang/yakit";
    platforms = [ "x86_64-linux" ];
    mainProgram = "yakit";
  };
}
