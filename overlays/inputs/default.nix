{ inputs, ... }:
let
  unstablePkgs = final: _prev: {
    unstable = import inputs.unstable {
      inherit (final) config;
      inherit (final.stdenv.hostPlatform) system;
    };
  };

  davinciResolvePkgs = final: _prev: {
    davinci-resolve-pkgs = import inputs.davinci-resolve-pkgs {
      inherit (final) config;
      inherit (final.stdenv.hostPlatform) system;
    };
  };

  # less disk usage, as input used 331 M, as overlay with sparseCheckout 46M
  dashboardIconsSvg = _final: prev: {
    dashboard-icons-svg = prev.runCommand "dashboard-icons-svg" { } ''
      cp -r ${
        prev.fetchgit {
          name = "dashboard-icons-svg";
          url = "https://github.com/homarr-labs/dashboard-icons";
          rev = "a3b1928ca23eb004d33577c7473474aeb0d58bef";
          sparseCheckout = [ "svg" ];
          hash = "sha256-tfsitrj6Y/OLs7+mpKIDakEoT8ceRmTQEctue2yH7f0=";
        }
      }/svg $out
    '';
  };

in
{
  nixpkgs.overlays = [
    unstablePkgs
    davinciResolvePkgs
    dashboardIconsSvg
  ];
}
