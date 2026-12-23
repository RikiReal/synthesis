{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./surface.nix
    ../../modules
  ];

  synthesis.core.users.enable = true;
  synthesis.core.system.enable = true;
  synthesis.hardware.bluetooth.enable = true;
  synthesis.hardware.intel.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.sddm.enable = true;
  synthesis.desktop.stylix.enable = true;
}
