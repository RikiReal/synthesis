{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.apps;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;

  hmApps =
    { config, ... }:
    {
      # Web browser
      programs.firefox = {
        enable = true;
        profiles = {
          default = {
            id = 0;
            name = "Default";
          };
        };
        configPath = "${config.xdg.configHome}/mozilla/firefox";
      };

      # GUI & Desktop Applications
      home.packages = with pkgs; [
        # discord-canary # Discord canary supports screen sharing under wayland
        webcord # Discord replacement
        nautilus # File manager (GUI)
        pear-desktop # Youtube music wrapper
        actual-server # Finance app
        libreoffice # Office suite
        tor-browser # Private browser
      ];

      systemd.user.services = {
        # Enable the actual-server service on startup
        actual-server = {
          Unit = {
            Description = "Actual Server";
            After = [ "network.target" ];
          };

          Service = {
            Type = "exec";
            ExecStart = "${pkgs.actual-server}/bin/actual-server";
            Restart = "always";
            RestartSec = 5;
          };

          Install = {
            WantedBy = [ "default.target" ];
          };
        };
      };
    };
in
{
  options.synthesis.desktop.apps.enable =
    lib.mkEnableOption "Desktop GUI applications (Firefox, Nautilus, LibreOffice, WebCord, Pear Desktop, Tor Browser, Actual Server)";

  config = lib.mkIf cfg.enable {
    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: hmApps) hmAccounts
    );
  };
}
