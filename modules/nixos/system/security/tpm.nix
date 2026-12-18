{ lib, config, ... }:
let

  inherit (lib) mkEnableOption mkIf mkMerge;
  inherit (config.mine) user;
  cfg = config.mine.system.security.tpm;

in
{

  # https://wiki.nixos.org/wiki/TPM

  options.mine.system.security.tpm = {
    enable = mkEnableOption "Enable TPM (Trusted Platform Module)";
    ssh-agent-support = mkEnableOption "Enable ssh-agent support for tpm2";
  };

  config = mkMerge [
    (mkIf cfg.enable {
      security.tpm2 = {
        enable = true;
        pkcs11.enable = true; # expose /run/current-system/sw/lib/libtpm2_pkcs11.so
        tctiEnvironment.enable = true; # TPM2TOOLS_TCTI and TPM2_PKCS11_TCTI env variables
      };
      users.users."${user.name}".extraGroups = [ "tss" ]; # tss group has access to TPM devices
    })

    (mkIf cfg.ssh-agent-support {
      home-manager.users.${user.name} = {
        services.ssh-agent.pkcs11Whitelist = [
          "${config.security.tpm2.pkcs11.package}/lib/*,/run/current-system/sw/lib/*"
        ];
        programs.ssh.settings."*" = {
          PKCS11Provider = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
        };
      };
    })
  ];
}
