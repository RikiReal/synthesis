{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.dev;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
  waylandEnabled = config.synthesis.desktop.wayland.enable;
in
{
  options.synthesis.dev.enable = lib.mkEnableOption "Developer tools (Zed editor, Nix LSPs/formatter, jq, OpenCode)";

  config = lib.mkIf cfg.enable {
    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_name: _userCfg: {
        # Command line JSON processor
        programs.jq.enable = true;

        # Visual code editor
        programs.zed-editor = lib.mkIf waylandEnabled {
          enable = true;
          userSettings = {
            theme = "Rosé Pine Moon";
          };
          extensions = [ "Rosé Pine" ];
        };

        home.packages = with pkgs; [
          # Nix Language Servers
          nil # Nix language server (fast, lightweight syntax and diagnostics)
          nixd # Alternative Nix language server (deep NixOS options and docs evaluation)
          nixfmt # Official Nix code formatter
          opencode # Coding agent
        ];
      }) hmAccounts
    );
  };
}
