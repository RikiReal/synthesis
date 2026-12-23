{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.wayland;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
in
{
  options.synthesis.desktop.wayland.enable =
    lib.mkEnableOption "Wayland desktop plumbing and shell services (audio, keyring, polkit, udisks2, fonts, plymouth, xkb, swaync, wob, udiskie, playerctld, capture/clipboard tools)";

  config = lib.mkIf cfg.enable {
    # Plymouth (Animated boot screen)
    boot.plymouth = {
      enable = true;
      extraConfig = ''
        ShowDelay=0
      '';
    };

    # Enable "Silent boot"
    boot.consoleLogLevel = 3;
    boot.kernelParams = [
      "quiet"
      "udev.log_level=3"
      "systemd.show_status=auto"
    ];

    # Enable GNOME Keyring for secret storage and credentials manager
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.login.enableGnomeKeyring = true;

    # Enable polkit
    security.polkit.enable = true;

    # Audio
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    # Fonts
    fonts = {
      enableDefaultPackages = true;
    };

    # Hint electron apps to use Wayland
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # Keyboard
    services.xserver.xkb = {
      layout = "at";
      variant = "nodeadkeys";
    };

    # Add automount capabilities for removable media
    services.udisks2.enable = true;

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        # Notification center
        services.swaync = {
          enable = true;
          settings = {
            positionX = "left";
            hide-on-clear = true;
            widgets = [
              "title"
              "dnd"
              "mpris"
              "notifications"
            ];
            widget-config = {
              mpris = {
                autohide = true;
                show-album-art = "when-available";
                loop-carousel = false;
              };
            };
          };
        };

        # Media Player control
        services.playerctld = {
          enable = true;
        };

        # Automount removable media
        services.udiskie = {
          enable = true;
        };

        # Wayland overlay bar (for audio, brightness, etc.)
        services.wob = {
          enable = true;
          settings = {
            "" = {
              timeout = 1000;
              max = 100;
              anchor = "bottom center";
              margin = 200;
            };
          };
        };

        home.packages = with pkgs; [
          # Audio Management
          pwvucontrol # Volume control (GUI)

          # Screen Capture & Wayland Utilities
          grim # Screenshot tool
          slurp # Select area to screenshot
          swappy # Annotate screenshots
          wl-clipboard # Wayland clipboard utilities
          wl-screenrec # Efficient Wayland screen recorder
        ];
      }) hmAccounts
    );
  };
}
