{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.hyprland;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
in
{
  options.synthesis.desktop.hyprland.enable =
    lib.mkEnableOption "Hyprland window manager and session ecosystem";

  config = lib.mkIf cfg.enable {
    # Enable cache for Hyprland and its dependencies.
    nix.settings = {
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    # Enable hyprlock (or other screen lockers) to unlock the screen
    security.pam.services.hyprlock = {
      enable = true;
    };

    # Window Manager
    # Install Hyprland as a NixOS module
    # This is not the configuration, which is done with home-manager and wayland.windowManager.hyprland
    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage =
        inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    };

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        imports = [
          ./home
          (import ./home/session.nix { stylixEnabled = config.synthesis.desktop.stylix.enable; })
        ];
      }) hmAccounts
    );
  };
}
