{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.recomplauncher;

in
{
  options.mine.apps.recomplauncher = {
    enable = mkEnableOption "Install Recomp Launcher.";
  };
  config = mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.unstable.recomplauncher
    ];
  };
}
