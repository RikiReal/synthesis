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

- `flake.nix`: `mkHost` builds each host from `./hosts/${hostName}/configuration.nix`, passes `specialArgs = { inherit inputs; }`, and sets `synthesis.core.system.hostName = lib.mkDefault hostName`; also exposes `apps.x86_64-linux.kanban`.
- `hosts/<host>/configuration.nix`: imports `./hardware-configuration.nix`, `../../modules`, plus any host-only hardware file (e.g. `hosts/surface/surface.nix`), and explicitly toggles `synthesis.*` options.
- `modules/`: category-organized NixOS modules (`modules/{core,desktop,dev,hardware}/`) aggregated via `modules/default.nix`. `modules/core/users.nix` imports `home-manager` (`useGlobalPkgs = true`, `useUserPackages = true`, `extraSpecialArgs = { inherit inputs; }`); `modules/desktop/stylix.nix` imports `stylix`.
- `users/`: per-user Home Manager configs and personal overrides (e.g. `users/rijad/`, `users/rijad/git.nix`); shared Home Manager boilerplate (`home.*`, `xdg.*`, `programs.home-manager.enable`) is wired automatically via `lib.mkDefault` in `modules/core/users.nix`.
- `scripts/` & `assets/`: custom helper script derivations (`scripts/default.nix`) and static assets (`assets/wallpapers/`, etc.).

## Conventions & boundaries

- **Option namespace & cohesion:** Modules declare options under `synthesis.<area>.<feature>` matching `modules/<area>/`, gate config with `lib.mkIf`, and keep strongly cohesive NixOS + Home Manager config together. Cross-module dependencies must go strictly through `config.synthesis.*` options (never importing peer modules or reaching into internal options).
- **Host enablement:** `synthesis.core.*` modules (`system`, `users`, `terminal`) default to enabled (`default = true`; opt out per host via `enable = false`). `synthesis.desktop.enable = true` enables the desktop stack with sensible `lib.mkDefault true` defaults (`wayland`, `hyprland`, `sddm`, `stylix`, `waybar`, `launcher`, `wlogout`, `apps`, plus `brightness` via `wayland.enable`) that any host can override per sub-module (e.g. `synthesis.desktop.hyprland.enable = false;`), while `synthesis.desktop.gaming` remains explicit opt-in. Hardware (`synthesis.hardware.*`) and dev (`synthesis.dev`) modules are explicitly enabled per host. One-off device hardware (like `hosts/surface/surface.nix`) lives under `hosts/<host>/` rather than as a global option.
- **Do not touch unless requested:** `flake.lock`, `hosts/*/hardware-configuration.nix`, unrelated host configs.
- **Git workflow & signing:** Use an isolated git worktree/branch for task work, make atomic commits on the task branch, and squash-merge into `main` only after human review. `users/rijad/git.nix` enables SSH commit signing (`commit.gpgsign = true`) via YubiKey (`/home/rijad/.ssh/id_ed25519_sk.pub`), so agents commit on task branches with `git commit --no-gpg-sign` (no separate GitHub account needed) and the human signs the final squash merge into `main` with the YubiKey.
- **Kanban workflow:** Tasks live outside the git repo at `~/.local/share/synthesis-kanban/board.json` (override with `$KANBAN_BOARD` or `--board`; UI via `nix run .#kanban`) with columns `todo`, `in_progress`, `needs_review`, `done`. Before starting a new task, clean up leftover worktrees (`git worktree remove <path>`) and local branches (`git branch -D <branch>`) for any tickets already in `done` (only if the worktree is clean—never force-delete dirty worktrees without asking). When working on a task assigned to `agent`, move it to `in_progress` (record `branch`/`worktree`), and once implementation + validation finish, record `validation` results and move it to `needs_review`. Only the human moves tasks to `done` after review and squash-merge.

## Non-obvious quirks

- **`hyprland` flake input:** Intentionally does *not* set `inputs.nixpkgs.follows = "nixpkgs"` so builds hit the `https://hyprland.cachix.org` cache configured in `modules/desktop/hyprland/default.nix`. Adding `follows` will force building Hyprland from source.
- **Kernel override:** `modules/core/system.nix` uses `boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_zen` specifically so `surface`'s `nixos-hardware` kernel overrides it cleanly.
- **Hyprland + UWSM:** `modules/desktop/hyprland/default.nix` sets `programs.hyprland.withUWSM = true`, so `modules/desktop/hyprland/home/default.nix` intentionally sets `systemd.enable = false` and `configType = "lua"`.
- **Surface LUKS input:** `hosts/surface/surface.nix` defines an order-sensitive `boot.initrd.kernelModules` list needed for keyboard input at LUKS unlock on Surface Laptop 5.
