{
  lib,
  config,
  inputs,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.nix-flatpak.grayjay;

in
{
  options.mine.apps.nix-flatpak.grayjay = {
    enable = mkEnableOption "Enable grayjay.";

  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      services.flatpak.packages = [
        "app.grayjay.Grayjay"
      ];
    };
  };
}
