{ config, pkgs, ... }:

let
    # Turns KDE's automatic screen lock off while on mains power and back on
    # when running on battery. KDE has one lock timer for both, so this flips
    # the Autolock setting in kscreenlockerrc whenever UPower reports a change.
    # The lock delay itself still comes from System Settings -> Screen Locking.
    lockOnBattery = pkgs.writeShellApplication {
        name = "lock-on-battery";
        runtimeInputs = [
            pkgs.systemd            # busctl
            pkgs.glib               # gdbus
            pkgs.kdePackages.kconfig  # kwriteconfig6
            pkgs.kdePackages.qttools  # qdbus
        ];
        text = ''
            last=""

            apply() {
                local onBattery
                onBattery=$(busctl get-property org.freedesktop.UPower /org/freedesktop/UPower \
                    org.freedesktop.UPower OnBattery)
                local want=false
                [ "$onBattery" = "b true" ] && want=true
                [ "$want" = "$last" ] && return 0
                last=$want

                kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock "$want"
                # Make the running screen locker reload its settings
                qdbus org.freedesktop.ScreenSaver /ScreenSaver org.kde.screensaver.configure >/dev/null || true
                echo "On battery: $want, automatic screen lock: $want"
            }

            apply
            # Every UPower property change (cable plugged or unplugged) prints a line here
            gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower |
                while read -r _; do apply; done
        '';
    };
in
{
    systemd.user.services.lock-on-battery = {
        Unit = {
            Description = "Only lock the screen automatically when on battery";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
        };
        Service = {
            ExecStart = "${lockOnBattery}/bin/lock-on-battery";
            Restart = "always";
            RestartSec = 5;
        };
        Install.WantedBy = [ "graphical-session.target" ];
    };
}
