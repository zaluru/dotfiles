{
  lib,
  config,
  pkgs,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.cli-tools.git;

in
{
  options.mine.cli-tools.git = {
    enable = mkEnableOption "Git configs";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      git
      gh
    ];
  };
}
