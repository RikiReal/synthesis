# AGENTS.md

NixOS flake (`nixos-unstable`) managing two `x86_64-linux` hosts: `desktop` and `surface` (current machine), with integrated Home Manager for user `rijad`.

## Verification commands

Run from the repo (or active worktree) root. Note that Nix flakes ignore untracked files—stage new files (`git add -N <path>`) before evaluating.

- Eval `surface` (no lockfile changes):
  `nix eval .#nixosConfigurations.surface.config.system.build.toplevel.drvPath --no-write-lock-file`
- Eval `desktop` (eval-only target from this machine):
  `nix eval .#nixosConfigurations.desktop.config.system.build.toplevel.drvPath --no-write-lock-file`
- Flake structure sanity check:
  `nix flake show --no-write-lock-file`
- Primary build gate on this machine (`surface`):
  `sudo nixos-rebuild dry-build --flake .#surface`
  *(Requires interactive `sudo` password; if running non-interactively, report it for the user to run.)*
- Formatter: `nixfmt <file>` (installed in user environment; no flake `formatter` or `checks` output exists yet).

## Architecture & wiring

- `flake.nix`: `mkHost` builds each host from `./hosts/${hostName}/configuration.nix` and passes `specialArgs = { inherit inputs hostName; }`.
- `hosts/<host>/configuration.nix`: explicitly imports NixOS modules from `modules/`, plus `home-manager`, `stylix`, and host-specific `nixos-hardware` modules.
- `modules/`: system-level NixOS modules. `modules/users.nix` hardcodes user `rijad` and wires Home Manager (`useGlobalPkgs = true`, `useUserPackages = true`, `extraSpecialArgs = { inherit inputs; }` — note `hostName` is not in HM `extraSpecialArgs`).
- `home/`: Home Manager entrypoint is `home/users/rijad/home.nix`, importing `home/modules/*` and `home/scripts/*`.

## Conventions & boundaries

- **Option namespace:** New or refactored NixOS modules declare options under `synthesis.<area>.<feature>` and gate config with `lib.mkIf`.
- **Host enablement:** Hosts explicitly set the `synthesis.*` options they need (no shared host profile).
- **Home Manager scope:** Leave `home/` structure out of NixOS module refactors unless explicitly requested.
- **Do not touch unless requested:** `flake.lock`, `hosts/*/hardware-configuration.nix`, unrelated host configs.
- **Git workflow & signing:** Use an isolated git worktree/branch for task work, make atomic commits on the task branch, and squash-merge into `main` only after human review. `home/users/rijad/git.nix` enables SSH commit signing (`commit.gpgsign = true`) via YubiKey (`/home/rijad/.ssh/id_ed25519_sk.pub`), so agents commit on task branches with `git commit --no-gpg-sign` (no separate GitHub account needed) and the human signs the final squash merge into `main` with the YubiKey.
- **Kanban workflow:** Tasks live outside the git repo at `~/.local/share/synthesis-kanban/board.json` (override with `$KANBAN_BOARD` or `--board`; UI via `nix run .#kanban`) with columns `todo`, `in_progress`, `needs_review`, `done`. Before starting a new task, clean up leftover worktrees (`git worktree remove <path>`) and local branches (`git branch -D <branch>`) for any tickets already in `done` (only if the worktree is clean—never force-delete dirty worktrees without asking). When working on a task assigned to `agent`, move it to `in_progress` (record `branch`/`worktree`), and once implementation + validation finish, record `validation` results and move it to `needs_review`. Only the human moves tasks to `done` after review and squash-merge.

## Non-obvious quirks

- **`hyprland` flake input:** Intentionally does *not* set `inputs.nixpkgs.follows = "nixpkgs"` so builds hit the `https://hyprland.cachix.org` cache configured in `modules/windowManager.nix`. Adding `follows` will force building Hyprland from source.
- **Kernel override:** `modules/system.nix` uses `boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_zen` specifically so `surface`'s `nixos-hardware` kernel overrides it cleanly.
- **Hyprland + UWSM:** `modules/windowManager.nix` sets `programs.hyprland.withUWSM = true`, so `home/modules/hyprland/default.nix` intentionally sets `systemd.enable = false` and `configType = "lua"`.
- **NixOS-to-HM coupling:** `home/modules/desktop.nix` reads `osConfig.services.blueman.enable or false` to toggle `services.blueman-applet`.
- **Surface LUKS input:** `modules/surface-luks-kb-fix.nix` defines an order-sensitive `boot.initrd.kernelModules` list needed for keyboard input at LUKS unlock on Surface Laptop 5.
