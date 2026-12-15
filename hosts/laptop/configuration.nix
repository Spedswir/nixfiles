{ config, pkgs, inputs, host, ... }:

let
  vars = import ../../modules/vars.nix;
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ../../modules/nixos/network-drives.nix
      ../../modules/nixos/users.nix
      ../../modules/nixos/hm-failure-notify.nix
      ../../modules/nixos/gaming.nix
      ../../modules/nixos/bluetooth.nix
      ../../modules/nixos/de/kde.nix
      ../../modules/nixos/aus-locale.nix
      ../../modules/nixos/grub.nix
      ../../modules/nixos/git-update-timers.nix
      ../../modules/nixos/printers-scanners.nix
      ../../modules/nixos/wallpapers-sync.nix
      ../../modules/nixos/freetube-sync.nix
      ../../modules/nixos/firewall/torrent.nix
      ../../modules/nixos/firewall/novpn.nix
      ../../modules/nixos/disk-tools.nix
      ../../modules/nixos/l2tp-vpn.nix
      ../../modules/nixos/westate-vpn.nix
    ];

  nix.settings = {
    max-jobs = 2;
    cores = 8;
    experimental-features = [ "nix-command" "flakes" ];
  };

  # Enable these if nvidia GPU is present
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.modesetting.enable = true;
  # RTX 50-series (Blackwell) GPUs only work with NVIDIA's open kernel modules;
  # the proprietary module refuses to drive them, which kills the HDMI port
  # (it is wired to the NVIDIA GPU on this laptop).
  hardware.nvidia.open = true;

  # Configuring PRIME - https://wiki.nixos.org/wiki/NVIDIA#Hybrid_graphics_with_PRIME
  hardware.nvidia.prime = {
    offload.enable = true;
    offload.enableOffloadCmd = true; # provides `nvidia-offload <app>`
    intelBusId = "PCI:0:2:0";  # lspci 00:02.0
    nvidiaBusId = "PCI:1:0:0"; # lspci 01:00.0
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  services.displayManager = {
    autoLogin.enable = false;
    autoLogin.user = "${vars.username}";
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs host; };
    users = {
      "${vars.username}" = import ./home.nix;
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [

  ];

  # ===== DON'T CHANGE =====
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion.
  system.stateVersion = "26.05"; # Did you read the comment?
  # ========================

}
