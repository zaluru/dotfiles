{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.services.comin;

in
{
  options.mine.services.comin = {
    enable = mkEnableOption "Enable Comin deployment service.";
  };

  config = mkIf cfg.enable {

    services.comin = {
      enable = true;
      remotes = [
        {
          name = "origin";
          url = "https://codeberg.org/zaluru/dotfiles.git";
          branches.main.name = "main";
          auth.access_token_path = config.sops.secrets."codeberg-access-token-deployment-comin".path;
        }
      ];
    };

    sops.secrets."codeberg-access-token-deployment-comin" = {
      sopsFile =
        inputs.nix-private-config.packages.${pkgs.stdenv.hostPlatform.system}.mySecrets
        + "/encrypted/shared.yaml";
    };

  };
}
