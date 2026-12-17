{
  lib,
  config,
  pkgs,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.services.opencloud;

in
{
  options.mine.services.opencloud = {
    enable = mkEnableOption "Enable OpenCloud.";
  };

  config = mkIf cfg.enable {
    services = {
      opencloud = {
        enable = true;

        url = "https://cloud.i.zaluru.com";
        address = "127.0.0.1";

        package = pkgs.opencloud;

        environment = {
          PROXY_TLS = "false";
        };

        environmentFile = "/etc/opencloud-admin-pass";
      };

      nginx.virtualHosts = {
        "cloud.i.zaluru.com" = {
          enableACME = true;
          forceSSL = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:9200";
            proxyWebsockets = true;
            recommendedProxySettings = true;
          };
        };
      };

    };

    environment.etc."opencloud-admin-pass".text = ''
      IDM_ADMIN_PASSWORD=secure-password
    '';
  };
}
