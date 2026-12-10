{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.euro-office-desktop;

in
{
  options.mine.apps.euro-office-desktop = {
    enable = mkEnableOption "Install Euro Office Desktop.";

  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      home.packages = [ pkgs.euro-office-desktopeditors ];
    };
  };
}
