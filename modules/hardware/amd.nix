{
  config,
  lib,
  ...
}:

let
  cfg = config.synthesis.hardware.amd;
in
{
  options.synthesis.hardware.amd.enable = lib.mkEnableOption "AMD CPU and GPU hardware support";

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    hardware.amdgpu = {
      initrd.enable = true;
    };

    hardware.cpu.amd = {
      updateMicrocode = true;
    };
  };
}
