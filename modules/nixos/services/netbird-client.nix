{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkIf types;
  inherit (lib.zaluru) mkOpt;
  inherit (config.mine) user;
  cfg = config.mine.services.netbird.client.main;

in
{
  options.mine.services.netbird.client.main = {
    enable = mkOpt types.bool false "Netbird client - zero trust network vpn";
  };

  config = mkIf cfg.enable {
    services.netbird.clients = {
      main = {
        port = 51821;
        name = "main";
        login = {
          enable = true;
          setupKeyFile = config.sops.secrets."netbird-main-setup-key".path;
          #systemdDependencies = [ "sops-install-secrets.service" ]; # TODO: this for some reason leads to the service failing to authenticate
        };
        openFirewall = true;
        openInternalFirewall = true;
      };
    };

    # TODO: move this to some generic module, so i can change what is required, for example a diffrent vpn rather than netbird, and be dependent on it, not hardcoded to netbird.
    systemd.services.netbird-main-online = {
      description = "Wait for NetBird interface and dns";
      after = [
        "netbird-main.service"
        "systemd-resolved.service"
      ];
      requires = [
        "netbird-main.service"
        "systemd-resolved.service"
      ];
      partOf = [ "netbird-main.service" ];

      path = with pkgs; [
        iproute2
        gnugrep
        coreutils
        systemd
      ];

      script = ''
        echo "Waiting for NetBird interface..."

        until ip -4 addr show dev nb-main 2>/dev/null \
          | grep -q 'inet '; do
          sleep 1
        done

        echo "Waiting for NetBird DNS registration..."

        until resolvectl dns nb-main 2>/dev/null \
          | grep -Eq ':[[:space:]]+[^[:space:]]'; do
          sleep 1
        done

        echo "Waiting for NetBird DNS resolution..."

        until timeout 5s resolvectl query \
          --interface=nb-main \
          --cache=no \
          --protocol=dns \
          --type=A \
          vpn-test.i.zaluru.com >/dev/null 2>&1; do
          sleep 1
        done

        echo "NetBird network and DNS are ready."

      '';

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        TimeoutStartSec = "120s";
      };
    };

    sops.secrets =
      lib.genAttrs
        [
          "netbird-main-setup-key"
        ]
        (name: {
          owner =
            config.systemd.services.${config.services.netbird.clients.main.service.name}.serviceConfig.User;
          restartUnits = [ "${config.services.netbird.clients.main.service.name}" ];
        });

    systemd.services.${config.services.netbird.clients.main.service.name}.path = [ pkgs.shadow ]; # Required for netbird ssh to work https://github.com/nixos/nixpkgs/issues/505846
  };
}
