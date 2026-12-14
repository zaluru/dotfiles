{ lib, config, ... }:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.system.networking.networkd;

in
{
  options.mine.system.networking.networkd = {
    enable = mkEnableOption "Enable Systemd-Networkd";
  };

  config = mkIf cfg.enable {
    systemd.network.enable = true;

    networking = {
      useDHCP = true;
      useNetworkd = true;
    };
  };
}
