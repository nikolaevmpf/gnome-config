# Superwhisper on nuc and 02i0132

Only home/hosts/nuc.nix and home/hosts/02i0132.nix import the shared module.
The package uses upstream Nix packaging at commit ec53be59275d34fabbf76915006acbc7bd68b90c,
release 1.5.0, with upstream archive SHA-256 hashes and the repository's locked nixpkgs.
No dependency lock update is required. The built-in updater is disabled by the wrapper.

Home Manager installs the launcher, fonts, a graphical-session user service, and
the GNOME extension in the user's extensions directory. The enabled extension list
merges with Dash to Dock. Existing microphone, model, language and processing
preferences remain writable and are not overwritten. On a new machine choose
the desired processing mode in Settings and download offline models if needed.
Model downloads and GNOME input-control permission are interactive first-run steps.

## Apply

Stop any manually launched Superwhisper daemon with Ctrl+C before activation.
Pull main and build the appropriate host:
```sh
git pull --ff-only origin main
sudo nixos-rebuild switch --flake "path:$HOME/gnome-config#02i0132"
# On nuc use #nuc instead.
```
The existing Home Manager backupCommand preserves a conflicting manually created
extension link before replacing it. Log out of GNOME and back in to load the extension.

## Verify after login

```sh
systemctl --user status superwhisper --no-pager
superwhisper doctor
```
If the service was not started during activation:
```sh
systemctl --user start superwhisper
```
Do not start another manual daemon alongside the service.
Test F9 dictation and insertion in Firefox and Ghostty. Ghostty's shared config
includes Ctrl+V paste and layout-independent clipboard bindings.

A previous temporary nix profile installation can be removed after verification:
inspect `nix profile list` and remove only its Superwhisper entry by the shown name.
Do not use uninstall.sh for this declaratively managed installation.

## Validation

The release was manually exercised on 02i0132 before integration, including local
Parakeet/Vulkan recognition and text insertion with the Ghostty Ctrl+V binding.
The declarative package is rebuilt against this repository's locked nixpkgs.
A full Nix evaluation/build and a login test are still required on the target hosts;
the editing environment did not have Nix installed.
