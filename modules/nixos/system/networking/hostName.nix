{
  lib,
  config,
  ...
}:
let
  cfg = config.mine.system.networking;

in
{
  options.mine.system.networking.hostName = lib.mkOption {
    description = "Hostname";
    type = lib.types.str;
    default = "localhost";
  };

  config = {
    networking.hostName = cfg.hostName;
  };
}
