{ lib, pkgs, ... }:
let
  superwhisper = pkgs.callPackage ../../packages/superwhisper.nix { };
  exe = lib.getExe superwhisper;
  extensionUuid = "superwhisper@superwhisper.com";
  hideIndicatorUuid = "hide-input-sharing-indicator@gnome-config.local";
in
{
  home.packages = [ superwhisper ];
  fonts.fontconfig.enable = lib.mkDefault true;

  # GNOME did not discover the extension through the Nix profile on 02i0132.
  # Manage the same user extension location used in the successful manual test.
  xdg.dataFile."gnome-shell/extensions/${extensionUuid}" = {
    source = "${superwhisper}/share/gnome-shell/extensions/${extensionUuid}";
    # Replace the legacy manual extension link during declarative activation.
    force = true;
  };


  # Hide GNOME's sharing indicator globally, including other remote-input or
  # screen-sharing sessions. This does not revoke the application's access.
  # The actor path was manually verified on GNOME Shell 51.1 on 02i0132.
  xdg.dataFile."gnome-shell/extensions/${hideIndicatorUuid}/metadata.json".text =
    builtins.toJSON {
      uuid = hideIndicatorUuid;
      name = "Hide Input Sharing Indicator";
      description = "Hide the GNOME sharing indicator while keeping automatic dictation paste.";
      shell-version = [ "51" ];
      version = 1;
    };

  xdg.dataFile."gnome-shell/extensions/${hideIndicatorUuid}/extension.js".text = ''
    import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
    import * as Main from 'resource:///org/gnome/shell/ui/main.js';

    export default class HideInputSharingIndicator extends Extension {
        enable() {
            this._startupId = 0;
            if (Main.layoutManager._startingUp) {
                this._startupId = Main.layoutManager.connect('startup-complete', () => {
                    Main.layoutManager.disconnect(this._startupId);
                    this._startupId = 0;
                    this._hide();
                });
            } else {
                this._hide();
            }
        }

        _hide() {
            this._indicator = Main.panel.statusArea.screenSharing?.get_parent();
            this._indicator?.hide();
        }

        disable() {
            if (this._startupId) {
                Main.layoutManager.disconnect(this._startupId);
                this._startupId = 0;
            }
            this._indicator?.show();
            this._indicator = null;
        }
    }
  '';

  # Merge with the enabled extensions from dock.nix instead of replacing them.
  dconf.settings."org/gnome/shell".enabled-extensions = lib.mkAfter [
    extensionUuid
    hideIndicatorUuid
  ];

  # Keep downloaded models, microphone, shortcuts and processing preferences
  # in the application's writable XDG directories.
  systemd.user.services.superwhisper = {
    Unit = {
      Description = "Superwhisper dictation";
      After = [
        "graphical-session.target"
        "pipewire.service"
        "wireplumber.service"
        "pipewire-pulse.socket"
        "pipewire-pulse.service"
        "xdg-desktop-portal.service"
      ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${exe} daemon";
      ExecStopPost = [
        "${exe} playback-restore"
        "${exe} desktop-release"
      ];
      Restart = "on-failure";
      RestartSec = 2;
      KillMode = "control-group";
      TimeoutStopSec = 15;
      UMask = "0077";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
