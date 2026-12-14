{
  lib,
  config,
  inputs,
  ...
}:
let

  inherit (lib) types;
  inherit (lib.zaluru) mkOpt;
  cfg = config.mine.services.proxmox-nixos;

in
{
  options.mine.services.proxmox-nixos = {
    enable = mkOpt types.bool false "Proxmox hypervisor on NixOS";
    substituters.enable = mkOpt types.bool false "Add Proxmox-nixos substituters";
  };

  imports = [
    inputs.proxmox-nixos.nixosModules.proxmox-ve
  ];

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      nixpkgs.overlays = [
        inputs.proxmox-nixos.overlays.x86_64-linux # TODO: fix hardcoded value
      ];

      services = {
        proxmox-ve = {
          enable = true;
          ipAddress = "100.115.215.147";
        };

        #TODO: consider changing the root CA of proxmox
        #https://forum.proxmox.com/threads/proxmox-ui-caddy-and-reverse-proxy.83198/
        caddy.virtualHosts."pve.i.zaluru.com".extraConfig = ''
          reverse_proxy 100.115.215.147:8006 {
            transport http {
              tls_trust_pool file /etc/caddy/pve-root-ca.pem # Path to PVE root cert
            }
          }
        '';

        # Make vmbr0 bridge visible in Proxmox web interface
        proxmox-ve.bridges = [ "vmbr0" ];
      };

      systemd = {
        tmpfiles.rules = [
          "C /etc/caddy/pve-root-ca.pem 0400 caddy caddy - /etc/pve/pve-root-ca.pem"
        ];

        # Actually set up the vmbr0 bridge
        network = {

          networks = {
            "10-lan" = {
              matchConfig.Name = [ "en01" ];
              networkConfig = {
                Bridge = "vmbr0";
              };

              "10-lan-bridge" = {
                matchConfig.Name = "vmbr0";
                networkConfig = {
                  IPv6AcceptRA = true;
                  DHCP = "ipv4";
                };
                linkConfig.RequiredForOnline = "routable";
              };
            };
          };

          netdevs."vmbr0" = {
            netdevConfig = {
              Name = "vmbr0";
              Kind = "bridge";
            };
          };

        };
      };

    })
    (lib.mkIf cfg.substituters.enable {
      nix.settings = {
        substituters = lib.mkAfter [
          "https://cache.saumon.network/proxmox-nixos"
        ];

        trusted-public-keys = lib.mkAfter [
          "proxmox-nixos:D9RYSWpQQC/msZUWphOY2I5RLH5Dd6yQcaHIuug7dWM="
        ];
      };
    })
  ];
}
