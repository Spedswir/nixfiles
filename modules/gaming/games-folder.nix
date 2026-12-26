{ config, pkgs, lib, ... }:

let
    zeroad = pkgs.callPackage ./zeroad.nix { }; # 0 A.D. (play0ad.com), removed from nixpkgs so packaged from the official AppImage
    swarmada = pkgs.callPackage ./swarmada.nix { }; # Unofficial fan-made Star Wars: Armada (github.com/thetrufflegouda/SWArmada)

    # Launchers placed in ~/Games, as "<file name>" = "<desktop entry in the package>".
    # Desktop entries keep their name and icon in Dolphin and start the game when clicked.
    games = {
        "Beyond All Reason.desktop" = "${pkgs.beyond-all-reason}/share/applications/beyond-all-reason.desktop";
        "0 A.D..desktop" = "${zeroad}/share/applications/${zeroad.desktopId}.desktop";
        "Forge.desktop" = "${pkgs.forge-mtg}/share/applications/forge.desktop";
        "Starsector.desktop" = "${pkgs.starsector}/share/applications/starsector.desktop";
        "Star Wars Armada.desktop" = "${swarmada}/share/applications/swarmada.desktop";
    };
in
{
    # Games linked into ~/Games: Beyond All Reason, 0 A.D., Forge (github.com/Card-Forge/forge),
    # Starsector (unfree; needs a purchased key on first launch) and SWArmada (fan-made Star Wars: Armada).
    home.packages = [
        pkgs.beyond-all-reason
        zeroad
        pkgs.forge-mtg
        pkgs.starsector
        swarmada
    ];

    # KDE only runs .desktop files outside the menu folders if they are executable,
    # and the packages ship theirs read-only, so copy them with the exec bit set.
    home.file = lib.mapAttrs' (name: entry:
        lib.nameValuePair "Games/${name}" {
            source = pkgs.runCommand (lib.replaceStrings [ " " ] [ "-" ] name) { } ''
                install -m555 ${entry} $out
            '';
        }
    ) games;
}
