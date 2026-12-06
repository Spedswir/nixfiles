{ config, pkgs, ... }:

let
  # Element runs with the "novpn" group so it bypasses Proton VPN (see modules/nixos/firewall/novpn.nix).
  # Its .desktop file runs plain `element-desktop`, so replacing the binary covers the menu and autostart.
  # Falls back to a normal launch if the group doesn't exist (e.g. a host without novpn.nix).
  element = pkgs.element-desktop;
  elementNoVpn = pkgs.symlinkJoin {
    name = "element-desktop-novpn";
    paths = [ element ];
    postBuild = ''
      rm $out/bin/element-desktop
      cat > $out/bin/element-desktop <<'EOF'
      #!${pkgs.runtimeShell}
      bin=${element}/bin/element-desktop
      if [ "$(id -gn)" != novpn ] && getent group novpn | grep -qw "$(id -un)"; then
        exec /run/wrappers/bin/sg novpn -c "exec $bin $(printf '%q ' "$@")"
      fi
      exec "$bin" "$@"
      EOF
      chmod +x $out/bin/element-desktop
    '';
  };
in
{
    programs.element-desktop.enable = true;
    programs.element-desktop.package = elementNoVpn;
    programs.discord.enable = true;

    home.packages = with pkgs; [
        signal-desktop
        telegram-desktop
    ];
}
