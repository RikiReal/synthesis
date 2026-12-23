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
      ];
      homeManager.imports = [ ../../home/users/rijad/home.nix ];
      stylix.image = ../../assets/wallpapers/johnny-porsche.png;
    };
  };
  synthesis.core.system.enable = true;
  synthesis.core.terminal.enable = true;
  synthesis.hardware.bluetooth.enable = true;
  synthesis.hardware.intel.enable = true;
  synthesis.hardware.printing.enable = true;
  synthesis.desktop.apps.enable = true;
  synthesis.desktop.hyprland.enable = true;
  synthesis.desktop.launcher.enable = true;
  synthesis.desktop.sddm.enable = true;
  synthesis.desktop.stylix.enable = true;
  synthesis.desktop.waybar.enable = true;
  synthesis.desktop.wayland.enable = true;
  synthesis.desktop.wlogout.enable = true;
  synthesis.dev.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
