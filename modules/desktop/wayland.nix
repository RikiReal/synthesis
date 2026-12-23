{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.desktop.wayland;
in
{
  options.synthesis.desktop.wayland.enable =
    lib.mkEnableOption "Wayland desktop plumbing (audio, keyring, polkit, udisks2, fonts, plymouth, xkb)";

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
  };
}
