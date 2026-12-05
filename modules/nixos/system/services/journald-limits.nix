{
  pkgs,
  lib,
  config,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf mkForce;
  cfg = config.mine.system.services.journald-limits;

in
{
  options.mine.system.services.journald-limits = {
    enable = mkEnableOption "Enable journald limits.";
  };

  config = mkIf cfg.enable {
    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
      SystemKeepFree = "1G";
      MaxRetentionSec = "1month";
      MaxFileSec = "1week";
    };
  };
}
