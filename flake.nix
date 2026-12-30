{
  description = "A Hyprland desktop with a floating dock and keyboard-driven workflows, built on NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    { self, nixpkgs, home-manager, plasma-manager, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      slots = [ "first" "second" ];
      machinePath = slot: ./machines + "/${slot}";
      configuredSlots = builtins.filter (
        slot: builtins.pathExists (machinePath slot + "/profile.nix")
      ) slots;
    in
    {
      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pear = import ./packages/pearos.nix { pkgs = nixpkgs.legacyPackages.${system}; };
        in
        {
          inherit (pear) pafari;
          pearos-inter = pear.font;
        }
      );

      nixosModules.default = {
        imports = [
          home-manager.nixosModules.home-manager
          ./modules/desktop.nix
        ];
        macNix.plasmaModule = plasma-manager.homeModules.plasma-manager;
      };

      nixosConfigurations = nixpkgs.lib.genAttrs configuredSlots (
        slot:
        nixpkgs.lib.nixosSystem {
          modules = [
            self.nixosModules.default
            (machinePath slot + "/configuration.nix")
            (machinePath slot + "/profile.nix")
          ];
        }
      );
    };
}
