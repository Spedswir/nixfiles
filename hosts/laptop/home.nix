{ config, pkgs, ... }:

let
  vars = import ../../modules/vars.nix;
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "${vars.username}";
  home.homeDirectory = "/home/${vars.username}";

  # Install unfree packages
  nixpkgs.config.allowUnfree = true;

  imports = [
      ../../modules/default-apps.nix
      ../../aliases/bash-aliases-general.nix
      ../../autostart/autostart-laptop.nix
      ../../modules/languages/japanese.nix
      ../../modules/terminal/cli-tools/media-download.nix
      ../../modules/gaming/game-launchers.nix
      ../../modules/gaming/mod-managers.nix
      ../../modules/gaming/games-folder.nix
      ../../modules/hardware/logitech.nix
      ../../modules/hardware/lock-on-battery.nix
      ../../modules/productivity/cli-gui-tools.nix
      ../../modules/productivity/remmina-westate.nix
      ../../modules/creative/programming/ides/vs-code.nix
      ../../modules/creative/programming/ides/strudel.nix
      ../../modules/fonts.nix
      ../../modules/wallpaper-selector.nix
      ../../modules/online-accounts/protondrive.nix
      ../../modules/online-accounts/mega.nix
  ];

  home.stateVersion = "26.05"; # Please read the comment before changing.

  home.packages = with pkgs; [
    gimp
    krita
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {

  };

  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
