{
  description = "johnos — personal NixOS + home-manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Tracks Claude Code releases faster than nixpkgs.
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nur,
    claude-code,
    plasma-manager,
    ...
  } @ inputs: let
    username = "john";
    systems = ["x86_64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
    pkgsFor = system: nixpkgs.legacyPackages.${system};

    mkHost = {
      hostname,
      home ? true,
    }:
      nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs username hostname;};
        modules =
          [
            ./hosts/${hostname}/configuration.nix
            ./hosts/${hostname}/hardware-configuration.nix
            ./modules/nix.nix
            ./modules/boot.nix
            ./modules/localization.nix
            ./modules/services/fstrim.nix
            {
              networking.hostName = hostname;
              nixpkgs.overlays = [
                nur.overlays.default
                claude-code.overlays.default
                self.overlays.default
              ];
            }
          ]
          ++ nixpkgs.lib.optionals home [
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                extraSpecialArgs = {inherit inputs username;};
                sharedModules = [plasma-manager.homeModules.plasma-manager];
                users.${username} = import ./home.nix;
              };
            }
          ];
      };
  in {
    overlays.default = import ./pkgs;

    packages = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [self.overlays.default];
      };
    in {
      inherit (pkgs) claude-desktop claude-swap;
    });

    nixosConfigurations = {
      nixos = mkHost {hostname = "nixos";};
      ci = mkHost {
        hostname = "ci";
        home = false;
      };
      ci2 = mkHost {
        hostname = "ci2";
        home = false;
      };
    };

    formatter = forAllSystems (system: (pkgsFor system).alejandra);

    devShells = forAllSystems (system: let
      pkgs = pkgsFor system;
    in {
      default = pkgs.mkShell {
        packages = with pkgs; [
          alejandra
          statix
          deadnix
          nixd
          nix-tree
        ];
        shellHook = ''
          git config core.hooksPath .githooks
        '';
      };
    });

    checks = forAllSystems (system: let
      pkgs = pkgsFor system;
      lint = name: tools: cmd:
        pkgs.runCommand name {nativeBuildInputs = tools;} ''
          cd ${self}
          ${cmd}
          touch $out
        '';
    in {
      fmt = lint "fmt-check" [pkgs.alejandra] "alejandra --check .";
      statix = lint "statix-check" [pkgs.statix] "statix check .";
      deadnix = lint "deadnix-check" [pkgs.deadnix] "deadnix --fail .";
    });
  };
}
