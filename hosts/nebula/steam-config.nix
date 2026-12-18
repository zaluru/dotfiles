{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  inherit (config.mine) user;

  # Paste steam game store url to generate steam config
  steam-app-cfg = pkgs.writeShellScriptBin "steam-app-cfg" ''
    for url in "$@"; do
      if [[ "$url" =~ /app/([0-9]+)/([^/?#]+) ]]; then
        app_id="''${BASH_REMATCH[1]}"
        game_name="''${BASH_REMATCH[2]}"

        printf '"%s".name = "%s";\n' "$app_id" "$game_name"
      else
        echo "Invalid Steam URL: $url" >&2
      fi
    done
  '';

  mangohud = lib.getExe' pkgs.mangohud "mangohud";
  gamemoderun = lib.getExe' pkgs.gamemode "gamemoderun";

  defaults = {
    compatTool = "GE-Proton11-12-x86_64";
    env = {
      LD_PRELOAD = "";
      PROTON_ENABLE_WAYLAND = 1;
      WAYLANDDRV_PRIMARY_MONITOR = "DP-1"; # Fixes issue where some games spawn their window on multiple monitors rather than the main one
    };
    wrappers = [
      mangohud
      gamemoderun
    ];
  };

  games = {
    "1086940" = {
      name = "Baldurs Gate 3";
      compatTool = "GE-Proton11-3";
      args = [
        "--skip-launcher"
        "--vulkan"
      ];
      env = {
        SteamDeck = 0;
        PULSE_LATENCY_MSEC = 60;
      };
    };

    "1799840" = {
      name = "Queens_Domain";
      compatTool = "proton-cachyos-11.0-20261015-slr-x86_64";
    };

    "2694490" = {
      name = "Path_of_Exile_2";
      compatTool = "GE-Proton11-17-x86_64";
    };

    "1874880".name = "Arma Reforger";
    "1062090".name = "Timberborn";
    "892970".name = "Valheim";
    "3393110".name = "AION 2";
    "4436200".name = "FluxWerks";
    "1594320".name = "Captain_of_Industry";
    "463530".name = "Empires_of_the_Undergrowth";
    "1817800".name = "Oddsparks_An_Automation_Adventure";
    "1894430".name = "Plan_B_Terraform";
    "1270580".name = "Mind_Over_Magic";
    "2719750".name = "Star_Birds";
    "1437760".name = "Peripeteia";
  };
in
{
  config = {
    home-manager.users.${user.name} = {
      imports = [ inputs.steam-config-nix.homeModules.default ];

      programs.steam.config = {
        enable = true;
        onSteamRunning = "wait";
        notifications = true;

        apps = lib.mapAttrs (_: lib.recursiveUpdate defaults) games;
      };
    };
    environment.systemPackages = [ steam-app-cfg ];
  };
}
