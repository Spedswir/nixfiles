{ appimageTools, fetchurl, lib, ...}:

let
  # 0 A.D. was removed from nixpkgs (it needed an end-of-life SpiderMonkey), so this wraps
  # the official AppImage. Bump this and the hash to update (releases.wildfiregames.com).
  version = "0.28.0";
  pname = "0ad";
  desktopId = "0ad";

  src = fetchurl {
    url = "https://releases.wildfiregames.com/0ad-${version}-x86_64.AppImage";
    hash = "sha256-hp3YWty04Ct9yPdoU6IAA7HFDjKPxDs6EjNvM1cK3Rg=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/${desktopId}.desktop -t $out/share/applications
    install -Dm444 ${appimageContents}/${desktopId}.png -t $out/share/pixmaps
  '';

  # Used by games-folder.nix to find the desktop entry.
  passthru = { inherit desktopId; };

  meta = {
    description = "Free, open source real-time strategy game of ancient warfare";
    homepage = "https://play0ad.com";
    license = with lib.licenses; [ gpl2Plus cc-by-sa-30 ];
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}
