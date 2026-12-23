{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  synthesis.core.users.enable = true;
  synthesis.core.system.enable = true;
  synthesis.hardware.amd.enable = true;
  synthesis.desktop.gaming.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.sddm.enable = true;
  synthesis.desktop.stylix.enable = true;
}
