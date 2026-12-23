{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.hardware.i2c;
in
{
  options.synthesis.hardware.i2c.enable = lib.mkEnableOption "I2C support (e.g. brightness control)";

  config = lib.mkIf cfg.enable {
    hardware.i2c.enable = true;
  };
}
