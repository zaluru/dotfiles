{
  pkgs,
  lib,
  config,
  ...
}:
let

  inherit (lib) mkEnableOption mkIf mkForce;
  cfg = config.mine.system.services.keyring-pam-kde;

  myOverlay = _final: _prev: {
    kwallet = pkgs.unstable.kwallet;
  };

in
{
  options.mine.system.services.keyring-pam-kde = {
    enable = mkEnableOption "Enable KDE keyring pam service";
  };

  # Kwallet GUI does not seem to be showing everything that is stored inside of it, for example I was not able to find an entry for ente auth
  # To search for more
  /*
    nix-shell -p 'python3.withPackages (p: [ p.secretstorage ])' --run 'python3 - <<EOF
    import secretstorage
    bus = secretstorage.dbus_init()
    for col in secretstorage.get_all_collections(bus):
        if col.is_locked(): col.unlock()
        for item in col.get_all_items():
            print(col.get_label(), "|", item.get_label(), "|", item.get_attributes())
    EOF'
  */
  # And then to delete entries, for example in case of ente auth
  # nix-shell -p libsecret --run 'secret-tool clear account io.ente.auth.secureStorage'

  # TODO: does not seem to be working :|
  config = mkIf cfg.enable {
    nixpkgs.overlays = [ myOverlay ];

    security.pam.services.login.kwallet = {
      enable = true;
      package = mkForce pkgs.kdePackages.kwallet-pam;
    };

    security.pam.services.gdm-password.kwallet = {
      enable = true;
      package = mkForce pkgs.kdePackages.kwallet-pam;
    };
  };
}
