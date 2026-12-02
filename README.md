# Clip Watch

Copy a command on your Mac, switch to your Ubuntu VM, and paste too soon, and the old command can still be on the clipboard. Clip Watch shows how long it’s been since this desktop last read new clipboard text. Click the clipboard icon to check what arrived before you paste.

Install Clip Watch on each desktop where you want an indicator. Your VM or remote desktop client handles clipboard sharing. Each indicator works independently.

## Get the source

```sh
git clone https://github.com/RocketApex/clip-watch.git
cd clip-watch
```

Run the installation commands from this directory.

## macOS

You’ll need the Xcode Command Line Tools. Build and open the app with

```sh
./macos/install.sh
```

Copy some text and look for `0s` beside the clipboard icon in the menu bar. To open Clip Watch again later, launch `Clip Watch.app` from the Applications folder in your home directory.

To update, choose **Quit Clip Watch** from its menu, run `git pull --ff-only` in your clone, then run the install script again. To remove it, quit the app and move `~/Applications/Clip Watch.app` to the Trash.

## Ubuntu with GNOME Shell 46

Install the extension for your user.

```sh
extension_dir="$HOME/.local/share/gnome-shell/extensions/clip-watch@rocketapex.com"
mkdir -p "$extension_dir"
cp ubuntu/metadata.json ubuntu/extension.js "$extension_dir/"
```

Save your work, log out of the graphical desktop, and log back in. Then enable the indicator.

```sh
gnome-extensions enable clip-watch@rocketapex.com
```

Copy some text and look for `0s` beside the clipboard icon in the top panel. To update, run `git pull --ff-only` in your clone, repeat the file-copy steps, then log out and back in.

To remove the extension, run

```sh
gnome-extensions disable clip-watch@rocketapex.com
gnome-extensions uninstall clip-watch@rocketapex.com
```

## Try it between machines

Copy `first` in the destination desktop, then copy `second` on the other machine. Switch back and click the clipboard icon before pasting. When the preview shows `second`, paste into an empty terminal prompt and compare. Leave the text unexecuted.

This check passed from macOS to an Ubuntu 24.04.5 LTS guest running GNOME on Wayland in VMware Fusion. The macOS app also built, launched, and passed local clipboard checks. The Ubuntu-to-Mac transfer in Fusion still needs a live check.

## Clipboard privacy

Clip Watch reads the full text when the regular clipboard changes and keeps a short preview in memory. The panel shows elapsed time in seconds, minutes, hours, or days. Opening the menu makes the preview visible to anyone who can see your screen, including during screen sharing. A password or token can fit in that preview.

The current version has no clipboard history, writes no clipboard text to disk, and sends no clipboard text over the network.

## Feedback and license

For bugs or suggestions, [open an issue](https://github.com/RocketApex/clip-watch/issues). Include your operating system, desktop or remote client, and a short example using dummy text. For security concerns, follow the [private reporting instructions](SECURITY.md).

Clip Watch is available under the [MIT License](LICENSE).
