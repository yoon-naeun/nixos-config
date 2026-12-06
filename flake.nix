
{
  description = "Personal NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    ...
  }: {
    nixosConfigurations.naeun-nixos = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/naeun-nixos

        home-manager.nixosModules.home-manager

        ({ pkgs, ... }: {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            extraSpecialArgs = {
              pkgsUnstable = import nixpkgs-unstable {
                system = pkgs.stdenv.hostPlatform.system;
                config.allowUnfree = true;
              };
            };

            users.naeun = import ./home/naeun;
          };
        })
      ];
    };
  };
}

