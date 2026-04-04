{
  description = "NixOS con Zen Browser";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    home-manager.url = "github:nix-community/home-manager/release-25.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
  };

  outputs = { self, nixpkgs, home-manager, zen-browser, ... }:
    let
      mkHost =
        {
          system,
          hostName,
          username,
          homeDirectory ? "/home/${username}",
          hostModule,
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit hostName username homeDirectory;
          };
          modules = [
            hostModule
            home-manager.nixosModules.home-manager
            ({ pkgs, config, lib, ... }: {
              environment.systemPackages = [
                zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
              ];

              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.extraSpecialArgs = {
                inherit username homeDirectory;
              };
              home-manager.users = {
                "${username}" = import ./home/migust.nix;
              };
            })
          ];
        };
    in
    {
      nixosModules.common = ./common.nix;
      homeManagerModules.migust = ./home/migust.nix;

      nixosConfigurations.nixos = mkHost {
        system = "x86_64-linux";
        hostName = "nixos";
        username = "migust";
        hostModule = ./hosts/nixos;
      };
    };
}
