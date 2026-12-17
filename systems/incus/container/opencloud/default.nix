{
  lib,
  config,
  inputs,
  ...
}:
let

  inherit (lib.zaluru) enabled;

  domain = "cloud.i.zaluru.com";

in
{
  imports = [
    ../../../../overlays/inputs
    (inputs.import-tree ../../../../modules)
    inputs.nix-private-config.nixosModules.configs
  ];

  config = {
    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
    services.nginx = {
      recommendedProxySettings = true; # This is important!
      virtualHosts = {
        "${domain}".useACMEHost = "${domain}";
      };
    };

    security.acme.acceptTerms = true;

    security.acme.certs."${domain}" = {
      domain = "${domain}";
      dnsProvider = "bunny";
      environmentFile = "${config.sops.templates."dns_bunny_api_key.env".path}";
      group = config.services.nginx.group;
    };

    mine = {
      trait = {
        secrets.sops = enabled;
      };
      services = {
        netbird.client.main = enabled;
        opencloud = enabled;
      };
      system.networking.hostName = "incus-opencloud";
    };

    sops.templates."dns_bunny_api_key.env" = {
      content = ''
        BUNNY_API_KEY=${config.sops.placeholder."bunny-net-api-key"}
      '';
      owner = config.security.acme.defaults.group;
    };

    sops.secrets = {
      bunny-net-api-key = { };
    };

    system.stateVersion = "26.11";
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
