{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./surface.nix
    ../../modules
  ];

  synthesis.core.users = {
    enable = true;
    accounts.rijad = {
      description = "Rijad";
      extraGroups = [
        "networkmanager"
        "wheel"
        "i2c" # For brightness control
        "gamemode" # Adding power scheme management permissions
      ];
      homeManager.imports = [ ../../home/users/rijad/home.nix ];
    };
  };
  synthesis.core.system.enable = true;
  synthesis.hardware.bluetooth.enable = true;
  synthesis.hardware.intel.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.sddm.enable = true;
  synthesis.desktop.stylix.enable = true;
}
