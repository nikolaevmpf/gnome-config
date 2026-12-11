{ pkgs, ... }:
{
  # Codex CLI для терминала и ACP-адаптер для Zed.
  home-manager.users.nikolaev.home.packages = [
    pkgs.codex
    pkgs.codex-acp
  ];
}
