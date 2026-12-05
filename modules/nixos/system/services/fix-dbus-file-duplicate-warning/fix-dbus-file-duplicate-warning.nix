{
  pkgs,
  lib,
  config,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf mkForce;
  cfg = config.mine.system.services.fix-dbus-file-duplicate-warning;

  myOverlay = final: prev: {
    # Remove when those issues are resolved
    # https://github.com/NixOS/nixpkgs/issues/303078
    # https://github.com/bus1/dbus-broker/issues/474
    # 
    # Duplicate D-Bus service files symlinks cause a log entry at error level, even if the paths resolve to the same file.
    dbus-broker = prev.dbus-broker.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        ./dbus-broker-logging.patch
      ];
    });
  };

in
{
  options.mine.system.services.fix-dbus-file-duplicate-warning = {
    enable = mkEnableOption "Fix dbus file duplicate warning";
  };

  config = mkIf cfg.enable {
    nixpkgs.overlays = [ myOverlay ];
  };
}