{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  flexSrc = pkgs.fetchFromGitHub {
    owner = "m4rch3n1ng";
    repo = "tree-sitter-flex";
    rev = "ba7ed75dd3ef98c9046e76526f0ed3a18f3dcb63";
    hash = "sha256-IMfuXWblYzFdlS9YoRWOluaoTN8QHZjkDtyKS2NuOiA=";
  };

  flexGrammar = pkgs.tree-sitter.buildGrammar {
    language = "flex";
    version = "unstable";
    src = flexSrc;
  };
  #   bisonSrc = pkgs.fetchFromGitLab { # disabled: gitlab.com/btuin2/tree-sitter-bison returns 404
  #     owner = "btuin2";
  #     repo = "tree-sitter-bison";
  #     rev = "main";            # pin to a commit
  #     hash = lib.fakeHash;     # fill in from the build error
  #   };
  #   bisonGrammar = pkgs.tree-sitter.buildGrammar {
  #     language = "bison";
  #     version = "unstable";
  #     src = bisonSrc;
  #     # generate = true;      # uncomment if src/parser.c isn't committed
  #   };
bisonFlexLsp = pkgs.buildNpmPackage {
    pname = "bison-flex-lang";
    version = "1.4.1";

    src = pkgs.fetchFromGitHub {
      owner = "theodevelop";
      repo = "bison-flex-lang";
      rev = "v1.4.1";            # tag seen in the release notes
      hash = "sha256-f83gXIjWXyDcVqEKPi0zObS94qeSfThQWsRusazpK2Q=";       # fill in from the first build error
    };

    npmDepsHash = "sha256-Z1Eoh/UPS84iYRpra1b3G+Ni68Fmje7xi9nJLyA8x+4=";  # fill in from the second build error

    # Their prod build is `npm run compile` (skip `vsce package`, we don't need the .vsix)
    npmBuildScript = "compile";

    # vsce/electron-style devDeps sometimes try to download things; skip install scripts if it fails
    npmFlags = [ "--ignore-scripts" ];

    nativeBuildInputs = [ pkgs.makeWrapper ];

    installPhase = ''
      runHook preInstall

      npm prune --omit=dev --no-audit --no-fund

      mkdir -p $out/lib/bison-flex-lang
      cp -r . $out/lib/bison-flex-lang

      # GUESS: adjust the entry point to the real server file (see grep below)
      makeWrapper ${pkgs.nodejs}/bin/node $out/bin/bison-flex-lsp \
        --add-flags "$out/lib/bison-flex-lang/dist/server/server.js" \
        --add-flags "--stdio"

      runHook postInstall
    '';
  };
in
{
  options.my.office.editors.helix.enable = mkEnableOption "helix text editor" // {
    default = config.my.office.editors.enable;
  };
  config = mkIf config.my.office.editors.helix.enable {
    home.file.".config/clangd/config.yaml".text = ''
      CompileFlags:                                                                                                                                                                                          
        Add: [                                                                                                                                                                                               
          "-isystem", "${pkgs.gcc.cc}/include/c++/${pkgs.gcc.version}",                                                                                                                                      
          "-isystem", "${pkgs.gcc.cc}/include/c++/${pkgs.gcc.version}/${pkgs.stdenv.hostPlatform.config}",                                                                                                   
          "-isystem", "${pkgs.gcc.cc}/lib/gcc/${pkgs.stdenv.hostPlatform.config}/${pkgs.gcc.version}/include",                                                                                               
          "-isystem", "${pkgs.glibc.dev}/include",                                                                                                                                                           
          "-L${pkgs.gcc.cc}/lib",                                                                                                                                                                            
          "-Wno-unknown-attributes",                                                                                                                                                                         
          "-fno-ms-extensions"                                                                                                                                                                               
        ]                                                                                                                                                                                                    
    '';
    programs.helix =
      let
        zathura = lib.getExe pkgs.zathura;
        typst-watch-script = pkgs.writeShellScript "watch-typst.sh" ''
          dir=$(${pkgs.mktemp}/bin/mktemp -d)
          _=$(${pkgs.typst}/bin/typst watch "$1" "$dir/tmp.pdf" & echo $! > "$dir/pid")&
          until [ -f "$dir/tmp.pdf" ]
          do
            sleep 0.5
          done
          pid=$(${pkgs.coreutils}/bin/cat "$dir/pid")
          ${zathura} "$dir/tmp.pdf"
          kill "$pid"
          rm -fr "$dir"
        '';
        getPdfName = pkgs.writeShellScript "get_pdf_name" ''
          file=$1

          ${zathura} "''${file%.*}.pdf"
        '';
        insert = str: ":insert-output echo -n \"${str}\"";
        insert_nl = str: [
          "open_below"
          (insert str)
          "normal_mode"
        ];
      in
      {
        enable = true;
        defaultEditor = true;
        # package = inputs.helix.packages.x86_64-linux.helix;
        extraPackages = with pkgs; [
          # keep-sorted start sticky_comments=no block=yes
          # config.programs.nix-search-tv-script.outputPackage
          bash-language-server
          black
          clang-tools
          dhall
          dhall-lsp-server
          gcc
          lazygit
          lldb
          nil
          nix
          pyright
          ruff
          rust-analyzer
          tinymist
          typstyle
          xdg-utils
          yazi
          # keep-sorted end

        ];
        languages = {
          language-server = {
            pyright = {
              command = "pyright-langserver";
              args = [ "--stdio" ];
            };
            rust-analyzer = {
              config.check.command = "clippy";
              command = "${pkgs.rust-analyzer}/bin/rust-analyzer";
              config.cargo = {
                allFeatures = true;
              };
              formatting.command = [ "${pkgs.rustfmt}/bin/rustfmt" ];
            };
            clangd1 = {
              command = "clangd";
              args = [
                "--background-index"
                "--fallback-style=llvm"
              ];
            };
            nil = {
              command = "${pkgs.nil}/bin/nil";
              nix = {
                flake = {
                  autoArchive = false;
                  autoEvalInputs = true;
                };
              };

            };
            ruff-lsp = {
              command = "${pkgs.ruff}/bin/ruff";
              args = [ "server" ];
              environment = {
                "RUFF_TRACE" = "messages";
              };

            };
            tinymist = {
              command = "${lib.getExe pkgs.tinymist}";
              config = {
                exportPdf = "onType";
                showExportFileIn = "systemDefault"; # auto open still broken
                outputPath = "$root/$dir/$name";
              };
            };
            bison-flex = {
              command = "${bisonFlexLsp}/bin/bison-flex-lsp";
            };
          };
          language = [
            {
              name = "rust";
              auto-format = true;
            }
            {
              name = "typst";
              formatter.command = "typstyle";
              language-servers = [ "tinymist" ];
              auto-format = true;
            }
            {
              name = "cpp";
              auto-format = true;
              language-servers = [ "clangd1" ];
            }
            {
              name = "python";
              language-servers = [
                "pyright"
                "ruff-lsp"
              ];

              # In case you'd like to use ruff alongside black for code formatting:
              formatter = {
                command = "black";
                args = [
                  "--quiet"
                  "-"
                ];
              };
              auto-format = true;
            }
            { name = "diff"; }
            { name = "dhall"; }
            {
              name = "flex";
              scope = "source.flex";
              file-types = [ "l" "lex" "flex" ];
              comment-token = "//";
              indent = { tab-width = 2; unit = "  "; };
              language-servers = [ "bison-flex" ];
            }
            {
              name = "bison";
              scope = "source.bison";
              file-types = [ "y" "yy" "ypp" ];
              comment-token = "//";
              indent = { tab-width = 2; unit = "  "; };
              language-servers = [ "bison-flex" ];
            }
          ];
        };

        settings = {
          theme = "material_deep_ocean";
          editor = {
            end-of-line-diagnostics = "hint";
            inline-diagnostics = {
              cursor-line = "warning";
            };
            cursor-shape = {
              normal = "block";
              insert = "bar";
              select = "block";
            };
            line-number = "relative";
            # word-completion = {
            #   enable = true;
            #   trigger-length = 3;
            # };

            mouse = false;
            clipboard-provider = "wayland";
          };
          keys.normal = {
            space.t.Y = ":sh ${typst-watch-script} %{buffer_name} 2>/dev/null &";
            space.t.y = [
              ":lsp-workspace-command tinymist.doStartPreview"
              '':sh ${getPdfName} "%{file_path_absolute}" 2>/dev/null''
              ":lsp-workspace-command tinymist.doKillPreview"
            ];
            space.z.y = [
              ":sh rm -f /tmp/unique-file"
              ":insert-output yazi %{buffer_name} --chooser-file=/tmp/unique-file"
              '':insert-output echo "\x1b[?1049h\x1b[?2004h" > /dev/tty''
              ":open %sh{cat /tmp/unique-file}"
              ":redraw"
            ];
            space.l.g = [
              ":new"
              ":insert-output lazygit"
              ":buffer-close!"
              ":redraw"
            ];
            # space.n.s = [
            #   ":new"
            #   ":insert-output ${lib.getExe config.programs.nix-search-tv-script.outputPackage}"
            #   ":buffer-close!"
            #   ":redraw"
            # ];
            space.t.w = [
              ":new"
              ":insert-output ${lib.getExe pkgs.taskwarrior-tui}"
              ":buffer-close!"
              ":redraw"

            ];
            space.m =
              let
                ks = "# keep-sorted"; # HACK to not confuse keep-sort to sort the following
              in
              {
                b = insert_nl "${ks} start sticky_comments=no block=yes";
                e = insert_nl "${ks} end";
              };
          };
        };
      };
      xdg.configFile = {
        
      "helix/runtime/queries/flex".source = "${flexSrc}/queries";
      "helix/runtime/grammars/flex.so".source = "${flexGrammar}/parser";

      # "helix/runtime/queries/bison".source = "${bisonSrc}/queries"; # disabled: bisonSrc 404s (see top)
      # "helix/runtime/grammars/bison.so".source = "${bisonGrammar}/parser";
      };

  };
}
