/*
  @menu
  displayname = "Development";
  icon = "applications-development-symbolic";
  order = 10;
  description = "VSCodium, language servers, coding agents, and project scaffolding";
  category = "Patches";
  systems = [ "all" ];
*/

{ self, inputs, ... }:

{
  flake.modules.nixos.patch-development =
    { config, lib, ... }:
    {
      options = {
        ojuny.patch.development.enable = lib.mkEnableOption "the development patch";
      };

      imports = [ self.modules.nixos.development-backend ];

      config = {
        # @option widget = "switch"; label = "Development patch"; group = "Patches"; description = "Install VSCodium, the selected language servers, optional coding agents, and project tooling.";
        ojuny.patch.development.enable = false;

        home-manager.sharedModules = lib.mkIf (
          config.ojuny.patch.development.enable && (config.ojuny.patches or true)
        ) [ self.modules.homeManager.development-backend ];
      };
    };

  flake.modules.nixos.development-backend =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.ojuny.patch.development;
      active = cfg.enable && (config.ojuny.patches or true);

      languageNames = [
        "nix"
        "python"
        "rust"
        "c"
        "cpp"
        "go"
        "typescript"
        "lua"
        "bash"
        "yaml"
        "json"
        "markdown"
      ];

      defaultLanguages = [
        "nix"
        "python"
        "rust"
        "c"
        "cpp"
        "bash"
      ];

      languageEnabled = name: cfg.languages.${name}.enable or false;
      enabledLanguages = builtins.filter languageEnabled languageNames;

      projectsAgent =
        cfg.projects.enable
        && cfg.defaultAgent != "none"
        && (lib.attrByPath [ cfg.defaultAgent "enable" ] false cfg.agents);

      searchRootNeedsEnv = lib.hasInfix "$OJUNY_REPO_PATH" cfg.projects.searchRoot;

      languagePackages = {
        nix = with pkgs; [
          nixd
          nixfmt
          statix
          deadnix
        ];
        python = with pkgs; [
          pyright
          ruff
          black
        ];
        rust = with pkgs; [
          rust-analyzer
          rustfmt
        ];
        c = with pkgs; [
          clang-tools
          cmake
          gdb
        ];
        cpp = with pkgs; [
          clang-tools
          cmake
          gdb
        ];
        go = with pkgs; [
          gopls
          golangci-lint
        ];
        typescript = with pkgs; [
          typescript-language-server
          prettier
          eslint
        ];
        lua = with pkgs; [ lua-language-server ];
        bash = with pkgs; [
          bash-language-server
          shellcheck
          shfmt
        ];
        yaml = with pkgs; [ yaml-language-server ];
        json = with pkgs; [ vscode-json-languageserver ];
        markdown = with pkgs; [ marksman ];
      };

      lspPackages = lib.unique (lib.concatMap (name: languagePackages.${name}) enabledLanguages);

      usageEnabled = cfg.usage.enable;

      scaffoldPackages = {
        python = [
          "python3"
          "pyright"
          "ruff"
          "black"
        ];
        rust = [
          "rustc"
          "cargo"
          "rust-analyzer"
          "rustfmt"
        ];
        go = [
          "go"
          "gopls"
          "golangci-lint"
        ];
        typescript = [
          "nodejs"
          "typescript-language-server"
          "prettier"
          "eslint"
        ];
        c = [
          "gcc"
          "gnumake"
          "cmake"
          "gdb"
          "clang-tools"
        ];
        cpp = [
          "gcc"
          "gnumake"
          "cmake"
          "gdb"
          "clang-tools"
        ];
        nix = [
          "nixd"
          "nixfmt"
          "statix"
          "deadnix"
        ];
        lua = [
          "lua"
          "lua-language-server"
        ];
        bash = [
          "bashInteractive"
          "bash-language-server"
          "shellcheck"
          "shfmt"
        ];
      };

      templateLanguageMap = {
        the-nix-way = {
          bash = "shell";
          c = "c-cpp";
          cpp = "c-cpp";
          go = "go";
          nix = "nix";
          python = "python";
          rust = "rust";
        };
        NixOS = {
          bash = "bash-hello";
          c = "c-hello";
          go = "go-hello";
          python = "python";
          rust = "rust";
          typescript = "typescript";
        };
      };

      sortedTemplateRepos = lib.sort (a: b: a.priority < b.priority) cfg.scaffold.templateRepos;

      scaffoldCase = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: packages:
          let
            templates = lib.concatMap (
              repo:
              let
                template = templateLanguageMap.${repo.name}.${name} or null;
              in
              lib.optional (template != null) "${repo.name}|${repo.url}|${template}"
            ) sortedTemplateRepos;
          in
          ''
            ${name})
              packages="${lib.concatStringsSep " " packages}"
              templates=${lib.escapeShellArg (lib.concatStringsSep "\n" templates)}
              ;;
          ''
        ) scaffoldPackages
      );

      projects = pkgs.writeShellScriptBin "projects" ''
        export PATH=${
          lib.makeBinPath (
            with pkgs;
            [
              findutils
              coreutils
              git
              gnugrep
              inotify-tools
              jq
              util-linux
              xdg-utils
            ]
          )
        }:"$PATH"

        CACHE_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/ojuny"
        MAX_SCAN_AGE=3600

        if [ ${lib.boolToString searchRootNeedsEnv} = true ]; then
          : "''${OJUNY_REPO_PATH:?projects: OJUNY_REPO_PATH is not set}"
        fi

        MODE="menu"
        FORCE=0
        if [ "''${1:-}" = "--refresh" ]; then
          MODE="refresh"
          [ "''${2:-}" = "--force" ] && FORCE=1
          DIR="${cfg.projects.searchRoot}"
        elif [ "''${1:-}" = "--watch" ]; then
          MODE="watch"
          DIR="${cfg.projects.searchRoot}"
        else
          if ! command -v dms >/dev/null 2>&1; then
            echo "projects: dms is required for the project picker; install DankMaterialShell or use ojuny-devshell-new for a project shell" >&2
            exit 1
          fi
          DIR="''${1:-${cfg.projects.searchRoot}}"
        fi

        RESOLVED_DIR="$(readlink -m "$DIR" 2>/dev/null)" || {
          echo "projects: search root not found: $DIR" >&2
          exit 1
        }
        DIR="$RESOLVED_DIR"

        DEFAULT_DIR="$(readlink -m "${cfg.projects.searchRoot}" 2>/dev/null)"
        if [ "$DIR" = "$DEFAULT_DIR" ]; then
          CACHE_BASE="projects"
        else
          CACHE_BASE="projects-$(printf '%s' "$DIR" | cksum | cut -d' ' -f1)"
        fi
        ACTIVE_FILE="$CACHE_DIR/$CACHE_BASE"
        PENDING_FILE="$CACHE_DIR/$CACHE_BASE.new"
        PENDING_TMP="$CACHE_DIR/$CACHE_BASE.new.tmp"

        scan_repos() {
          find "$DIR" -maxdepth 5 -name .git -type d -prune -printf '%h\n' 2>/dev/null | sort -u | xargs -r -d '\n' readlink -f | sort -u
        }

        row_for_repo() {
          local repo="$1" branch subject display
          branch=$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null) || branch="no-git"
          subject=$(git -C "$repo" log -1 --format='%h %s' 2>/dev/null | cut -c1-72) || subject=""
          [ -n "$subject" ] || subject="no commits"
          display="''${repo#"$DIR"/}"
          [ "$display" != "$repo" ] || display="$(basename "$repo")"
          printf '%s\0display\x1f%s  [%s]  %s\n' "$repo" "$display" "$branch" "$subject"
        }

        latest_list() {
          if [ -f "$PENDING_FILE" ]; then
            printf '%s\n' "$PENDING_FILE"
          else
            printf '%s\n' "$ACTIVE_FILE"
          fi
        }

        needs_scan() {
          local latest
          latest="$(latest_list)"
          [ -f "$latest" ] || return 0
          if [ -s "$latest" ] && ! grep -aq $'display\x1f' "$latest"; then
            return 0
          fi
          if [ -n "$(find "$DIR" -maxdepth 2 -newer "$latest" -print -quit 2>/dev/null)" ]; then
            return 0
          fi
          now="$(date +%s)"
          scanned="$(stat -c %Y "$latest" 2>/dev/null || printf 0)"
          [ $((now - scanned)) -ge "$MAX_SCAN_AGE" ]
        }

        generate_pending() {
          mkdir -p "$CACHE_DIR"
          local repo
          if scan_repos > "$PENDING_TMP.paths" 2>/dev/null; then
            while IFS= read -r repo; do
              [ -n "$repo" ] || continue
              row_for_repo "$repo"
            done < "$PENDING_TMP.paths" > "$PENDING_TMP"
            rm -f "$PENDING_TMP.paths"
            mv "$PENDING_TMP" "$PENDING_FILE"
          else
            rm -f "$PENDING_TMP" "$PENDING_TMP.paths"
            return 1
          fi
        }

        publish_pending() {
          [ -f "$PENDING_FILE" ] || return 0
          mv -f "$PENDING_FILE" "$ACTIVE_FILE"
        }

        refresh_cache() {
          local force="''${1:-0}"
          mkdir -p "$CACHE_DIR"
          (
            if [ "$force" = 1 ]; then
              flock -w 60 9 || exit 0
            else
              flock -n 9 || exit 0
            fi
            if [ "$force" = 0 ]; then
              needs_scan || exit 0
            fi
            generate_pending
          ) 9>"$CACHE_DIR/projects.lock"
        }

        if [ "$MODE" = "refresh" ]; then
          refresh_cache "$FORCE"
          exit 0
        fi

        if [ "$MODE" = "watch" ]; then
          while true; do
            mapfile -t watch_dirs < <(find "$DIR" -maxdepth 2 -type d ! -name .git 2>/dev/null)
            if [ "''${#watch_dirs[@]}" -eq 0 ]; then
              sleep 5
              continue
            fi
            events="$(inotifywait -q -e create,delete,moved_to,moved_from --format '%e|%w|%f' "''${watch_dirs[@]}" 2>/dev/null)" || {
              sleep 1
              continue
            }
            relevant=0
            while IFS='|' read -r flags watchdir name; do
              [ -n "$flags" ] || continue
              case "$flags" in
                *ISDIR*) ;;
                *) [ "$name" = ".git" ] || continue ;;
              esac
              watchdir="''${watchdir%/}"
              if [ "$name" != ".git" ] && [ -d "$watchdir/.git" ]; then
                continue
              fi
              relevant=1
              break
            done <<< "$events"
            if [ "$relevant" = 1 ]; then
              sleep 1
              refresh_cache 1
            fi
          done
        fi

        publish_pending || true

        if [ ! -f "$ACTIVE_FILE" ]; then
          ( refresh_cache >/dev/null 2>&1 & ) || true
          printf '%s\n' "Building project list, retry in a moment" \
            | dms dmenu --prompt "Project" --lines 1 --no-custom >/dev/null
          exit 0
        fi

        if [ ! -s "$ACTIVE_FILE" ]; then
          printf '%s\n' "No git repositories under $DIR" \
            | dms dmenu --prompt "Project" --lines 1 --no-custom >/dev/null
          exit 0
        fi

        ITEMS_DIR="$(mktemp -d "''${TMPDIR:-/tmp}/ojuny-projects.XXXXXX")"
        trap 'rm -rf "$ITEMS_DIR"' EXIT

        pick() {
          local attempt rc
          for attempt in 1 2 3 4 5; do
            sleep 0.2
            "$@"
            rc=$?
            if [ "$rc" = 0 ] || [ "$rc" = 1 ]; then
              return "$rc"
            fi
          done
          return 2
        }

        if [ -n "''${2:-}" ]; then
          SELECTED=$(tr '\0' '\n' < "$ACTIVE_FILE" | grep -E -- "$2" | grep '^/' | head -n 1)
        else
          SELECTED=$(pick dms dmenu --input "$ACTIVE_FILE" --prompt "Project" --lines 12 --format s)
        fi

        if [ -z "$SELECTED" ]; then
          exit 0
        fi

        editor=${lib.escapeShellArg cfg.projects.editorCommand}
        terminal=${lib.escapeShellArg cfg.projects.terminalCommand}
        assistant=${lib.escapeShellArg cfg.projects.assistantCommand}

        obsidian_available() {
          command -v obsidian >/dev/null 2>&1 && return 0
          [ -n "$(xdg-mime query default x-scheme-handler/obsidian 2>/dev/null)" ]
        }

        vault_root() {
          local nested
          if [ -d "$SELECTED/.obsidian" ]; then
            printf '%s\n' "$SELECTED"
            return 0
          fi
          nested=$(find "$SELECTED" -maxdepth 3 -type d -name .obsidian -print -quit 2>/dev/null)
          [ -n "$nested" ] || return 1
          dirname "$nested"
        }

        actions=("Open in editor" "Open terminal")
        if [ ${lib.boolToString projectsAgent} = true ] && command -v "$assistant" >/dev/null 2>&1; then
          actions+=("Start agent")
        fi
        vault=""
        if detected_vault=$(vault_root) && obsidian_available; then
          vault="$detected_vault"
          actions+=("Open Obsidian vault")
        fi
        actions+=("Cancel")

        printf '%s\n' "''${actions[@]}" > "$ITEMS_DIR/actions"
        ACTION=$(pick dms dmenu --input "$ITEMS_DIR/actions" --prompt "$(basename "$SELECTED")" --lines 6 --no-custom)

        if [ -z "$ACTION" ] || [ "$ACTION" = "Cancel" ]; then
          exit 0
        fi

        has_devshell() {
          [ -f "$SELECTED/flake.nix" ] || [ -f "$SELECTED/shell.nix" ]
        }

        run_in_terminal() {
          local dir="$1"
          shift
          if [ "$(basename "$terminal")" = "ghostty" ] || [ "$(basename "$terminal")" = "ojuny-ghostty" ]; then
            ( cd "$dir" && "$terminal" --working-directory="$dir" -e "$@" )
          else
            ( cd "$dir" && "$terminal" -e "$@" )
          fi
        }

        show_devshell_evaluation() {
          has_devshell || return 0
          run_in_terminal "$SELECTED" nix develop -c true
        }

        devshell_has() {
          has_devshell || return 1
          ( cd "$SELECTED" && nix develop -c sh -c 'command -v "$1" >/dev/null 2>&1' _ "$1" >/dev/null 2>&1 )
        }

        run_in_devshell() {
          local command="$1"
          shift
          if devshell_has "$command"; then
            ( cd "$SELECTED" && nix develop -c "$command" "$@" )
            return
          fi
          ( cd "$SELECTED" && "$command" "$@" )
        }

        case "$ACTION" in
          "Open in editor")
            show_devshell_evaluation
            if [ -f "$SELECTED/meson.build" ]; then
              DB_DIR="$HOME/.cache/clangd/$(basename "$SELECTED")"
              mkdir -p "$DB_DIR"
              if has_devshell; then
                ( cd "$SELECTED" && nix develop -c zsh -c "meson setup \"$DB_DIR\" \"$SELECTED\" >/dev/null 2>&1 || true; $editor -n \"$SELECTED\"" )
              else
                ( cd "$SELECTED" && zsh -c "meson setup \"$DB_DIR\" \"$SELECTED\" >/dev/null 2>&1 || true; $editor -n \"$SELECTED\"" )
              fi
            else
              run_in_devshell "$editor" -n "$SELECTED"
            fi
            ;;
          "Open terminal")
            if [ "$(basename "$terminal")" = "ghostty" ] || [ "$(basename "$terminal")" = "ojuny-ghostty" ]; then
              run_in_devshell "$terminal" --working-directory="$SELECTED"
            else
              run_in_devshell "$terminal"
            fi
            ;;
          "Start agent")
            agent_args=("$assistant")
            if [ "$(basename "$assistant")" = "opencode" ]; then
              agent_args+=("$SELECTED")
            fi
            run_in_terminal "$SELECTED" sh -c '
repo="$1"
assistant="$2"
shift 2
cd "$repo" || exit 1
if [ -f flake.nix ] || [ -f shell.nix ]; then
  if nix develop -c sh -c "command -v \"\$1\" >/dev/null 2>&1" _ "$assistant"; then
    exec nix develop -c "$assistant" "$@"
  fi
fi
exec "$assistant" "$@"
' _ "$SELECTED" "$assistant" "''${agent_args[@]:1}"
            ;;
          "Open Obsidian vault")
            vault_uri="obsidian://open?path=$(printf '%s' "$vault" | jq -sRr 'split("/") | map(@uri) | join("/")')"
            xdg-open "$vault_uri" >/dev/null 2>&1 &
            ;;
        esac
      '';

      scaffold = pkgs.writeShellScriptBin "ojuny-devshell-new" ''
        export PATH=${
          lib.makeBinPath (
            with pkgs;
            [
              coreutils
              gnused
              findutils
            ]
          )
        }:"$PATH"
        set -euo pipefail

        language="''${1:-}"
        dir="''${2:-$PWD}"
        used_repo=""
        used_template=""

        case "$language" in
        ${scaffoldCase}
          *)
            echo "usage: ojuny-devshell-new <python|rust|go|typescript|c|cpp|nix|lua|bash> [directory]" >&2
            exit 2
            ;;
        esac

        mkdir -p "$dir"
        if [ -e "$dir/flake.nix" ]; then
          echo "refusing to overwrite $dir/flake.nix" >&2
          exit 1
        fi

        while IFS='|' read -r repo_name repo_url repo_template; do
          [ -n "$repo_name" ] || continue
          if ( cd "$dir" && nix flake init -t "$repo_url#$repo_template" ); then
            used_repo="$repo_name"
            used_template="$repo_template"
            break
          fi
          echo "ojuny-devshell-new: $repo_name#$repo_template is unavailable, trying the next template source" >&2
        done <<< "$templates"

        if [ -z "$used_repo" ]; then
          cat > "$dir/flake.nix" <<'EOF'
          {
            description = "Ojuny @LANGUAGE@ development shell";
            inputs.nixpkgs.url = "github:NixOS/nixpkgs/@NIXPKGS_REV@";
            outputs = { self, nixpkgs }:
              let
                system = "@SYSTEM@";
                pkgs = nixpkgs.legacyPackages.''${system};
              in {
                devShells.''${system}.default = pkgs.mkShell {
                  packages = with pkgs; [ @PACKAGES@ ];
                };
              };
          }
        EOF

          sed -i \
            -e "s|@LANGUAGE@|$language|g" \
            -e "s|@NIXPKGS_REV@|${
              if cfg.scaffold.nixpkgsRev != "" then
                cfg.scaffold.nixpkgsRev
              else
                inputs.nixpkgs.rev or "nixos-unstable"
            }|g" \
            -e "s|@SYSTEM@|${pkgs.stdenv.hostPlatform.system}|g" \
            -e "s|@PACKAGES@|$packages|g" \
            "$dir/flake.nix"
        fi

        if [ ! -e "$dir/.gitignore" ]; then
          printf '%s\n' "result" ".direnv" > "$dir/.gitignore"
        fi

        if [ -n "$used_repo" ]; then
          echo "Created $dir from $used_repo#$used_template"
        else
          echo "Created $dir/flake.nix from the built-in $language template"
        fi
        echo "Next: cd $dir && nix flake lock && nix develop"
      '';
    in
    {
      options = {
        ojuny.patch.development = {
          languages = lib.mkOption {
            type = lib.types.attrsOf (
              lib.types.submodule {
                options.enable = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Enable this language's LSP, formatter, and editor integration.";
                };
              }
            );
            default = lib.genAttrs languageNames (name: {
              enable = builtins.elem name defaultLanguages;
            });
            description = "Languages with an LSP server, formatter, VSCodium extension, and OpenCode LSP entry.";
          };

          editors.vscodium.enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Install and configure VSCodium with the nix profile as default.";
          };

          agents = lib.mkOption {
            type = lib.types.attrsOf (
              lib.types.submodule {
                options.enable = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Install this coding agent.";
                };
              }
            );
            default = {
              opencode.enable = true;
              claude-code.enable = false;
              codex.enable = false;
              gemini-cli.enable = false;
            };
            description = "Opt-in coding agents. No agent is installed by the base image.";
          };

          defaultAgent = lib.mkOption {
            type = lib.types.enum [
              "opencode"
              "claude-code"
              "codex"
              "gemini-cli"
              "none"
            ];
            default = "opencode";
            description = "Agent launched by ojuny-agent. It must be enabled, or none.";
          };

          usage.enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Install ojuny-agent-usage. ccusage reads Claude Code, Codex, OpenCode, and other detected coding-agent logs.";
          };

          projects = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Install the projects picker, its alias, and its keybind.";
            };
            searchRoot = lib.mkOption {
              type = lib.types.str;
              default = "$OJUNY_REPO_PATH/..";
              description = "Directory searched for git repositories. $OJUNY_REPO_PATH is expanded by the shell.";
            };
            editorCommand = lib.mkOption {
              type = lib.types.str;
              default = "codium";
              description = "Single executable used by the project picker, for example codium or code.";
            };
            terminalCommand = lib.mkOption {
              type = lib.types.str;
              default = "ghostty";
              description = "Terminal opened by the project picker for the chosen repository.";
            };
            assistantCommand = lib.mkOption {
              type = lib.types.str;
              default = "opencode";
              description = "Coding agent started by the project picker inside the chosen repository.";
            };
          };

          scaffold = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Install ojuny-devshell-new for pinned language project flakes.";
            };
            nixpkgsRev = lib.mkOption {
              type = lib.types.str;
              default = "";
              description = "Revision or branch written into built-in fallback flakes. Upstream templates keep their own nixpkgs pin.";
            };
            templateRepos = lib.mkOption {
              type = lib.types.listOf (
                lib.types.submodule {
                  options = {
                    name = lib.mkOption {
                      type = lib.types.str;
                      description = "Repository identifier used to look up the per-language template names.";
                    };
                    url = lib.mkOption {
                      type = lib.types.str;
                      description = "Pinned flake reference passed to nix flake init -t.";
                    };
                    priority = lib.mkOption {
                      type = lib.types.int;
                      default = 0;
                      description = "Tried in ascending order; the lowest priority value wins.";
                    };
                  };
                }
              );
              default = [
                {
                  name = "the-nix-way";
                  url = "github:the-nix-way/dev-templates/9ffac48bbda3ba44e58e250d9a57d4520ce55401";
                  priority = 10;
                }
                {
                  name = "NixOS";
                  url = "github:NixOS/templates/3348e5b68b7a53c1ef9d20605c3cad169f65899a";
                  priority = 20;
                }
              ];
              description = "Template flake repositories tried in ascending priority order. A repository without a mapping for the requested language is skipped.";
            };
          };
        };

        ojuny.apps.development.aliases = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                enable = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Enable this alias.";
                };
                value = lib.mkOption {
                  type = lib.types.str;
                  description = "Command the alias expands to.";
                };
              };
            }
          );
          default = { };
          description = "Shell aliases keyed by name, converted to environment.shellAliases.";
        };
      };

      config = {
        # @option widget = "table-attrset"; label = "Languages"; group = "Languages"; columns = [ "enable" ]; columnTypes = [ "bool" ]; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Languages whose LSP server, formatter, and editor extension are installed.";
        ojuny.patch.development.languages = {
          # @table-item label = "Nix";
          nix = {
            enable = true;
          };
          # @table-item label = "Python";
          python = {
            enable = true;
          };
          # @table-item label = "Rust";
          rust = {
            enable = true;
          };
          # @table-item label = "C";
          c = {
            enable = true;
          };
          # @table-item label = "C++";
          cpp = {
            enable = true;
          };
          # @table-item label = "Go";
          go = {
            enable = false;
          };
          # @table-item label = "TypeScript";
          typescript = {
            enable = false;
          };
          # @table-item label = "Lua";
          lua = {
            enable = false;
          };
          # @table-item label = "Bash";
          bash = {
            enable = true;
          };
          # @table-item label = "YAML";
          yaml = {
            enable = false;
          };
          # @table-item label = "JSON";
          json = {
            enable = false;
          };
          # @table-item label = "Markdown";
          markdown = {
            enable = false;
          };
        };

        # @option widget = "switch"; label = "VSCodium"; group = "Editor"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Install and theme VSCodium and use the nix profile as the default launcher.";
        ojuny.patch.development.editors.vscodium.enable = true;

        # @option widget = "table-attrset"; label = "Coding agents"; group = "AI"; columns = [ "enable" ]; columnTypes = [ "bool" ]; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Opt-in coding agents. No agent is installed by the base image.";
        ojuny.patch.development.agents = {
          # @table-item label = "OpenCode";
          opencode = {
            enable = true;
          };
          # @table-item label = "Claude Code";
          claude-code = {
            enable = false;
          };
          # @table-item label = "Codex";
          codex = {
            enable = false;
          };
          # @table-item label = "Gemini CLI";
          gemini-cli = {
            enable = false;
          };
        };

        # @option widget = "dropdown"; label = "Default agent"; group = "AI"; choices = [ "opencode" "claude-code" "codex" "gemini-cli" "none" ]; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Agent launched by ojuny-agent. It must be enabled, or none.";
        ojuny.patch.development.defaultAgent = "opencode";

        # @option widget = "switch"; label = "Agent usage"; group = "AI"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Install ojuny-agent-usage. ccusage reads Claude Code, Codex, OpenCode, and other detected coding-agent logs.";
        ojuny.patch.development.usage.enable = true;

        # @option widget = "switch"; label = "Project menu"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Install the projects picker, its alias, and the Super+Shift+Tab keybind.";
        ojuny.patch.development.projects.enable = true;

        # @option widget = "text"; label = "Project search root"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Directory searched for git repositories. $OJUNY_REPO_PATH is expanded by the shell.";
        ojuny.patch.development.projects.searchRoot = "$OJUNY_REPO_PATH/..";

        # @option widget = "text"; label = "Project editor command"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Single executable used by the project picker, for example codium or code.";
        ojuny.patch.development.projects.editorCommand = "codium";

        # @option widget = "text"; label = "Project terminal command"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Terminal opened by the project picker for the chosen repository.";
        ojuny.patch.development.projects.terminalCommand = "ghostty";

        # @option widget = "text"; label = "Project agent command"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Coding agent started by the project picker inside the chosen repository.";
        ojuny.patch.development.projects.assistantCommand = "opencode";

        # @option widget = "switch"; label = "Project scaffolding"; group = "Projects"; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Install ojuny-devshell-new for pinned language project flakes.";
        ojuny.patch.development.scaffold.enable = true;

        # @option widget = "text"; label = "Scaffold nixpkgs revision"; group = "Projects"; advanced = true; visibleWhen.path = "ojuny.patch.development.enable"; visibleWhen.equals = true; description = "Revision or branch written into built-in fallback flakes. Upstream templates keep their own pin. Leave empty to use the host nixpkgs revision.";
        ojuny.patch.development.scaffold.nixpkgsRev = "";

        assertions = lib.mkIf active [
          {
            assertion = cfg.defaultAgent == "none" || (cfg.agents.${cfg.defaultAgent}.enable or false);
            message = "ojuny.patch.development.defaultAgent must name an enabled agent or be none.";
          }
        ];

        environment.systemPackages = lib.mkIf active (
          lspPackages
          ++ (with pkgs; [
            nixos-anywhere
            deploy-rs
            nvd
            nix-output-monitor
            github-cli
            netcat-openbsd
            ripgrep
          ])
          ++ lib.optional cfg.projects.enable projects
          ++ lib.optional cfg.scaffold.enable scaffold
        );

        systemd.user.services.ojuny-projects-cache = lib.mkIf active (
          lib.mkIf cfg.projects.enable {
            description = "Refresh the project picker cache";
            wantedBy = [ "default.target" ];
            after = [ "graphical-session.target" ];
            environment = lib.optionalAttrs (searchRootNeedsEnv && config.environment.variables ? OJUNY_REPO_PATH) {
              OJUNY_REPO_PATH = config.environment.variables.OJUNY_REPO_PATH;
            };
            serviceConfig = {
              Type = "oneshot";
              ExecStart = "${projects}/bin/projects --refresh";
            };
          }
        );

        systemd.user.services.ojuny-projects-watch = lib.mkIf active (
          lib.mkIf cfg.projects.enable {
            description = "Watch the project search root for repository changes";
            wantedBy = [ "default.target" ];
            after = [ "graphical-session.target" ];
            environment = lib.optionalAttrs (searchRootNeedsEnv && config.environment.variables ? OJUNY_REPO_PATH) {
              OJUNY_REPO_PATH = config.environment.variables.OJUNY_REPO_PATH;
            };
            serviceConfig = {
              Type = "simple";
              ExecStart = "${projects}/bin/projects --watch";
              Restart = "on-failure";
              RestartSec = 5;
            };
          }
        );

        systemd.user.timers.ojuny-projects-cache = lib.mkIf active (
          lib.mkIf cfg.projects.enable {
            description = "Periodically refresh the project picker cache";
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "*:0/15";
              Persistent = true;
              Unit = "ojuny-projects-cache.service";
            };
          }
        );

        # @option widget = "table-attrset"; label = "Aliases"; group = "Aliases"; columns = [ "enable" "value" ]; columnTypes = [ "bool" "str" ];
        ojuny.apps.development.aliases = {
          llm = {
            enable = cfg.agents.opencode.enable or false;
            value = "nix develop -c opencode";
          };
          agent = {
            enable = cfg.defaultAgent != "none";
            value = "ojuny-agent";
          };
          usage = {
            enable = usageEnabled;
            value = "ojuny-agent-usage";
          };
          projects = {
            enable = cfg.projects.enable;
            value = "${projects}/bin/projects";
          };
          devnew = {
            enable = cfg.scaffold.enable;
            value = "${scaffold}/bin/ojuny-devshell-new";
          };
        };

        desktop.ojuny.mango.binds.common.projects =
          let
            projectsBind = {
              # @option widget = "list"; label = "Projects Menu: Modifiers"; group = "Keybind";
              modifier = [
                "SUPER"
                "SHIFT"
              ];
              # @option widget = "list"; label = "Projects Menu: keys"; group = "Keybind";
              keys = [ "Tab" ];
              dispatcher = "spawn";
              args = "${projects}/bin/projects";
              description = "Open projects";
              group = "Applications";
              subcat = "Launch";
            };
          in
          lib.mkIf active (lib.mkIf cfg.projects.enable projectsBind);

        environment.shellAliases = lib.mkIf active (
          lib.mapAttrs (_: entry: entry.value) (
            lib.filterAttrs (_: entry: entry.enable) config.ojuny.apps.development.aliases
          )
        );
      };
    };

  flake.modules.homeManager.development-backend =
    {
      config,
      lib,
      pkgs,
      osConfig ? { },
      ...
    }:
    let
      cfg = osConfig.ojuny.patch.development or { enable = false; };
      active = cfg.enable && (osConfig.ojuny.patches or true);

      ojunyAgent =
        osConfig.ojuny.patch.ojuny-agent or {
          enable = false;
          assistDefault = false;
        };

      ojunyAgentSelected = if ojunyAgent.assistDefault or false then "ojuny-assist" else "ojuny-agent";

      ojunyAgentModel = ojunyAgent.model or "opencode/deepseek-v4.1-flash-free";
      ojunyAgentModelParts = lib.splitString "/" ojunyAgentModel;
      ojunyAgentModelProvider = builtins.head ojunyAgentModelParts;
      ojunyAgentModelId = builtins.concatStringsSep "/" (builtins.tail ojunyAgentModelParts);

      flakeRoot =
        osConfig.environment.variables.OJUNY_REPO_PATH
          or "${config.home.homeDirectory}/${osConfig.ojuny.repoPath or "repos/nix-flake"}";

      flakeRef = "git+file://${flakeRoot}";

      languageEnabled = name: cfg.languages.${name}.enable or false;
      onAgent = name: cfg.agents.${name}.enable or false;

      enabledAgentNames = builtins.filter onAgent [
        "opencode"
        "claude-code"
        "codex"
        "gemini-cli"
      ];

      agentCommands = {
        opencode = "opencode";
        claude-code = "claude";
        codex = "codex";
        gemini-cli = "gemini";
      };

      opencodeLsp = {
        nixd = {
          command = [ "nixd" ];
          extensions = [ ".nix" ];
          args = [
            "--config"
            (builtins.toJSON {
              nixd = {
                nixpkgs.expr = "(builtins.getFlake \"${flakeRef}\").inputs.nixpkgs { }";
                formatting.command = [ "nixfmt" ];
                options.ojuny.expr = "(builtins.head (builtins.attrValues (builtins.getFlake \"${flakeRef}\").nixosConfigurations)).options";
              };
            })
          ];
        };
        pyright = {
          command = [ "pyright-langserver" ];
          extensions = [ ".py" ];
        };
        rust-analyzer = {
          command = [ "rust-analyzer" ];
          extensions = [ ".rs" ];
        };
        clangd = {
          command = [ "clangd" ];
          extensions = [
            ".c"
            ".h"
            ".cc"
            ".cpp"
            ".hpp"
          ];
        };
        gopls = {
          command = [ "gopls" ];
          extensions = [ ".go" ];
        };
        typescript = {
          command = [
            "typescript-language-server"
            "--stdio"
          ];
          extensions = [
            ".ts"
            ".tsx"
            ".js"
            ".jsx"
          ];
        };
        lua = {
          command = [ "lua-language-server" ];
          extensions = [ ".lua" ];
        };
        bash = {
          command = [
            "bash-language-server"
            "start"
          ];
          extensions = [
            ".sh"
            ".bash"
          ];
        };
        yaml = {
          command = [
            "yaml-language-server"
            "--stdio"
          ];
          extensions = [
            ".yaml"
            ".yml"
          ];
        };
        json = {
          command = [
            "vscode-json-languageserver"
            "--stdio"
          ];
          extensions = [ ".json" ];
        };
        marksman = {
          command = [
            "marksman"
            "server"
          ];
          extensions = [
            ".md"
            ".markdown"
          ];
        };
      };

      enabledLspNames =
        lib.optional (languageEnabled "nix") "nixd"
        ++ lib.optional (languageEnabled "python") "pyright"
        ++ lib.optional (languageEnabled "rust") "rust-analyzer"
        ++ lib.optional (languageEnabled "c" || languageEnabled "cpp") "clangd"
        ++ lib.optional (languageEnabled "go") "gopls"
        ++ lib.optional (languageEnabled "typescript") "typescript"
        ++ lib.optional (languageEnabled "lua") "lua"
        ++ lib.optional (languageEnabled "bash") "bash"
        ++ lib.optional (languageEnabled "yaml") "yaml"
        ++ lib.optional (languageEnabled "json") "json"
        ++ lib.optional (languageEnabled "markdown") "marksman";

      vscodiumExtensions =
        lib.optionals (languageEnabled "nix") (
          with pkgs.vscode-extensions;
          [
            jnoortheen.nix-ide
            signageos.signageos-vscode-sops
          ]
        )
        ++ lib.optionals (languageEnabled "python") (
          with pkgs.vscode-extensions;
          [
            ms-python.python
            ms-python.debugpy
            ms-python.pylint
            ms-python.mypy-type-checker
            ms-pyright.pyright
          ]
        )
        ++ lib.optionals (languageEnabled "rust") (with pkgs.vscode-extensions; [ rust-lang.rust-analyzer ])
        ++ lib.optionals (languageEnabled "c" || languageEnabled "cpp") (
          with pkgs.vscode-extensions;
          [
            llvm-vs-code-extensions.vscode-clangd
            mesonbuild.mesonbuild
            vadimcn.vscode-lldb
          ]
        )
        ++ lib.optionals (languageEnabled "go") (with pkgs.vscode-extensions; [ golang.go ])
        ++ lib.optionals (languageEnabled "lua") (with pkgs.vscode-extensions; [ sumneko.lua ])
        ++ lib.optionals (languageEnabled "bash") (
          with pkgs.vscode-extensions;
          [
            timonwong.shellcheck
            foxundermoon.shell-format
          ]
        )
        ++ lib.optionals (languageEnabled "yaml") (with pkgs.vscode-extensions; [ redhat.vscode-yaml ])
        ++ lib.optionals (languageEnabled "markdown") (
          with pkgs.vscode-extensions; [ yzhang.markdown-all-in-one ]
        );

      usageEnabled = cfg.usage.enable;

      agent = pkgs.writeShellScriptBin "ojuny-agent" (
        if cfg.defaultAgent == "none" then
          ''
            echo "ojuny-agent: no default agent is configured" >&2
            exit 1
          ''
        else if cfg.defaultAgent == "opencode" && (ojunyAgent.enable or false) then
          ''
            cd ${lib.escapeShellArg flakeRoot} || exit 1
            session=$(${agentCommands.opencode} api post /api/session -d '{"directory":"${flakeRoot}","agent":"${ojunyAgentSelected}","model":{"providerID":"${ojunyAgentModelProvider}","id":"${ojunyAgentModelId}"}}' 2>/dev/null || true)
            session_id=$(printf '%s' "$session" | ${pkgs.jq}/bin/jq -r '.data.id // empty' 2>/dev/null || true)
            if [ -n "$session_id" ]; then
              exec ${agentCommands.opencode} --session "$session_id" "$@"
            fi
            exec ${agentCommands.opencode} "$@"
          ''
        else
          ''
            cd ${lib.escapeShellArg flakeRoot} || exit 1
            exec ${agentCommands.${cfg.defaultAgent}} "$@"
          ''
      );

      ccusage = pkgs.ccusage.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.zstd ];
      });

      usage = pkgs.writeShellScriptBin "ojuny-agent-usage" ''
        if [ "''${1:-}" = "--offline" ]; then
          printf '%s\n' '{}'
          exit 0
        fi
        exec ${ccusage}/bin/ccusage "$@"
      '';
    in
    {
      options = { };

      config = {
        programs.vscodium = lib.mkIf active (
          lib.mkIf cfg.editors.vscodium.enable {
          enable = true;

          package =
            pkgs.symlinkJoin {
              name = "vscodium-default-nix";
              paths = [ pkgs.vscodium ];
              nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
              postBuild = ''
                for name in codium vscodium; do
                  if [ -e "$out/bin/$name" ]; then
                    rm "$out/bin/$name"
                    makeWrapper "${pkgs.vscodium}/bin/$name" "$out/bin/$name" --add-flags "--profile=nix --ozone-platform=wayland"
                  fi
                done
                for desktop in "$out/share/applications"/*.desktop; do
                  [ -e "$desktop" ] || continue
                  base="''${desktop##*/}"
                  grep -q 'codium' "$desktop" || continue
                  rm "$desktop"
                  substitute "${pkgs.vscodium}/share/applications/$base" "$desktop" \
                    --replace "${pkgs.vscodium}" "$out" \
                    --replace "Exec=codium" "Exec=$out/bin/codium"
                done
              '';
            };

          profiles.nix = {
            extensions = vscodiumExtensions;

            userSettings = lib.mkMerge [
              (lib.mkIf (languageEnabled "nix") {
                "nix.serverSettings" = {
                  nixd = {
                    nixpkgs.expr = "(builtins.getFlake \"${flakeRef}\").inputs.nixpkgs { }";
                    formatting.command = [ "nixfmt" ];
                    options.ojuny.expr = "(builtins.head (builtins.attrValues (builtins.getFlake \"${flakeRef}\").nixosConfigurations)).options";
                  };
                };
                "nix.enableLanguageServer" = true;
                "nix.serverPath" = "${pkgs.nixd}/bin/nixd";
                "[nix]" = {
                  editor.insertSpaces = true;
                  editor.tabSize = 2;
                };
              })
              (lib.mkIf (languageEnabled "c" || languageEnabled "cpp") {
                "clangd.path" = "${pkgs.clang-tools}/bin/clangd";
                "clangd.checkUpdates" = false;
                "clangd.arguments" = [
                  "--background-index"
                  "--clang-tidy"
                  "--completion-style=detailed"
                  "--header-insertion=iwyu"
                  "--compile-commands-dir=\${userHome}/.cache/clangd/\${workspaceFolderBasename}"
                ];
                "mesonbuild.configureOnOpen" = false;
                "mesonbuild.downloadLanguageServer" = false;
                "[c]" = {
                  editor.insertSpaces = true;
                  editor.tabSize = 4;
                };
                "[cpp]" = {
                  editor.insertSpaces = true;
                  editor.tabSize = 4;
                };
                "[cuda]" = {
                  editor.insertSpaces = true;
                  editor.tabSize = 4;
                };
              })
              {
                "terminal.integrated.defaultProfile.linux" = "zsh";
                "terminal.integrated.profiles.linux" = {
                  zsh = {
                    path = "${pkgs.zsh}/bin/zsh";
                    args = [ "-l" ];
                  };
                };
              }
            ];
          };
        });

        stylix.targets.vscodium.profileNames = lib.mkIf active (
          lib.mkIf cfg.editors.vscodium.enable [ "nix" ]
        );

        home.file = lib.mkIf active (lib.mkMerge [
          (lib.mkIf (languageEnabled "c" || languageEnabled "cpp") {
            ".clangd".text = ''
              CompileFlags:
                Add: [-Wall, -Wextra]
            '';
          })
          (lib.mkIf (cfg.defaultAgent != "none") {
            ".config/ojuny/default-agent".text = cfg.defaultAgent + "\n";
          })
        ]);

        home.packages = lib.mkIf active (
          lib.optionals (cfg.defaultAgent != "none" && enabledAgentNames != [ ]) [ agent ]
          ++ lib.optionals usageEnabled [
            usage
            ccusage
          ]
          ++ lib.optionals (onAgent "claude-code") [ pkgs.claude-code ]
          ++ lib.optionals (onAgent "codex") [ pkgs.codex ]
          ++ lib.optionals (onAgent "gemini-cli") [ pkgs.gemini-cli ]
        );

        programs.opencode = lib.mkIf active (
          lib.mkIf (onAgent "opencode") {
            enable = true;
            settings = {
              permission = {
                "*" = "ask";
                read = "allow";
                grep = "allow";
                glob = "allow";
                task = "allow";
                lsp = "allow";
                question = "allow";
                webfetch = "allow";
                websearch = "allow";
                bash = {
                  "cat *" = "allow";
                  "head *" = "allow";
                  "ls *" = "allow";
                  "tail *" = "allow";
                  "grep *" = "allow";
                  "rg *" = "allow";
                };
              };
              lsp = lib.filterAttrs (name: _: builtins.elem name enabledLspNames) opencodeLsp;
            };
          }
        );
      };
    };
}
