{
  description = "Synthesis: A complete and functional NixOS configuration for my personal setup";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    hyprland.url = "github:hyprwm/Hyprland";

    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      hyprland,
      stylix,
      nixos-hardware,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      mkHost =
        hostName:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${hostName}/configuration.nix
            {
              synthesis.core.system.hostName = nixpkgs.lib.mkDefault hostName;
              nixpkgs.overlays = [
                (final: _prev: {
                  synthesis = import ./scripts { pkgs = final; };
                })
              ];
            }
          ];
        };
      kanbanApp = pkgs.writeShellApplication {
        name = "synthesis-kanban";
        runtimeInputs = [
          pkgs.python3
        ];
        text = ''
          exec python3 ${./kanban/server.py} --ui ${./kanban/index.html} "$@"
        '';
      };
    in
    {
      nixosConfigurations = {
        desktop = mkHost "desktop";
        surface = mkHost "surface";
      };

      apps.${system}.kanban = {
        type = "app";
        program = "${kanbanApp}/bin/synthesis-kanban";
      };
    };
}
