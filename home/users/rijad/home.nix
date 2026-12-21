{ pkgs, ... }:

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

  stylix.targets.zed.colors.enable = false; # For some reason it applies a light theme, even though I set the polarity to dark.
  stylix.targets.firefox.profileNames = ["default"];

  imports = [
    ./git.nix
    ../../modules/hyprland
    ../../modules/desktop.nix
    ../../modules/launcher.nix
    ../../modules/terminal.nix
    ../../modules/waybar.nix
    ../../modules/wlogout.nix
    ../../scripts/brightness.nix
    ../../scripts/song-detail.nix
    ../../scripts/album-art.nix
  ];

  # Home manager also allows for keybord management
  # home.keyboard

  # Copy wallpapers to home directory
  home.file = {
    "Pictures/Wallpapers" = {
      source = ../../wallpapers;
      recursive = true;
    };
  };

  # Packages without further configuration
  home.packages = with pkgs; [
    # GUI & Desktop Applications
    # discord-canary # Discord canary supports screen sharing under wayland
    webcord # Discord replacement
    nautilus # File manager (GUI)
    pear-desktop # Youtube music wrapper
    actual-server # Finance app
    libreoffice # Office suite

    # Audio & Display Management
    pwvucontrol # Volume control (GUI)
    ddcutil # For brightness control (external monitor)
    brightnessctl

    # Gaming & System Monitoring
    mangohud # FPS and performance metrics overlay for games

    # Screen Capture & Wayland Utilities
    grim # Screenshot tool
    slurp # Select area to screenshot
    swappy # Annotate screenshots
    wl-clipboard # Wayland clipboard utilities
    wl-screenrec # Efficient Wayland screen recorder

    # Terminal & Image Utilities
    kitty-img # Image viewer for kitty terminal
    timg # Terminal image viewer

    # App Launchers & Menus
    rofi-network-manager # Standalone rofi script for managing network connections

    # Nix Language Servers
    nil # Nix language server (fast, lightweight syntax and diagnostics)
    nixd # Alternative Nix language server (deep NixOS options and docs evaluation)
    nixfmt # Official Nix code formatter

    tor-browser # Private browser
    opencode # Coding agent
  ];

  systemd.user.services = {
    # Enable the actual-server service on startup
    actual-server = {
      Unit = {
        Description = "Actual Server";
      };

      Service = {
        Type = "exec";
        ExecStart = "${pkgs.actual-server}/bin/actual-server";
        After = [ "network.target" ];
        Restart = "always";
        RestartSec = 5;
        User = "rijad";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };

  # XDG directory setup
  xdg.enable = true;
  xdg.userDirs.enable = true;
  xdg.userDirs.createDirectories = true;
  xdg.userDirs.setSessionVariables = false;

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/rijad/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "vim";
  };

  # Let Home Manager manage itself.
  programs.home-manager.enable = true;
}
