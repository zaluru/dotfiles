{
  pkgs,
  lib,
  config,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf mkForce;
  cfg = config.mine.system.services.keyring-oo7;

in
{
  # TODO: WIP
  options.mine.system.services.keyring-oo7 = {
    enable = mkEnableOption "Enable oo7, secret service d-bus provider";
  };

  config = mkIf cfg.enable {

    services.oo7.enable = true;

    security.pam.services = {
      login = {
        oo7.enable = true;
      };
    };

  };
}
