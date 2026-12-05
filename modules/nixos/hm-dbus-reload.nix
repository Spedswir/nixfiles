# After each Home Manager activation, ask the running session bus to rescan its
# service files. Apps whose desktop entry is DBusActivatable (e.g. Telegram)
# otherwise fail to launch from the KDE menu with "name is not activatable"
# until the next login, because the bus only reads services at startup.
{ pkgs, ... }:

{
  home-manager.sharedModules = [
    ({ lib, ... }: {
      home.activation.reloadSessionBus = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        bus="/run/user/$(id -u)/bus"
        # No session bus (not logged in) means nothing to reload.
        if [ -S "$bus" ]; then
          run ${pkgs.systemd}/bin/busctl --address="unix:path=$bus" call \
            org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig \
            || warnEcho "Could not reload the session D-Bus; new apps may need a re-login to launch from the menu."
        fi
      '';
    })
  ];
}
