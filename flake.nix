{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    import-tree.url = "github:denful/import-tree";
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    musnix.url = "github:musnix/musnix";
    quadlet-nix.url = "github:SEIAROTg/quadlet-nix";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    proxmox-nixos.url = "github:SaumonNet/proxmox-nixos";
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS/0675c52b1fb3b358c5d4c835f8d879f1428f4c71";
    nixarr.url = "github:rasmus-kirk/nixarr";

    nix-private-config = {
      url = "git+ssh://git@codeberg.org/zaluru/nix-private-config.git?ref=main&shallow=1";
      #url = "path:/home/zaluru/projects/infra/nix-private-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    steam-config-nix = {
      url = "github:different-name/steam-config-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-splash-plasma6 = {
      url = "git+ssh://git@codeberg.org/zaluru/nixos-splash-plasma6.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pinned packages
    # https://www.nixhub.io/
    davinci-resolve-pkgs.url = "github:nixos/nixpkgs/d7bdd02a6b4b47fc8706eb3d1aee52bcf7c8a060"; # 21.1.2
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (inputs)
        disko
        nix-index-database
        microvm
        ;

      lib = nixpkgs.lib.extend (
        self: _super: {
          zaluru = import ./lib {
            inherit inputs;
            lib = self;
          };
        }
      );

      specialArgs = {
        inherit inputs lib;
      };

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forEachSupportedSystem =
        f:
        lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import nixpkgs {
              inherit system;
            };
          }
        );

      commonModules = [
        nix-index-database.nixosModules.nix-index
        disko.nixosModules.disko
      ];

      hostExtraModules = {
        nebula = [
          microvm.nixosModules.host
        ];

        quasar = [
          microvm.nixosModules.host
        ];
      };

      hostDirectories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts);

      incusContainerDirectories = lib.filterAttrs (_: type: type == "directory") (
        builtins.readDir ./systems/incus/container
      );

      mkSystem =
        { modules }:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs modules;
        };

      mkHost =
        name: _:
        let
          hostDir = ./hosts + "/${name}";
          extraModules = hostExtraModules.${name} or [ ];
        in
        mkSystem {
          modules = [
            (import hostDir)
          ]
          ++ commonModules
          ++ extraModules;
        };

      mkIncusContainer =
        name: _:
        let
          containerDir = ./systems/incus/container + "/${name}";
        in
        mkSystem {
          modules = [
            "${inputs.nixpkgs}/nixos/modules/virtualisation/lxc-container.nix"
            (import containerDir)
          ]
          ++ commonModules;
        };

      nixosConfigurations =
        (lib.mapAttrs mkHost hostDirectories)
        // (lib.mapAttrs' (name: value: {
          name = "incus-${name}";
          value = mkIncusContainer name value;
        }) incusContainerDirectories);

    in
    {
      inherit nixosConfigurations;

      packages.x86_64-linux = {
        # iso = mkImage "iso" [
        #   ./systems/x86_64-iso/default.nix
        #   diskoModule
        # ];

        # vm-nogui = mkImage "vm-nogui" [
        #   ./systems/x86_64-vm-nogui
        # ];

        # cloud = self.nixosConfigurations.installer-cloud.config.system.build.images.qemu;
      };

      checks = forEachSupportedSystem (
        { system, ... }:
        {
          pre-commit = inputs.git-hooks.lib.${system}.run {
            src = ./.;

            hooks = {
              nixfmt.enable = true;
              statix.enable = true;
              deadnix.enable = true;
            };
          };
        }
      );

      formatter = forEachSupportedSystem (
        { pkgs, ... }:
        pkgs.nixfmt-tree
      );

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        let
          preCommit = self.checks.${system}.pre-commit;

          mkDevShell =
            packages:
            pkgs.mkShell {
              inherit (preCommit) shellHook;
              packages = preCommit.enabledPackages ++ packages;
            };

        in
        {
          default = mkDevShell [ ];

          tf = mkDevShell [
            pkgs.opentofu
            pkgs.awscli2
          ];
        }
      );
    };
}
