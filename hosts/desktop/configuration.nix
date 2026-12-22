{
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/windowManager.nix
    ../../modules/hardware-amd.nix
    ../../modules/gaming.nix
    ../../modules/users.nix
    ../../modules/stylix.nix
    inputs.home-manager.nixosModules.home-manager
    inputs.stylix.nixosModules.stylix
  ];

  synthesis.core.users.enable = true;
  synthesis.core.system.enable = true;
  synthesis.hardware.amd.enable = true;
  synthesis.desktop.gaming.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.stylix.enable = true;
}
