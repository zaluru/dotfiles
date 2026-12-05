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
  cfg = config.mine.desktop.plasma-login;

in
{
  options.mine.desktop.plasma-login = {
    enable = mkOpt types.bool false "Enable plasma login display manager";
  };

  config = mkIf cfg.enable {
    services.displayManager.plasma-login-manager = {
      enable = true;
    };

    # Makes the plasma login UI use BreezeDark
    systemd.tmpfiles.rules = [
      "L+ /var/lib/plasmalogin/.config/kdeglobals - - - - ${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors"
    ];

    # For some reason this does not work when set in plasmalogin.conf.d
    environment.etc."plasmalogin.conf".source = pkgs.writeText "plasmalogin.conf" ''
      [Greeter][Wallpaper][org.kde.image][General]
      Image=file://${
        builtins.toString (
          inputs.nix-private-config
          + /media/wallpapers/nanomortis/Live_and_Let_Die_upscayl_4x_realesr-animevideov3-x4.png
        )
      }
    '';
  };
}
