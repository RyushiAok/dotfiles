{
  description = "dotfiles flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          atlas-standard = pkgs.callPackage ./pkgs/atlas-standard.nix { };
          cleanup-nix-backups = pkgs.writeShellScriptBin "cleanup-nix-backups" ''
            set -euo pipefail
            sudo find /etc -maxdepth 3 -name "*.backup-before-nix" 2>/dev/null | tee /dev/stderr
            sudo find /etc -maxdepth 3 -name "*.backup-before-nix" -delete 2>/dev/null
          '';
          sync-secrets = pkgs.writeShellScriptBin "sync-secrets" (builtins.readFile ./.config/nix-darwin/scripts/sync-secrets.sh);
        }
      );

      homeConfigurations = {
        "linux" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [ ./.config/home-manager/configuration.nix ];
        };
      };
      darwinConfigurations."mac" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = {
          inherit inputs outputs;
          user =
            let
              sudoUser = builtins.getEnv "SUDO_USER";
              currentUser = builtins.getEnv "USER";
            in
            if sudoUser != "" then sudoUser else currentUser;
        };
        modules = [
          {
            system.primaryUser = builtins.getEnv "USER";
          }
          ./.config/nix-darwin/configuration.nix
        ];
      };
    };
}
