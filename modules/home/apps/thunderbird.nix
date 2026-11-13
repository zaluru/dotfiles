{
  lib,
  config,
  pkgs,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf;
  inherit (config.mine) user;
  cfg = config.mine.apps.thunderbird;

in
{
  options.mine.apps.thunderbird = {
    enable = mkEnableOption "Install Thunderbird";
  };

  config = mkIf cfg.enable {
    home-manager.users.${user.name} = { lib, ... }: {

      programs.thunderbird = {
        enable = true;

        profiles."default" = {
          isDefault = true;

          settings = {
            "mail.spam.manualMark" = true;
          };
        };
      };
      accounts.email.accounts."main".thunderbird = {
        enable = true;
        profiles = [ "default" ];
      };
    };
  };
}
