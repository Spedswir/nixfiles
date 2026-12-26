{ stdenvNoCC, buildFHSEnv, fetchurl, makeDesktopItem, lib, ...}:

let
  # Unofficial fan-made Star Wars: Armada (github.com/thetrufflegouda/SWArmada).
  # Prebuilt Unity release; bump this and the hash to update.
  version = "0.2.7";
  pname = "swarmada";

  game = stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://github.com/thetrufflegouda/SWArmada/releases/download/v${version}/SWArmada-${version}-Linux-x86_64.tar.gz";
      hash = "sha256-rm7ey31dByI6Oc8kEtjJE/2hdZJggyJnwZjH/OW1FnM=";
    };

    # The tarball has no top-level folder.
    sourceRoot = ".";
    dontBuild = true;
    dontPatchELF = true;
    dontStrip = true;

    installPhase = ''
      mkdir -p $out/share/${pname}
      cp -r . $out/share/${pname}
      chmod +x $out/share/${pname}/SWArmada.x86_64
    '';
  };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Star Wars: Armada";
    comment = "Unofficial fan-made digital adaptation of Star Wars: Armada";
    exec = pname;
    icon = "${game}/share/${pname}/SWArmada_Data/Resources/UnityPlayer.png";
    categories = [ "Game" "StrategyGame" ];
  };
in
# Unity binaries expect a normal Linux filesystem, so run it in an FHS environment.
buildFHSEnv {
  inherit pname version;
  runScript = "${game}/share/${pname}/SWArmada.x86_64";

  targetPkgs = pkgs: with pkgs; [
    stdenv.cc.cc.lib
    zlib
    udev
    libGL
    vulkan-loader
    alsa-lib
    libpulseaudio
    pipewire
    wayland
    libxkbcommon
    cairo # for the bundled libdecor
    libx11
    libxcursor
    libxrandr
    libxi
    libxext
    libxinerama
    libxscrnsaver
  ];

  extraInstallCommands = ''
    install -Dm444 ${desktopItem}/share/applications/${pname}.desktop -t $out/share/applications
  '';

  meta = {
    description = "Unofficial fan-made digital adaptation of Star Wars: Armada";
    homepage = "https://github.com/thetrufflegouda/SWArmada";
    license = lib.licenses.unfree; # no license published
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}
