# Sway Share Picker

A centered window and screen chooser for Sway. It replaces the text menu from `xdg-desktop-portal-wlr` in apps like Discord. Click a preview or use the arrow keys, then press **Enter** or click **Share**. **Esc** cancels.

![Share a window dialog showing four example windows with the terminal selected](docs/preview.png)

The picker asks grim for one snapshot per source and keeps it in memory. It can preview windows on other workspaces. If a capture fails, the window stays selectable by name. The portal decides which sources to offer and handles the stream.

## Install on Arch Linux

Use a Sway session with PipeWire and a session manager such as WirePlumber. Window previews require a version of grim with `-T` support. Tested with Sway 1.12, grim 1.5.0 and xdg-desktop-portal-wlr 0.8.4.

```sh
sudo pacman -S --needed sway grim python python-gobject gtk4 gtk4-layer-shell \
  adwaita-icon-theme xdg-desktop-portal xdg-desktop-portal-wlr

gh repo clone pqzrc/sway-share-picker
cd sway-share-picker
./install.sh --check
./install.sh
```

Run the installer as your normal user. It links two files, respects `XDG_CONFIG_HOME` and refuses to overwrite different files. Keep the checkout in place. The installer does not restart services.

Try the picker in Sway without sharing anything:

```sh
~/Scripts/share-picker --preview
```

When no screen share is active, reload the portal configuration:

```sh
systemctl --user restart xdg-desktop-portal-wlr.service
```

## Use with your rice

The repository mirrors the two paths under your home directory:

- `Scripts/share-picker` is the executable. Edit its `CSS` block to match your theme.
- `.config/xdg-desktop-portal-wlr/sway` tells the Sway portal to launch it.

If you use GNU Stow with the standard config location, you can run these commands from the checkout **instead of** the installer:

```sh
stow --no-folding --target="$HOME" --simulate --verbose .
stow --no-folding --target="$HOME" .
```

If your dotfiles already manage the portal config, run `./install.sh --script-only` and merge these settings into the existing `[screencast]` section. A desktop-specific `sway` file takes precedence over the generic `config` file.

```ini
[screencast]
chooser_type=dmenu
chooser_cmd="$HOME/Scripts/share-picker"
```

## Update or remove

Run `git pull --ff-only` to update linked files. If the installer reported an identical copy, that file is still managed by your dotfiles and won't update with this checkout.

Run `./install.sh --uninstall` to remove only links created by this checkout. For Stow, use `stow --no-folding --target="$HOME" --delete .` instead. Undo any manual chooser settings, then restart the portal as above.

## Troubleshooting

If the picker works in preview mode but not in an app, check that your session uses the wlr ScreenCast backend. Apps with their own picker can bypass the portal. For errors, run:

```sh
journalctl --user -u xdg-desktop-portal-wlr.service -n 40 --no-pager
```

## Tests

```sh
python3 install/test-share-picker.py
bash install/test-install.sh
```
