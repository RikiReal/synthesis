{ ... }:

{
  home.username = "rijad";
  home.homeDirectory = "/home/rijad";
  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11";

  imports = [
    ./git.nix
    ../../scripts/brightness.nix
  ];

  # Home manager also allows for keybord management
  # home.keyboard

  # Copy wallpapers to home directory
  home.file = {
    "Pictures/Wallpapers" = {
      source = ../../../assets/wallpapers;
      recursive = true;
    };
  };

  # XDG directory setup
  xdg.enable = true;
  xdg.userDirs.enable = true;
  xdg.userDirs.createDirectories = true;
  xdg.userDirs.setSessionVariables = false;

  # Let Home Manager manage itself.
  programs.home-manager.enable = true;
}
