{
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    inputs.home-manager.nixosModules.home-manager
    inputs.stylix.nixosModules.stylix
    inputs.nixos-hardware.nixosModules.microsoft-surface-common
  ];
  hardware.microsoft-surface.kernelVersion = "stable";

  synthesis.core.users.enable = true;
  synthesis.core.system.enable = true;
  synthesis.hardware.bluetooth.enable = true;
  synthesis.hardware.intel.enable = true;
  synthesis.hardware.surfaceLuksKbFix.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.stylix.enable = true;
}
