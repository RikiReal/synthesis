{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.hardware.bluetooth;
  hmAccounts = lib.filterAttrs (
    _: u: u.enable && u.homeManager.enable
  ) config.synthesis.core.users.accounts;
in
{
  options.synthesis.hardware.bluetooth.enable = lib.mkEnableOption "Bluetooth support";

  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    services.blueman.enable = true;

    home-manager.users =
      lib.mkIf (config.synthesis.core.users.enable && config.synthesis.desktop.wayland.enable)
        (
          lib.mapAttrs (_: _: {
            services.blueman-applet.enable = true;
          }) hmAccounts
        );
  };
}
