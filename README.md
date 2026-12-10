# NixOS Configuration

This repository contains my personal NixOS configuration files, organized to support multiple hosts and modular components. It uses the Nix flakes system for reproducibility and ease of management.

## Usage

### Cloning the Repository

Clone the repository into your NixOS configuration directory (e.g., `PATH_TO_YOUR_NIXOS_CONF/`). Note that because this configuration is flake-based, you can put your configuration anywhere you like:

```bash
git clone https://github.com/L0L1P0P1/L0L1-N1X0S.git PATH_TO_YOUR_NIXOS_CONF/
```

### Applying the Configuration

To apply a specific host configuration using Nix flakes:

```bash
nixos-rebuild switch --flake PATH_TO_YOUR_NIXOS_CONF#<hostname>
```

Replace `<hostname>` with the name of the desired host (e.g., `poolad` or `sitka`).

### Updating the System

To update flake inputs and apply the latest changes:

```bash
nix flake update
nixos-rebuild switch --flake /etc/nixos#<hostname>
```

## Contributing

If you'd like to contribute or suggest improvements, feel free to submit a pull request or open an issue. All contributions are welcome!

## License

This configuration repository is distributed under the [MIT License](LICENSE). Feel free to use and adapt it for your own purposes.

---

### Notes

- **Backups**: Ensure regular backups of critical configuration files.
- **Testing Changes**: Use Git branches for experimenting with new configurations to avoid breaking your system.

### TODO
- [ ] configure your sioyek abit
- [ ] fix screen timeout and screenlock time
- [ ] More fzf integration (git diffs, ripgrep, ...)
- [ ] split some of the nixvim configuration for better code structure
- [ ] xdg/mime `home-manager` configuration and add custom `.desktop` apps to `home-manager`
- [ ] Create a widget to show the current brightness for Qtile Bar
- [ ] fix suspend for sitka

#### Flake & Module Architecture
* [ ] **Extract shared host configuration into a common module** — Move duplicated users, zsh, locale, and nix settings from `poolad` and `sitka` into `modules/common.nix`.
* [ ] **Add a `mkHost` helper function in `flake.nix`** — Consolidate the two near-identical `nixosSystem` blocks.
* [ ] **Define `pkgsUnstable` once** — Move `pkgsUnstable` to an overlay (`pkgs.unstable`) or `specialArgs` instead of evaluating it three times.
* [ ] **Pin Home Manager to `release-26.11`** — Align `home-manager` with your stable `nixpkgs` channel to prevent option breakages on `nix flake update`.
* [ ] **Replace hardcoded `/home/L0L1P0P` paths** — Use `config.users.users.<name>.home` or a shared username argument across the ~8 modules (`nixd`, `proxychains`, etc.).
* [ ] **Normalize module naming and defaults** — Standardize mixed camelCase/kebab-case filenames (e.g., `libreOffice.nix`, `photoPrism.nix`) and set `nixvim.molten-notebook` default to `false`.

#### HiDPI & Theming
* [ ] **Unify HiDPI scaling behind a per-host `display.scale` option** — Set global `Xft.dpi` (180–192), cursor size (48), `GDK_SCALE=2` / `GDK_DPI_SCALE=0.5`, and `QT_AUTO_SCREEN_SCALE_FACTOR=1` (or output scale on Wayland), then remove manual overrides in `rofi`, `qtile`, and `ghostty`.
* [ ] **Migrate manual Gruvbox theming to Stylix (`26.11` branch)** — Unify colors, fonts, and cursor across terminals, `tmux`, `fzf`, `rofi`, GTK, Kvantum, and SDDM; disable individual targets like `nixvim` where custom themes are preferred.

#### Nix Tooling & Secrets
* [ ] **Enable `nh` for rebuilds and garbage collection** — Replace `sudo nixos-rebuild` with `nh os switch` for `nvd` diffs and user-level `~/.cache/nix` builds.
* [ ] **Configure automatic Nix store cleanup** — Enable `nix.gc.automatic = true` and `nix.optimise.automatic = true`.
* [ ] **Add `nix-index-database` and `comma`** — Enable running one-off tools with `, <tool>` and get package suggestions on `command-not-found`.
* [ ] **Set up `sops-nix` or `agenix` for declarative secrets** — Bring out-of-repo proxy configs, `.env` files, and keys into the flake.

#### Services & Music Sync
* [ ] **Set up Syncthing and Navidrome for the 90 GB music library** — Sync the full library and relative `.m3u` playlists between `sitka` and `poolad` via Syncthing, and serve Navidrome to your phone.
