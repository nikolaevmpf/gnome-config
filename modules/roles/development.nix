{ pkgs, ... }:
{
  # Codex ACP 0.13.0 compiles four Bubblewrap C files from Codex 0.128.0.
  # Newer Bubblewrap sources require additional files and fail to link.
  nixpkgs.overlays = [
    (_final: prev: {
      codex-acp = prev.codex-acp.overrideAttrs (old: {
        env = (old.env or { }) // {
          CODEX_BWRAP_SOURCE_DIR = "${prev.fetchFromGitHub {
            owner = "openai";
            repo = "codex";
            rev = "e4310be51f617f5e60382038fa9cbf53a2429ca4";
            hash = "sha256-v2W0eslPOPHxHX76+bnkE/f4y+MnQuopeOoAC5X16TA=";
          }}/codex-rs/vendor/bubblewrap";
        };
      });
    })
  ];

  # Codex CLI для терминала и ACP-адаптер для Zed.
  home-manager.users.nikolaev.home.packages = [
    pkgs.codex
    pkgs.codex-acp
  ];
}
