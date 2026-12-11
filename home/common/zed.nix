{ pkgs, ... }:
{
  # Codex через ACP; адаптер устанавливается ролью development.
  programs.zed-editor = {
    enable = true;

    # Zed не скачивает LSP-бинарники сам, если они есть в extraPackages.
    extensions = [
      "nix"
      "toml"
    ];

    userSettings = {
      agent_servers."Codex" = {
        type = "custom";
        command = "${pkgs.codex-acp}/bin/codex-acp";
        args = [ ];
        env = { };
      };

      auto_install_extensions = true;
      auto_update = false;

      terminal = {
        shell = "system";
        working_directory = "current_project_directory";
      };

      lsp.nix.binary.path_lookup = true;
    };
  };
}
