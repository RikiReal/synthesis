{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.core.terminal;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
  waylandEnabled = config.synthesis.desktop.wayland.enable;
in
{
  options.synthesis.core.terminal.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Whether to enable terminal, Fish shell, and CLI developer environment.";
  };

  config = lib.mkIf cfg.enable {
    programs.fish.enable = true;

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_name: _userCfg: {
        # Shell
        programs.fish = {
          enable = true;
          functions = {
            fish_greeting = {
              body = "fastfetch";
            };
          };
        };

        # Prompt
        programs.starship = {
          enable = true;
          enableFishIntegration = true;
          presets = [ "bracketed-segments" ];
        };

        # System information tool
        programs.fastfetch = {
          enable = true;
          settings = {
            logo = {
              type = "kitty";
              source = ../../assets/oni-mask.png;
              height = 20;
              padding = {
                top = 1;
                left = 5;
              };
            };

            display = {
              separator = ": ";
              key = {
                paddingLeft = 3;
              };
            };
            modules = [
              {
                type = "custom";
                format = "┌─────────────────────────────────────────────────────────────────┐";
              }
              "break"
              {
                type = "title";
                key = "User";
              }
              "os"
              "kernel"
              "uptime"
              "break"
              {
                type = "custom";
                format = "├─────────────────────────────────────────────────────────────────┤";
              }
              "break"
              "shell"
              "wm"
              "theme"
              "icons"
              "font"
              "cursor"
              "terminal"
              "terminalfont"
              "break"
              {
                type = "custom";
                format = "├─────────────────────────────────────────────────────────────────┤";
              }
              "break"
              "display"
              "cpu"
              "gpu"
              "memory"
              "locale"
              "break"
              {
                type = "custom";
                format = "└─────────────────────────────────────────────────────────────────┘";
              }
              "break"
              {
                type = "colors";
                symbol = "block";
                block = {
                  width = 5;
                  range = [
                    0
                    7
                  ];
                };
              }
            ];
          };
        };

        # File manager
        programs.superfile = {
          enable = true;
          settings = {
            theme = "rose-pine";
          };
        };

        # Environment switcher, per-project config loader
        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
          enableFishIntegration = true;
        };

        home.sessionVariables.EDITOR = "vim";

        # Terminal
        programs.kitty = lib.mkIf waylandEnabled {
          enable = true;
          enableGitIntegration = true;
          shellIntegration.enableFishIntegration = true;
          settings = {
            window_padding_width = 5;
            remember_window_size = false;
          };
        };

        # Terminal & Image Utilities
        home.packages = lib.mkIf waylandEnabled (
          with pkgs;
          [
            kitty-img # Image viewer for kitty terminal
            timg # Terminal image viewer
          ]
        );
      }) hmAccounts
    );
  };
}
