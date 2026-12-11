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
  cfg = config.mine.services.dex;

  domain = "idm.i.zaluru.com";
  origin = "https://${domain}";
  issuer = "${origin}/dex";

in
{
  # TODO: WIP
  # Source: https://github.com/kanidm/kanidm/discussions/4474
  options.mine.services.kanidm.dex = {
    enable =
      mkOpt types.bool false
        "Dex - federated OpenID connect. Used in my infra for Device Authorization Grants that are not yet supported on kanidm";
  };

  config = mkIf cfg.enable {
    services.dex = {
      enable = true;

      environmentFile = config.sops.templates."dex.env".path;

      settings = {
        inherit issuer;

        storage = {
          type = "sqlite3";
          config.file = "/var/lib/dex/dex.db";
        };

        web = {
          http = "127.0.0.1:5556";
        };

        expiry = {
          deviceRequests = "5m";
          idTokens = "24h";
          authRequests = "24h";
          signingKeys = "6h";
        };

        logger = {
          level = "info";
          format = "text";
        };

        oauth2 = {
          responseTypes = [ "code" ];
          skipApprovalScreen = true;
          alwaysShowLoginScreen = false;
        };

        enablePasswordDB = false;

        staticClients = [
          {
            id = "incusos_cluster";
            name = "IncusOS cluster deployment";
            public = true;

            redirectURIs = [
              "https://cluster.virt.example.org:8443/oidc/callback"
              "/dex/device/callback"
            ];
          }
        ];

        connectors = [
          {
            type = "oidc";
            id = "oidc_kani";
            name = "Kanidm (OIDC)";

            config = {
              issuer = "${origin}/oauth2/openid/dexidp";

              clientID = "dexidp";
              clientSecret = "$KANIDM_CLIENT_SECRET";

              redirectURI = "${issuer}/callback";

              scopes = [
                "openid"
                "profile"
                "email"
                "offline_access"
              ];
            };
          }
        ];
      };
    };

    sops.templates."dex.env" = {
      content = ''
        KANIDM_CLIENT_SECRET=${config.sops.placeholder."kanidm/dex-client-secret"}
      '';

      restartUnits = [ "dex.service" ];
    };

    systemd.services.dex = {
      serviceConfig = {
        StateDirectory = "dex";
        StateDirectoryMode = "0700";
      };

      after = [
        "network-online.target"
        "kanidm.service"
        "nginx.service"
      ];

      wants = [ "network-online.target" ];
    };
  };
}
