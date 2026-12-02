# clip-watch

## Ubuntu 24.04 with GNOME Shell 46

Clip Watch monitors the regular clipboard in your GNOME session. The panel
icon briefly changes to a check mark when the extension reads text after a
clipboard change. The panel shows elapsed seconds since that successful read (for
example, `0s` or `12s`). The count clears while the next item is being read. Click it to see a short preview. Only the current preview
is held in memory. Other applications can also change the clipboard.

Run these commands from the repository root in the Ubuntu guest:

```sh
extension_dir="$HOME/.local/share/gnome-shell/extensions/clip-watch@rocketapex.com"
mkdir -p "$extension_dir"
cp ubuntu/metadata.json ubuntu/extension.js "$extension_dir/"
```

Save your work, log out of the Ubuntu desktop, and log back in. Then run:

```sh
gnome-extensions enable clip-watch@rocketapex.com
```

### Check clipboard sharing in Fusion

1. Copy `first` in Ubuntu.
2. Copy `second` on the Mac and switch to Ubuntu.
3. Before pasting, look for the check mark and click the icon to inspect the preview.
4. If the preview reads `second`, paste into an empty terminal prompt and compare.
   Leave the command unexecuted.

The check mark confirms a local read. The preview lets you identify which text
the guest received. Clipboard sharing must already work in your VM or remote
desktop client. To turn off the indicator, run
`gnome-extensions disable clip-watch@rocketapex.com`.

## macOS menu bar

On a Mac with the Xcode Command Line Tools, run `./macos/install.sh` from
the repository root. This builds and opens `~/Applications/Clip Watch.app`.
Quit the running app from its menu before installing an update.

Copy text after launch. The menu bar shows a check mark and the age in seconds
when Clip Watch reads the new text. Click to preview the first 80 characters.
To test Ubuntu → Mac, copy a distinct string in Ubuntu, switch to the Mac,
and compare the preview with your first paste. Remote clipboard sharing must
already be enabled. Clip Watch keeps the current preview in memory.
