{ lib, pkgs, ... }:
let
  superwhisper = pkgs.callPackage ../../packages/superwhisper.nix { };
  exe = lib.getExe superwhisper;
  extensionUuid = "superwhisper@superwhisper.com";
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

  # Merge with the enabled extensions from dock.nix instead of replacing them.
  dconf.settings."org/gnome/shell".enabled-extensions = lib.mkAfter [
    extensionUuid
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
