{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./surface.nix
    ../../modules
  ];

  synthesis.core.users.accounts.rijad = {
    description = "Rijad";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    homeManager.imports = [ ../../home/users/rijad/home.nix ];
    stylix.image = ../../assets/wallpapers/johnny-porsche.png;
  };
  synthesis.hardware.bluetooth.enable = true;
  synthesis.hardware.intel.enable = true;
  synthesis.hardware.printing.enable = true;
  synthesis.desktop.enable = true;
  synthesis.dev.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
