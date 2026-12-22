{
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/surface-luks-kb-fix.nix
    ../../modules/hardware-intel.nix
    ../../modules/windowManager.nix
    ../../modules/users.nix
    ../../modules/stylix.nix
    ../../modules/bluetooth.nix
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
