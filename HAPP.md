# Happ on 02i0132, nuc and dell

The host modules for 02i0132, nuc and dell enable this module. Other hosts are unchanged.
Happ 4.2.1 is downloaded from the official Happ-proxy/happ-desktop release.
The x86_64 Debian archive SHA-256 is
bc8bc0bd61f8fd96e5c58117ced85cdb0adc3c28a703e7965ecdff108954ae75,
matching the digest in the official GitHub release metadata.

Packaging and module adapted from MrShitFox/happ-nixos at e9a06becb9c7e34fdde6f982db22786d177afe8f
under GPL-3.0 (copy in packages/happ/LICENSE). Happ binaries are proprietary.
Local changes: package path, unfree metadata, and refusal to replace an
unmanaged /opt/happ directory or symlink.

Apply with nix-update on each of 02i0132, nuc and dell. Launch Happ from GNOME or run happ as the
normal user. Import a subscription or server profile in the GUI; no credentials
or automatic VPN connection are stored in this repository. Do not run Happ
alongside another active VPN while testing routing.

The happd system service runs as root for TUN support. The module creates a
root-owned runtime copy under /opt/happ, links the D-Bus machine-id location
for HWID compatibility, loads tun, uses loose reverse-path filtering and trusts
the configured TUN interface (tun0 by default). The firewall stays enabled.
If Happ uses a different interface name, set services.happ.tunInterface to it.
The daemon is not sandboxed, matching the community integration's namespace
compatibility requirements.

Verify after activation:
```sh
systemctl status happd --no-pager
happ
```
Test GUI launch, subscription import, TUN connection, DNS resolution and
normal networking after disconnecting. Troubleshoot with:
```sh
journalctl -u happd -b -n 80 --no-pager
```
On rendering trouble, services.happ.forceXwayland and
services.happ.forceSoftwareRendering are available; neither is forced initially.

Validation: official archive digest compared to the packaging hash; host
scope and module references reviewed. No Nix executable is available in the
editing environment, so Nix evaluation/build and a real VPN connection are
not yet tested. Existing nixpkgs and Home Manager locks are unchanged.
