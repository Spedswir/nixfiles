{ config, lib, pkgs, ... }:

{
    programs.btop = {
        enable = true;
        settings = {
            color_theme = "tokyo-storm";
            theme_background = true;
            truecolor = true;
            force_tty = false;
            rounded_corners = true;
        };
    };

    # Replaces btop's own launcher (same btop.desktop name), so the app menu entry and the
    # Ctrl+Shift+Esc shortcut open btop in a kitty window of a fixed size.
    # Size is in columns (c) and lines. remember_window_size=no is needed or kitty ignores it.
    xdg.desktopEntries.btop = {
        name = "btop++";
        genericName = "System Monitor";
        icon = "btop";
        exec = "${config.programs.kitty.package}/bin/kitty --class btop -o remember_window_size=no -o initial_window_width=101c -o initial_window_height=29c ${config.programs.btop.package}/bin/btop";
        terminal = false;
        categories = [ "System" "Monitor" ];
        # Plasma's default global shortcut for this launcher.
        settings.X-KDE-Shortcuts = "Ctrl+Shift+Esc";
    };

    # Also set it as the user's shortcut, which Plasma checks before the launcher's default,
    # so it's bound even if it was changed or cleared in System Settings > Shortcuts.
    # Takes effect after logging out and back in.
    home.activation.btopShortcut = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kglobalshortcutsrc \
            --group services --group btop.desktop --key _launch "Ctrl+Shift+Esc"
    '';
}
