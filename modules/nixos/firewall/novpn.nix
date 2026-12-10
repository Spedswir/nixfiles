# Split tunnel: anything run with the "novpn" group bypasses Proton VPN.
# This uses NixOS module syntax, not Home Manager module syntax.
# Imported by the desktop and laptop configuration.nix.
#
# How it works: Proton's WireGuard connection sends everything without its own fwmark through
# its tunnel table. Proton picks that rule's priority itself and it moves around (seen at ~31465
# and 30989), so ours uses a fixed, much earlier priority. Packets owned by group "novpn" get a
# different mark here, and that earlier ip rule sends the mark to the normal "main" table, so they
# go straight out eno1/wifi. They are masqueraded because the app picked the VPN's address as its
# source before the mark rerouted them. IPv4 only; IPv6 stays as Proton leaves it.
#
# Use: `sg novpn -c '<command>'` (Element is wrapped this way in modules/productivity/communications.nix).
# DNS lookups still go through the VPN's resolver; only the app's own connections bypass it.
# With Proton's kill switch on, its blocking route in "main" will block these apps too.
{ config, lib, pkgs, ... }:

let
  vars = import ../../vars.nix;
  mark = "0x6e7670"; # "nvp"
  # Must be lower (earlier) than Proton's tunnel rule, but above 0 ("lookup local").
  prio = "100";
in
{
  users.groups.novpn = { };
  users.users.${vars.username}.extraGroups = [ "novpn" ];

  networking.firewall = {
    extraPackages = [ pkgs.iproute2 ];

    # Delete first so a firewall reload doesn't add duplicates.
    extraCommands = ''
      iptables -t mangle -D OUTPUT -m owner --gid-owner novpn -j MARK --set-mark ${mark} 2>/dev/null || true
      iptables -t nat -D POSTROUTING -m mark --mark ${mark} ! -o lo -j MASQUERADE 2>/dev/null || true
      iptables -t mangle -A OUTPUT -m owner --gid-owner novpn -j MARK --set-mark ${mark}
      iptables -t nat -A POSTROUTING -m mark --mark ${mark} ! -o lo -j MASQUERADE
      while ip rule del fwmark ${mark} lookup main 2>/dev/null; do :; done
      ip rule add fwmark ${mark} lookup main priority ${prio}
    '';

    extraStopCommands = ''
      iptables -t mangle -D OUTPUT -m owner --gid-owner novpn -j MARK --set-mark ${mark} 2>/dev/null || true
      iptables -t nat -D POSTROUTING -m mark --mark ${mark} ! -o lo -j MASQUERADE 2>/dev/null || true
      while ip rule del fwmark ${mark} lookup main 2>/dev/null; do :; done
    '';
  };
}
