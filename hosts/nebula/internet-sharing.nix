{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let

  inherit (lib.zaluru) enabled;
  inherit (config.mine) user;

  lan = "enp5s0";
  wan = "wlp0s20f0u5";

in

{
  config = {
    networking.networkmanager.unmanaged = [ lan ];

    networking.interfaces.${lan} = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "10.42.0.1";
          prefixLength = 24;
        }
      ];
    };

    networking.nat = {
      enable = true;
      internalInterfaces = [ lan ];
      externalInterface = wan;
    };

    networking.firewall.interfaces."enp5s0" = {
      allowedUDPPorts = [
        53
        67
      ];
      allowedTCPPorts = [ 53 ];
    };

    services.dnsmasq = {
      enable = true;
      resolveLocalQueries = false;
      settings = {
        interface = lan;
        bind-dynamic = true;
        dhcp-range = [ "10.42.0.2,10.42.0.254,12h" ];
      };
    };
  };
}
