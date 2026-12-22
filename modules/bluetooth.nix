{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.hardware.bluetooth;
in
{
  options.synthesis.hardware.bluetooth.enable = lib.mkEnableOption "Bluetooth support";

  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    services.blueman.enable = true;
  };
}
