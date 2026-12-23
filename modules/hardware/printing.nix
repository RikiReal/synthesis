{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.hardware.printing;
in
{
  options.synthesis.hardware.printing.enable = lib.mkEnableOption "CUPS printing support";

  config = lib.mkIf cfg.enable {
    services.printing.enable = true;
  };
}
