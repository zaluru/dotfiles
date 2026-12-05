{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
let

  inherit (lib) mkIf types;
  inherit (lib.zaluru) mkOpt;
  inherit (config.mine) user;
  cfg = config.mine.desktop.gtk-theme;

in
{
  options.mine.desktop.gtk-theme = {
    enable = mkOpt types.bool false "Enable gtk theming";
  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      gtk = {
        enable = true;
        colorScheme = "dark";
        iconTheme = {
          package = pkgs.adwaita-icon-theme;
          name = "Adwaita";
        };
        gtk3.theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };

        gtk3.extraConfig = {
          gtk-decoration-layout = "menu:";
        };

        gtk4.extraConfig = {
          gtk-decoration-layout = "menu:";
        };
      };
    };
  };
}
