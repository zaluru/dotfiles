{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    import-tree.url = "github:denful/import-tree";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    musnix.url = "github:musnix/musnix";
    nixarr.url = "github:rasmus-kirk/nixarr";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    pelican-wings.url = "https://codeberg.org/zaluru/pelican-wings-flake/archive/master.tar.gz";
    #pelican-wings.url = "path:/home/zaluru/projects/infra/pterodactyl-wings-flake";
    proxmox-nixos.url = "github:SaumonNet/proxmox-nixos";
    recomplauncher.url = "github:elripalda/RecompLauncher/v0.90.0-beta.70";

    nix-private-config = {
      url = "git+ssh://git@codeberg.org/zaluru/nix-private-config.git?ref=main&shallow=1";
      #url = "path:/home/zaluru/projects/infra/nix-private-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    astronvim = {
      url = "github:AstroNvim/AstroNvim/v3.40.3";
      flake = false;
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS/0675c52b1fb3b358c5d4c835f8d879f1428f4c71";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quadlet-nix.url = "github:SEIAROTg/quadlet-nix";

    # Pinned packages
    # You can find the nixpkgs reference easly at https://www.nixhub.io/
    davinci-resolve-pkgs.url = "github:nixos/nixpkgs/d7bdd02a6b4b47fc8706eb3d1aee52bcf7c8a060"; # version 21.1.2
    mesa-pkgs.url = "github:nixos/nixpkgs/b2433d29596bc700a008ba0c70aa1659e7595b0c"; # version 26.2.3

    steam-config-nix = {
      url = "github:different-name/steam-config-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #nixos-wsl = {
    #  url = "github:nix-community/NixOS-WSL";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};

    #stylix = {
    #  url = "github:danth/stylix";
    #  inputs = {
    #    nixpkgs.follows = "nixpkgs";
    # };
    #};

    #affinity-nix.url = "github:mrshmllow/affinity-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      unstable,
      home-manager,
      import-tree,
      nix-private-config,
      plasma-manager,
      nix-flatpak,
      astronvim,
      disko,
      nixos-generators,
      nix-index-database,
      nixvim,
      sops-nix,
      nixarr,
      nixos-hardware,
      jovian,
      pelican-wings,
      microvm,
      quadlet-nix,
      proxmox-nixos,
      nixflix,
      #stylix,
      #nixos-wsl,
      #affinity-nix,
      recomplauncher,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib.extend (
        self: super: {
          zaluru = import ./lib {
            inherit inputs;
            lib = self;
          };
        }
      );
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSupportedSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import nixpkgs { inherit system; };
          }
        );
    in
    {
      nixosConfigurations = {
        "nebula" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/nebula/configuration.nix
            nix-index-database.nixosModules.nix-index
            disko.nixosModules.disko
            microvm.nixosModules.host
          ];
        };
        "quasar" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/quasar/configuration.nix
            nix-index-database.nixosModules.nix-index
            disko.nixosModules.disko
            microvm.nixosModules.host
          ];
        };
        "blazar" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/blazar/configuration.nix
            nix-index-database.nixosModules.nix-index
            disko.nixosModules.disko
          ];
        };
        "proteus" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/nebula/configuration.nix
            nix-index-database.nixosModules.nix-index
            disko.nixosModules.disko
          ];
        };
        "work-laptop" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/work-laptop/configuration.nix
            nix-index-database.nixosModules.nix-index
            disko.nixosModules.disko
            nixos-hardware.nixosModules.dell-latitude-e7240
          ];
        };
        "incus-nextcloud" = inputs.nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            "${inputs.nixpkgs}/nixos/modules/virtualisation/lxc-container.nix"
            ./systems/incus/container/nextcloud/configuration.nix
          ];
        };
        "microvm-nextcloud" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./hosts/microvm-nextcloud/configuration.nix
            microvm.nixosModules.microvm
          ];
        };
        "installer-cloud" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit lib;
          };
          modules = [
            ./systems/x86_64-cloud/default.nix
            nix-index-database.nixosModules.nix-index
          ];
        };
      };
      packages = forEachSupportedSystem (
        { pkgs }:
        {
          iso = nixos-generators.nixosGenerate {
            specialArgs = {
              inherit inputs;
              inherit lib;
            };
            system = "x86_64-linux";
            format = "iso";
            modules = [
              ./systems/x86_64-iso/default.nix
              nix-index-database.nixosModules.nix-index
              disko.nixosModules.disko
            ];
          };
          cloud = self.nixosConfigurations.installer-cloud.config.system.build.images.qemu;
          vm-nogui = nixos-generators.nixosGenerate {
            specialArgs = {
              inherit inputs;
              inherit lib;
            };
            system = "x86_64-linux";
            format = "vm-nogui";
            modules = [
              ./systems/x86_64-vm-nogui
              nix-index-database.nixosModules.nix-index
            ];
          };
        }
      );

      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          tf =
            with pkgs;
            mkShell {
              buildInputs = [
                opentofu
                awscli2
              ];
            };
          python =
            with pkgs;
            mkShell {
              buildInputs = [
                python312Full
                (python312.withPackages (
                  ps:
                  with ps;
                  with python312Packages;
                  [
                    requests
                  ]
                ))
              ];
            };
        }
      );
    };
}
