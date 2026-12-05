{
  lib,
  config,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  inherit (config.mine) user;
  cfg = config.mine.home-manager.email;

in
{
  options.mine.home-manager.email = {
    enable = mkEnableOption "Email config";
  };

  config = mkIf cfg.enable {
    home-manager.sharedModules = [ inputs.nix-private-config.homeManagerModules.email ];

    home-manager.users.${user.name} = { lib, ... }: {

      accounts.email.accounts = {
        # Configured in the nix-private-config home manager module
        "main" = {
          enable = true;
          primary = true;
        };
      };
    };
  };
}
