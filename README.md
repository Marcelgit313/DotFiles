# Copper Dusk dotfiles

Personal CachyOS / Hyprland desktop configuration with a warm charcoal, cream,
and copper-orange palette. Includes Kitty, Fish, and Neovim.

## Contents

All files under `config/` map to `~/.config/`.

- `hypr/`: Lua Hyprland configuration, monitors, keybindings, orange active borders.
- `noctalia/`: desktop shell, bar, widgets, wallpaper-based theme generation.
- `kitty/`: Copper Dusk palette, rounded tabs, 82% background opacity, and CPU/RAM
  pixel meters at the bottom right. Metrics show system-wide usage every 2 seconds.
- `fish/`: minimal Copper Dusk prompt, Git status, command duration and errors.
- `nvim/`: Lua configuration and `lazy-lock.json` for plugin versions.
- `gtk-3.0/`, `gtk-4.0/`, `qt5ct/`, `qt6ct/`, `kdeglobals`, `xsettingsd/`:
  application appearance and generated desktop colors.
- `btop/`, `fastfetch/`: terminal system information tools.
- `uwsm/`, `autostart/`, `systemd/user/`, `mimeapps.list`: session environment,
  startup applications, OpenLinkHub user service, and preferred applications.

## Restore

Review the files and back up your existing configuration first. To compare:

```sh
diff -ru ~/.config/kitty config/kitty
```

Copy only the components you want; these commands replace matching files:

```sh
mkdir -p ~/.config
cp -a config/kitty config/fish config/nvim ~/.config/
```

To restore the complete desktop snapshot after review:

```sh
cp -a config/. ~/.config/
```

Restart Kitty and Fish after restoring. Neovim bootstraps lazy.nvim and installs
plugins on first launch, which needs network access. No packages are installed
by this repository. This is a snapshot, not a symlinked live configuration;
copy subsequent changes into the repository before committing them.

## Requirements and machine-specific settings

This setup comes from CachyOS and expects its Lua-enabled Hyprland configuration
API (`hl.config`, `hl.window_rule`, etc.). It is not a drop-in config for older
Hyprland versions using only `hyprland.conf`.

Main dependencies include Kitty with custom Python tab bars, Fish, Git, Neovim,
Noctalia, FiraCode Nerd Font, adw-gtk3, Bibata-Modern-Ice, and Qt6ct.
Fish also sources `/usr/share/cachyos-fish-config/cachyos-config.fish`; install
that CachyOS package or adapt the source line on another distribution. The
optional Rust environment file expects `~/.cargo/env.fish` from rustup.
Other desktop commands are referenced in `hypr/config/variables.lua`, keybindings,
and startup entries; install those applications as needed.

Review before restoring on another machine:

- `hypr/config/variables.lua` and `monitors.lua`: DP-1 / DP-3 monitor setup.
- `uwsm/env`: NVIDIA graphics environment variables.
- `systemd/user/OpenLinkHub.service`: expects `/home/marcel/OpenLinkHub`;
  omit or adjust this optional service on other machines.
- `qt6ct/qt6ct.conf`: check the color-scheme path on the target machine.
- Noctalia regenerates application theme files from wallpaper colors. The custom
  Kitty and Neovim palette is `kitty/themes/copper-dusk.conf`.
- Wallpaper images and downloaded fonts/themes are not bundled; choose/install
  them separately. Browser profiles, credentials, caches, shell history, session
  restore data, generated Fish variables, and logs are intentionally excluded.

Tokyo Night remains the implementation behind Neovim's Copper Dusk palette.
Its plugin name and lockfile entry are required.
