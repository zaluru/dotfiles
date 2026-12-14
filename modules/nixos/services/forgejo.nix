{
  lib,
  config,
  pkgs,
  ...
}:
let

  inherit (lib) mkIf types mkForce;
  inherit (lib.zaluru) mkOpt;
  cfg = config.mine.services.forgejo;

in
{
  options.mine.services.forgejo = {
    enable = mkOpt types.bool false "Forgejo - git forge";
  };

  config = mkIf cfg.enable {

    services = {
      forgejo = {
        enable = true;
        database.type = "postgres";
        lfs.enable = true;
        # https://forgejo.org/docs/latest/admin/config-cheat-sheet/
        settings = {
          server = {
            DOMAIN = "git.i.zaluru.com";
            #SSH_PORT = lib.head config.services.openssh.ports;
            # https://github.com/NixOS/nixpkgs/issues/306205
            START_SSH_SERVER = true;
            DISABLE_SSH = true;
            ROOT_URL = "https://${config.services.forgejo.settings.server.DOMAIN}/";
            HTTP_PORT = 3000;
          };
          service = {
            DISABLE_REGISTRATION = false;
            ALLOW_ONLY_EXTERNAL_REGISTRATION = true; # so only users from kanidm can register
            ENABLE_INTERNAL_SIGNIN = false;
            ENABLE_BASIC_AUTHENTICATION = false;
          };
          openid = {
            ENABLE_OPENID_SIGNIN = false;
          };
          oauth2_client = {
            ENABLE_AUTO_REGISTRATION = true;
            ACCOUNT_LINKING = "disabled";
          };
        };

      };

      openssh.settings.AcceptEnv = mkForce [ "GIT_PROTOCOL" ]; # TODO: Conflicts with proxmox, set temporarly for testing

      caddy.virtualHosts."git.i.zaluru.com".extraConfig = ''
        request_body {
          max_size 512MB
        }

        reverse_proxy localhost:3000
      '';
    };

    sops.secrets = {
      forgejo-admin-password.owner = "forgejo";
      forgejo-oauth2-secret = {
        key = "kanidm-oauth2-forgejo-secret";
        owner = "forgejo";
      };
    };
    systemd.services.forgejo.preStart =
      let
        forgejo-cmd = "${lib.getExe config.services.forgejo.package}";
        pwd = config.sops.secrets.forgejo-admin-password;
        oauth2-secret = config.sops.secrets.forgejo-oauth2-secret;
        oauth2-key = "forgejo";
        oauth2-name = "kanidm";
        user = "admin-zaluru"; # Forgejo doesn't allow creation of an account named "admin"
      in
      ''
        ${forgejo-cmd} admin user create --admin --email "root@localhost" --username ${user} --password "$(tr -d '\n' < ${pwd.path})" || true

        ${forgejo-cmd} admin auth add-oauth --provider openidConnect --name ${oauth2-name} --key ${oauth2-key} --secret "$(tr -d '\n' < ${oauth2-secret.path})" --auto-discover-url=https://idm.i.zaluru.com/oauth2/openid/forgejo/.well-known/openid-configuration --scopes='openid email' || true
      '';

    environment.systemPackages = [ pkgs.forgejo-cli ];
  };
}
