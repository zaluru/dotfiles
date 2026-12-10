{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkIf types;
  inherit (lib.zaluru) mkOpt enabled;
  inherit (config.mine) user;
  cfg = config.mine.trait.desktop.kde;

in
{
  options.mine.trait.desktop.kde = {
    enable = mkOpt types.bool false "Enabled trait - desktop.kde";
  };

  config = mkIf cfg.enable {
    mine = {
      apps = {
        vicinae = enabled;
        euro-office-desktop = enabled;
      };
      desktop = {
        kde = {
          enable = true;
          launcher = "vicinae";
        };
        plasma-login = enabled;
        default-apps = enabled;
        gtk-theme = enabled;
      };
      system = {
        services = {
          keyring-pam-kde = enabled;
          #keyring-oo7 = enabled;
        };
      };
    };
  };
}
