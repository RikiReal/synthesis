{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.synthesis.core.users;
  enabledAccounts = lib.filterAttrs (_: u: u.enable) cfg.accounts;
  hmAccounts = lib.filterAttrs (_: u: u.homeManager.enable) enabledAccounts;

  # Non-wrapping Home Manager module type: unlike `lib.types.deferredModule`,
  # this does not wrap entries in extra `{ imports = [ ... ]; }` layers,
  # preserving exact module graph depth when merged into `home-manager.users`.
  hmModuleType = lib.mkOptionType {
    name = "homeManagerModule";
    description = "Home Manager module";
    descriptionClass = "noun";
    check = x: builtins.isAttrs x || builtins.isFunction x || lib.types.path.check x;
    merge = lib.mergeOneOption;
  };

  accountModule = lib.types.submodule (
    { name, ... }:
    {
      options = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether to enable this user account.";
        };

        description = lib.mkOption {
          type = lib.types.str;
          default = name;
          description = "Human-readable description for the user account.";
        };

        isNormalUser = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether the account is a normal user.";
        };

        shell = lib.mkOption {
          type = lib.types.package;
          default = pkgs.fish;
          description = "Default login shell package for the user.";
        };

        extraGroups = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Supplementary groups for the user account.";
        };

        homeManager = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Whether to manage this user with Home Manager.";
          };

          imports = lib.mkOption {
            type = lib.types.listOf hmModuleType;
            default = [ ];
            description = "Home Manager modules imported for this user.";
          };
        };
      };
    }
  );
in
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  options.synthesis.core.users = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable user accounts and Home Manager wiring.";
    };

    accounts = lib.mkOption {
      type = lib.types.attrsOf accountModule;
      default = { };
      description = "Declarative per-user account and Home Manager configuration.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Explicitly enable fish shell to add vendor fish completions (NixOS Wiki)
    programs.fish.enable = lib.mkIf (lib.any (u: (u.shell.pname or "") == "fish") (
      lib.attrValues enabledAccounts
    )) true;

    users.users = lib.mapAttrs (_name: userCfg: {
      inherit (userCfg)
        isNormalUser
        description
        extraGroups
        shell
        ;
    }) enabledAccounts;

    # Home Manager wiring for enabled accounts.
    home-manager = lib.mkIf (hmAccounts != { }) {
      extraSpecialArgs = { inherit inputs; };
      useGlobalPkgs = true;
      useUserPackages = true;
      users = lib.mapAttrs (_name: userCfg: lib.mkMerge userCfg.homeManager.imports) hmAccounts;
    };
  };
}
