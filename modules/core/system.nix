###
# Essential system configuration, common to all machines
###

{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.synthesis.core.system;
in
{
  options.synthesis.core.system = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable Core Synthesis NixOS system configuration.";
    };

    hostName = lib.mkOption {
      type = lib.types.str;
      description = "Hostname for this machine.";
    };

    kernelPackages = lib.mkOption {
      type = lib.types.nullOr lib.types.raw;
      default = pkgs.linuxPackages_zen;
      defaultText = lib.literalExpression "pkgs.linuxPackages_zen";
      description = "Kernel package set to use (defaults to Zen; set to null to defer to NixOS/hardware defaults).";
    };
  };

  config = lib.mkIf cfg.enable {
    # Nix
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Allow unfree packages globally
    nixpkgs.config.allowUnfree = true;

    # Automatic garbage collection of old Nix store paths
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

    # Automatically detects files with the same content and deduplicates them
    nix.settings.auto-optimise-store = true;

    # Bootloader
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Use kernel optimized for responsiveness by default (overridable per host or hardware module)
    boot.kernelPackages = lib.mkIf (cfg.kernelPackages != null) (lib.mkDefault cfg.kernelPackages);

    # Enable non-free firmware (e.g. for AMD CPU microcode updates)
    hardware.enableRedistributableFirmware = true;

    # Networking
    networking.hostName = cfg.hostName;
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
    networking.networkmanager.enable = true;

    # Essential packages
    environment.systemPackages = with pkgs; [
      vim
      git
      fish
      wget
      curl
      btop
    ];

    # Timezone and locale
    time.timeZone = "Europe/Vienna";
    i18n.defaultLocale = "en_GB.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "de_AT.UTF-8";
      LC_IDENTIFICATION = "de_AT.UTF-8";
      LC_MEASUREMENT = "de_AT.UTF-8";
      LC_MONETARY = "de_AT.UTF-8";
      LC_NAME = "de_AT.UTF-8";
      LC_NUMERIC = "de_AT.UTF-8";
      LC_PAPER = "de_AT.UTF-8";
      LC_TELEPHONE = "de_AT.UTF-8";
      LC_TIME = "de_AT.UTF-8";
    };
  };
}
