{ config, pkgs, inputs, host, ... }:

let
  vars = import ../../modules/vars.nix;
in
{
  imports = [
    # Include the results of the hardware scan.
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
    ../../modules/nixos/firewall/desktop.nix
    ../../modules/nixos/virt-manager.nix
    ../../modules/nixos/gpu-unlock.nix
  ];

  # Add second driver
  fileSystems."/mnt/second_drive" = {
    device = "/dev/disk/by-uuid/639776cb-783c-4df6-aef8-7f76719380f0";
    fsType = "btrfs";
    options = ["rw"];
  };

  services.hardware.openlinkhub.enable = true;

  # Steam, Faugus, Heroic, Prism, Lichii and their games default to the GoXLR Mini's "Game" channel.
  # (On this GoXLR the Game channel is the Line1 sink; see gaming.audioSink in modules/nixos/gaming.nix.)
  gaming.audioSink = "alsa_output.usb-TC-Helicon_GoXLRMini-00.HiFi__Line1__sink";

  # Work around MediaTek MT7921/MT7922 PCIe power-management issues.
  boot.extraModprobeConfig = ''
    options mt7921e disable_aspm=1
  '';

  # Work around the onboard Intel I225-V (igc) dropping off the bus with
  # "PCIe link lost, device now detached" by keeping PCIe links out of
  # power-saving states.
  boot.kernelParams = [ "pcie_port_pm=off" "pcie_aspm.policy=performance" ];

  nix.settings = {
    max-jobs = 3;
    cores = 14;
    experimental-features = [ "nix-command" "flakes" ];
  };

  # Enable these if nvidia GPU is present
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.modesetting.enable = true;
  hardware.nvidia.open = true;

  # Load the unused AMD iGPU in stage 1. Otherwise it appears ~6s after SDDM's
  # kwin starts, and that GPU hotplug breaks the second monitor's output config
  # on the first login after a cold boot.
  hardware.amdgpu.initrd.enable = true;

  hardware.logitech.wireless.enable = true;

  # QMK keyboard firmware tooling + VIA configurator, with udev rules so
  # flashing and VIA's hidraw access work without root.
  hardware.keyboard.qmk.enable = true;
  services.udev.packages = [ pkgs.via ];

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
    qmk
    via
  ];

  # ===== DON'T CHANGE =====
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion.
  system.stateVersion = "26.05"; # Did you read the comment?
  # ========================

}
