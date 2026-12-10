{ config, pkgs, flake-inputs, ... }:

{
    imports =
    [
      ./terminal/kitty.nix
      ./productivity/communications.nix
      ./productivity/multimedia.nix
      ./productivity/documents.nix
      ./creative/media-editing.nix
      ./productivity/qbittorrent.nix
    ];

    # Install Chromium and ensure that specific extensions are installed.
    programs.chromium = {
      enable = true;
      package = pkgs.chromium;
      extensions = [
        { id = "ghmbeldphafepmbegfdlkpapadhbakde"; } # Proton Pass
        { id = "jplgfhpmjnbigmhklmmbgecoobifkmpa"; } # Proton VPN
        { id = "lkhiljgmbeecmljiogckofcalncmfnfo"; } # Migaku
        # uBlock Origin Lite (MV3). Classic uBlock Origin is MV2, which current Chromium no longer runs.
        { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # uBlock Origin Lite
      ];
      commandLineArgs = [
        "--disable-features=WebRtcAllowInputVolumeAdjustment"
      ];
    };

    home.packages = with pkgs; [
        proton-vpn
        qdirstat
        nix-search-tv
        librewolf-bin
        gnome-calculator
        pciutils # For diagnostics, includes lspci
        kdePackages.isoimagewriter
        claude-code
    ];

    # Default applications. This makes ~/.config/mimeapps.list read-only, so
    # changing defaults in KDE System Settings won't stick - change them here.
    xdg.mimeApps = let
        defaults = {
            "text/html" = "chromium-browser.desktop";
            "x-scheme-handler/http" = "chromium-browser.desktop";
            "x-scheme-handler/https" = "chromium-browser.desktop";
            "text/csv" = "calc.desktop";
            "application/x-zerosize" = "org.kde.kate.desktop";
            "x-scheme-handler/freetube" = "freetube.desktop";
            "x-scheme-handler/gitkraken" = "gitkraken.desktop";
            "x-scheme-handler/x-github-client" = "github-desktop.desktop";
            "x-scheme-handler/x-github-desktop-dev-auth" = "github-desktop.desktop";
            "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        };
    in {
        enable = true;
        defaultApplications = defaults;
        associations.added = defaults;
    };
    # KDE replaces mimeapps.list with a regular file, so overwrite it on rebuild.
    # Home Manager writes it to both ~/.config and ~/.local/share/applications.
    xdg.configFile."mimeapps.list".force = true;
    xdg.dataFile."applications/mimeapps.list".force = true;
}
