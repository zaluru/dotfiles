{ lib, config, ... }:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.system.boot.limine;

in
{
  options.mine.system.boot.limine = {
    enable = mkEnableOption "Enable Limine Bootloader";
  };

  config = mkIf cfg.enable {
    boot.loader.limine = {
      enable = true;
    };
  };
}
