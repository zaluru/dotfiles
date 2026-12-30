{
  lib,
  config,
  ...
}:
let

  inherit (lib) mkIf types;
  inherit (lib.zaluru) mkOpt enabled;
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
        theme.qt.color-scheme.breez-dark-oxocarbon = enabled;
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
