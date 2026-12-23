{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.stylix;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
in
{
  imports = [
    inputs.stylix.nixosModules.stylix
  ];

  options.synthesis.desktop.stylix = {
    enable = lib.mkEnableOption "Stylix system-wide theming";

    image = lib.mkOption {
      type = lib.types.path;
      default = ../../assets/wallpapers/johnny-porsche.png;
      description = "System-wide wallpaper image used by Stylix (Plymouth, TTY, and default user theme).";
    };
  };

  options.synthesis.core.users.accounts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.stylix.image = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Optional per-user Stylix wallpaper image override.";
        };
      }
    );
  };

  config = lib.mkIf cfg.enable {
    # Enable styling framework
    stylix.enable = true;
    stylix.image = cfg.image;
    stylix.polarity = "dark";

    stylix.cursor.package = pkgs.rose-pine-cursor;
    stylix.cursor.name = "BreezeX-RosePine-Linux";
    stylix.cursor.size = 32;

    stylix.opacity = {
      popups = 0.9;
      terminal = 0.7;
      # desktop = 1;
      # applications = 0.8;
    };

    stylix.icons = {
      enable = true;
      package = pkgs.rose-pine-icon-theme;
      dark = "rose-pine-moon";
      light = "rose-pine-dawn";
    };

    stylix.fonts = {
      sizes = {
        applications = 14;
        desktop = 12;
        terminal = 14;
      };

      serif = {
        package = pkgs.inter;
        name = "Inter";
      };

      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };

      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_name: userCfg: {
        stylix.image = lib.mkIf (userCfg.stylix.image != null) userCfg.stylix.image;
        stylix.targets = {
          firefox.profileNames = [ "default" ];
          rofi.alternatePattern = false;
          waybar = {
            addCss = false;
            font = "sansSerif"; # Monospaced fonts dont look as good as sansSerif fonts in waybar. because they way icons and glyphs are rendered.
          };
          zed.colors.enable = false; # For some reason it applies a light theme, even though I set the polarity to dark.
        };
      }) hmAccounts
    );
  };
}
