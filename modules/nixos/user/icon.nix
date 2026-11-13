{
  lib,
  config,
  inputs,
  ...
}:
let

  inherit (config.mine) user;
  inherit (lib) mkEnableOption mkIf;
  cfg = config.mine.user.icon;

in
{
  options.mine.user.icon = {
    enable = mkEnableOption "Enable user icon";
    icon = lib.mkOption {
      description = "Path to icon file";
      type = lib.types.str;
      default = "${builtins.toString ( inputs.nix-private-config + /media/user-icons/disillusion.png )}";
    }; 
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      # TODO: replace this whole config file so it can be templated
      "f+ /var/lib/AccountsService/users/${user.name}  0600 root root - [User]\\nSession=plasma\\nSessionType=wayland\\nIcon=/var/lib/AccountsService/icons/${user.name}\\nSystemAccount=false\\n"
      "L+ /var/lib/AccountsService/icons/${user.name}  - - - - ${cfg.icon}"
    ];
  };
}
