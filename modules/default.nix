{ ... }:

{
  imports = [
    ./bluetooth.nix
    ./gaming.nix
    ./hardware-amd.nix
    ./hardware-intel.nix
    ./stylix.nix
    ./surface-luks-kb-fix.nix
    ./system.nix
    ./users.nix
    ./windowManager.nix
  ];
}
