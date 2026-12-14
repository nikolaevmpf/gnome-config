{ config, pkgs, ... }:
let
  profile = if config.networking.hostName == "nixos" then "vm" else config.networking.hostName;
in
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Дефолт Nix 2.34 всего 1 MiB; маленький буфер ограничивает
    # скорость скачивания путей на быстром канале.
    download-buffer-size = 268435456;
    # Используем стандартный cache.nixos.org и ключ NixOS.
    stalled-download-timeout = 60;
    download-attempts = 3;
    # Дедупликация hard links на лету, а не только при еженедельной оптимизации.
    auto-optimise-store = true;
  };
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "nix-update";
      runtimeInputs = with pkgs; [
        coreutils
        git
        nix
        util-linux
      ];
      text = ''
        if [[ "$EUID" -eq 0 ]]; then
          echo "Запускай nix-update от обычного пользователя, без sudo." >&2
          exit 1
        fi

        mode=apply
        start_dir=$PWD
        case "''${1:-}" in
          "") ;;
          --upgrade) mode=upgrade ;;
          --resume) mode=resume ;;
          --help|-h)
            echo "nix-update [--upgrade | --resume]: GitHub → сборка → применение."
            echo "--upgrade только на nuc готовит flake.lock и собирает все профили без установки."
            echo "--resume запусти из каталога gnome-deps на nuc для повторной проверки без обновления версий."
            exit 0
            ;;
          *) echo "Использование: nix-update [--upgrade | --resume]" >&2; exit 1 ;;
        esac
        if [[ "$#" -gt 1 ]]; then
          echo "Использование: nix-update [--upgrade | --resume]" >&2
          exit 1
        fi

        repo="$HOME/gnome-config"
        if [[ ! -f "$repo/flake.nix" ]] || ! git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
          echo "Не найден репозиторий $repo." >&2
          exit 1
        fi
        exec 9>"$repo/.git/nix-update.lock"
        flock -n 9 || { echo "Обновление уже запущено." >&2; exit 1; }
        cd "$repo"

        if [[ "$(git branch --show-current)" != main ]]; then
          echo "Переключись на ветку main перед обновлением." >&2
          exit 1
        fi
        if [[ -d "$(git rev-parse --git-path rebase-merge)" ]] ||
           [[ -d "$(git rev-parse --git-path rebase-apply)" ]] ||
           [[ -f "$(git rev-parse --git-path MERGE_HEAD)" ]]; then
          echo "Сначала заверши или отмени текущий rebase/merge. Проверь git status." >&2
          exit 1
        fi
        if [[ -n "$(git status --porcelain --untracked-files=normal)" ]]; then
          echo "Есть незакоммиченные или неотслеживаемые файлы. Проверь git status." >&2
          echo "Сохрани или удали их перед обновлением." >&2
          exit 1
        fi

        echo "Получаю изменения из GitHub…"
        git fetch origin refs/heads/main:refs/remotes/origin/main
        if ! git merge-base --is-ancestor HEAD origin/main; then
          echo "В main есть локальные коммиты. Проверь git status и git log origin/main..HEAD." >&2
          exit 1
        fi
        git merge --ff-only origin/main
        git ls-files --error-unmatch flake.lock >/dev/null

        if [[ "$mode" != apply ]]; then
          current_profile="${profile}"
          if [[ "$current_profile" != nuc ]]; then
            echo "Подготовка зависимостей доступна на nuc. Для установки запусти nix-update." >&2
            exit 1
          fi
          if [[ "$mode" == resume ]]; then
            candidate=$start_dir
            if [[ "$candidate" != "$HOME"/gnome-deps.* || ! -f "$candidate/.git" ||
                  "$(git -C "$candidate" rev-parse --path-format=absolute --git-common-dir)" != "$repo/.git" ||
                  "$(git -C "$candidate" rev-parse HEAD)" != "$(git rev-parse HEAD)" ||
                  "$(git -C "$candidate" status --porcelain --untracked-files=all)" != "M  flake.lock" ]] ||
               git -C "$candidate" symbolic-ref -q HEAD >/dev/null; then
              echo "Нужна рабочая копия текущей main с единственным подготовленным изменением flake.lock." >&2
              exit 1
            fi
            cd "$candidate"
          else
            candidate=$(mktemp -d "$HOME/gnome-deps.XXXXXXXX")
            git worktree add --detach "$candidate" HEAD
            echo "Рабочая копия для проверки: $candidate"
            cd "$candidate"
            nix flake update
            if git diff --quiet -- flake.lock; then
              echo "Новых версий нет."
              cd "$repo"
              git worktree remove "$candidate"
              exit 0
            fi
            git add flake.lock
          fi
          nix flake check --no-build --no-update-lock-file
          for host in vm dell nuc zet 02i0132; do
            echo "Собираю профиль $host…"
            nix build --no-link --no-update-lock-file ".#nixosConfigurations.$host.config.system.build.toplevel"
          done
          git diff --cached -- flake.lock
          echo "Сборки успешны. Для публикации после проверки см. README.md. Каталог: $candidate"
          exit 0
        fi

        echo "Применяю профиль ${profile}…"
        /run/wrappers/bin/sudo /run/current-system/sw/bin/nixos-rebuild switch --no-update-lock-file --flake ".#${profile}"
        echo "Обновление завершено."
      '';
    })
  ];
}
