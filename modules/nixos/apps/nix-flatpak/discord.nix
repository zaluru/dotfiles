{
  lib,
  config,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.apps.nix-flatpak.discord;

in
{
  options.mine.apps.nix-flatpak.discord = {
    enable = mkEnableOption "Enable discord flatpak";

  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {
      services.flatpak.packages = [
        "com.discordapp.Discord"
      ];
    };
  };
}
