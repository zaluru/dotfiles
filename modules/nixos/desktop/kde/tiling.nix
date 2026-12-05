{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkIf types mkOption;
  inherit (lib.zaluru) mkOpt;
  inherit (config.mine) user;
  cfg = config.mine.desktop.kde;

in
{
  config = mkIf cfg.enable {
    home-manager.users.${user.name} = {

      programs.plasma = {
        configFile = {
          "kwinrc"."Plugins"."krohnkiteEnabled" = true;
          "kwinrc"."Script-krohnkite"."enableStackedLayout" = true;
          "kwinrc"."Script-krohnkite"."screenDefaultLayout" =
            "DP-1:tilelayout,DP-1:3:stackedlayout,DP-2:tilelayout";
          "kwinrc"."Script-krohnkite"."screenGapBottom" = 10;
          "kwinrc"."Script-krohnkite"."screenGapLeft" = 10;
          "kwinrc"."Script-krohnkite"."screenGapRight" = 10;
          "kwinrc"."Script-krohnkite"."screenGapTop" = 10;
          #"kwinrc"."Script-krohnkite"."tileLayoutGap" = 10;
          "kwinrc"."Script-krohnkite"."screenGapBetween" = 10;
          #"kwinrc"."Script-krohnkite"."maximizeSoleTile" = true;
          "kwinrc"."Script-krohnkite"."soleWindowNoBorders" = true;
          "kwinrc"."Script-krohnkite"."soleWindowNoGaps" = true;
        };
      };

      home.packages = with pkgs; [
        kdePackages.krohnkite
      ];
    };
  };
}
