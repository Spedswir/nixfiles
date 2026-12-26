{ config, pkgs, ... }:

{
    # Strudel live-coding music extension for VS Code (https://strudel.cc).
    # Needs programs.vscode enabled, e.g. by importing ./vs-code.nix.
    programs.vscode.profiles.default.extensions = pkgs.vscode-utils.extensionsFromVscodeMarketplace [
        { name = "strudelvs";
            publisher = "cmillsdev";
            version = "2.1.0";
            sha256 = "sha256-wBX3ByaWLoG8prKKZRlOlnlMPQM1ZGyQwMG7fwjzRCM=";
        }
    ];
}
