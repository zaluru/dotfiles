{
  lib,
  config,
  inputs,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.nix-flatpak.super-productivity;

in
{
  options.mine.apps.nix-flatpak.super-productivity = {
    enable = mkEnableOption "Enable Super Productivity app";

  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      services.flatpak.packages = [
        "com.super_productivity.SuperProductivity"
      ];
    };
  };
}
