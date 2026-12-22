{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.hardware.intel;
in
{
  options.synthesis.hardware.intel.enable =
    lib.mkEnableOption "Intel graphics and hardware acceleration";

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-media-driver
        intel-vaapi-driver
      ];
    };
  };
}
