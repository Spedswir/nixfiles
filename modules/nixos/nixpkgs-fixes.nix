# Temporary fixes for packages that fail to build on the locked nixpkgs.
# Remove each one once nixpkgs fixes it upstream (try building without it after a flake update).
{ ... }:

let
  fixes = final: prev: {
    pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
      (pyFinal: pyPrev: {
        # Needed by solaar (modules/hardware/logitech.nix). Its pyproject.toml asks for
        # flit_core <4, but nixpkgs now ships flit_core 4.x, which still builds it fine.
        hid-parser = pyPrev.hid-parser.overridePythonAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace pyproject.toml --replace-fail "flit_core >=3.2,<4" "flit_core >=3.2"
          '';
        });
      })
    ];

    # The metadata check looks for a Python project named "proton-vpn", which the
    # package doesn't declare, so the build fails after everything is installed.
    proton-vpn = prev.proton-vpn.overridePythonAttrs {
      dontCheckPythonMetadata = true;
    };
    # Same metadata check failure as proton-vpn (desktop, modules/hardware/desktop-hardware.nix).
    streamdeck-ui = prev.streamdeck-ui.overridePythonAttrs {
      dontCheckPythonMetadata = true;
    };
  };
in
{
  nixpkgs.overlays = [ fixes ];
  # Home Manager evaluates its own nixpkgs (useGlobalPkgs is off), so it needs the overlay too.
  home-manager.sharedModules = [ { nixpkgs.overlays = [ fixes ]; } ];
}
