{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.desktop;
in
{
  imports = [
    ./apps.nix
    ./brightness.nix
    ./gaming.nix
    ./hyprland
    ./launcher.nix
    ./sddm.nix
    ./stylix.nix
    ./waybar.nix
    ./wayland.nix
    ./wlogout.nix
  ];

  options.synthesis.desktop.enable = lib.mkEnableOption "Synthesis desktop environment with sensible Wayland/Hyprland defaults";

  config = lib.mkIf cfg.enable {
    synthesis.desktop = {
      apps.enable = lib.mkDefault true;
      hyprland.enable = lib.mkDefault true;
      launcher.enable = lib.mkDefault true;
      sddm.enable = lib.mkDefault true;
      stylix.enable = lib.mkDefault true;
      waybar.enable = lib.mkDefault true;
      wayland.enable = lib.mkDefault true;
      wlogout.enable = lib.mkDefault true;
    };
  };
}
