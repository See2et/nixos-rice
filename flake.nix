{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Unity 2022.x requires libxml2.so.2 compatibility for nix-ld.
    nixpkgs-compat.url = "github:NixOS/nixpkgs/nixos-24.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    homebrew-tap = {
      url = "github:BarutSRB/homebrew-tap";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/v1.5.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl.url = "github:nix-community/NixOS-WSL/release-26.05";
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-xr.url = "github:nix-community/nixpkgs-xr";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    voxtype = {
      url = "github:peteonrails/voxtype/v1.0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    # Keep Pi independently updatable without changing the host/HM release.
    pi-nix.url = "github:sadjow/pi-nix";
    # Generated Git sources; inventory.json owns all extension registrations.
    pi-extensions.url = "path:./pi-extensions";
    ax = {
      url = "github:yusukebe/ax";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    agent-skills-nix = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Group skill repositories so `nix flake update skills` updates them together.
    skills.url = "path:./skills";
    bb-factory = {
      url = "git+ssh://git@github.com/See2et/bb-factory.git?ref=main";
      flake = false;
    };
    codex-plugins.url = "path:./codex-plugins";
    opencode.url = "github:anomalyco/opencode";
    herdr.url = "github:herdrdev/herdr/v0.9.0";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      ...
    }@inputs:
    let
      linuxSystem = "x86_64-linux";
      darwinSystem = "aarch64-darwin";
      systems = [
        linuxSystem
        darwinSystem
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      darwinUser = {
        name = "see2et";
        home = "/Users/see2et";
      };

      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = nixpkgs.lib.optionals (system == darwinSystem) [
            (import ./overlays/darwin/direnv.nix)
          ];
        };

      mkTreefmtConfig =
        pkgs:
        let
          mkInplaceFormatter =
            name: tool: command:
            pkgs.writeShellApplication {
              inherit name;
              runtimeInputs = [
                tool
                pkgs.coreutils
              ];
              text = ''
                format() { ${command}; }
                ${builtins.readFile ./lib/format-inplace.sh}
              '';
            };
          nixfmtInplace = mkInplaceFormatter "nixfmt-inplace" pkgs.nixfmt "nixfmt";
          jqInplace = mkInplaceFormatter "jq-inplace" pkgs.jq "jq --indent 2 .";
        in
        pkgs.writeText "treefmt.toml" ''
          [formatter.nix]
          command = "${nixfmtInplace}/bin/nixfmt-inplace"
          includes = ["*.nix"]

          [formatter.lua]
          command = "stylua"
          includes = ["*.lua"]

          [formatter.json]
          command = "${jqInplace}/bin/jq-inplace"
          includes = ["*.json"]
        '';

      mkFormatter =
        system:
        let
          pkgs = mkPkgs system;
          treefmtConfig = mkTreefmtConfig pkgs;
        in
        pkgs.writeShellApplication {
          name = "treefmt-wrapper";
          runtimeInputs = with pkgs; [
            jq
            nixfmt
            stylua
            treefmt
          ];
          text = ''
            exec treefmt --config-file ${treefmtConfig} "$@"
          '';
        };

      mkFormattingCheck =
        system:
        let
          pkgs = mkPkgs system;
        in
        pkgs.runCommand "formatting-check" { nativeBuildInputs = [ (mkFormatter system) ]; } ''
          export HOME="$TMPDIR"
          worktree="$TMPDIR/flake-src"
          cp -R ${self} "$worktree"
          chmod -R u+w "$worktree"
          cd "$worktree"
          treefmt-wrapper --tree-root "$worktree" --ci
          touch "$out"
        '';

      mkScriptCheck =
        system: name: scriptPath:
        let
          pkgs = mkPkgs system;
        in
        pkgs.runCommand name
          {
            nativeBuildInputs = with pkgs; [
              bash
              binutils
              coreutils
              findutils
              gnugrep
              jq
            ];
            src = self;
          }
          ''
            export HOME="$TMPDIR"
            worktree="$TMPDIR/flake-src"
            mkdir -p "$worktree"
            cp -a "$src"/. "$worktree"
            chmod -R u+rwX "$worktree"
            cd "$worktree"
            printf '%s: running %s from %s\n' "${name}" "./${scriptPath}" "$PWD"
            bash "./${scriptPath}"
            touch "$out"
          '';

      pkgsLinux = mkPkgs linuxSystem;
      pkgsDarwin = mkPkgs darwinSystem;

      bun114Overlay = final: prev: {
        bun = prev.bun.overrideAttrs (
          finalAttrs: prevAttrs: {
            version = "1.3.14";
            passthru = (prevAttrs.passthru or { }) // {
              sources = (prevAttrs.passthru.sources or { }) // {
                "aarch64-darwin" = prev.fetchurl {
                  url = "https://github.com/oven-sh/bun/releases/download/bun-v1.3.14/bun-darwin-aarch64.zip";
                  hash = "sha256-2LliIYKK1vl6x6wKt+lYcjQa92MAHogD6CZ2UsJlJiA=";
                };
                "x86_64-darwin" = prev.fetchurl {
                  url = "https://github.com/oven-sh/bun/releases/download/bun-v1.3.14/bun-darwin-x64-baseline.zip";
                  hash = "sha256-PjWtb1OXGpg0v55nhuKt9ytfGSHMmpxf3gc9KXKUQHY=";
                };
                "x86_64-linux" = prev.fetchurl {
                  url = "https://github.com/oven-sh/bun/releases/download/bun-v1.3.14/bun-linux-x64.zip";
                  hash = "sha256-lR7iruhV8IWVruxiJSJqKY0/6oOj3NZGXAnLzN9+hI8=";
                };
                "aarch64-linux" = prev.fetchurl {
                  url = "https://github.com/oven-sh/bun/releases/download/bun-v1.3.14/bun-linux-aarch64.zip";
                  hash = "sha256-on/7Y6gxA3WDbg1vZorhf6jY0YuIw3yCHGUzGXOhmjs=";
                };
              };
            };
            src =
              finalAttrs.passthru.sources.${prev.stdenvNoCC.hostPlatform.system}
                or (throw "Unsupported system: ${prev.stdenvNoCC.hostPlatform.system}");
          }
        );
      };

      mkOpencodeReleasePackage =
        system: release:
        let
          pkgs = mkPkgs system;
          opencodeBinary = pkgs.fetchzip {
            inherit (release) url hash;
            stripRoot = false;
          };
        in
        pkgs.writeShellScriptBin "opencode" ''
          export PATH="${
            pkgs.lib.makeBinPath [
              pkgs.ripgrep
              pkgs.gitMinimal
            ]
          }:$PATH"
          exec ${opencodeBinary}/opencode "$@"
        '';

      opencodePackageLinux = mkOpencodeReleasePackage linuxSystem {
        url = "https://github.com/anomalyco/opencode/releases/download/v1.18.30/opencode-linux-x64-baseline.tar.gz";
        hash = "sha256-cB72253PPAD6+r/7K9HeWQA6oT7F0u+Xazf/QASB3RM=";
      };

      # Use the same v1.18.30 baseline as Desktop.
      opencodePackageWsl = mkOpencodeReleasePackage linuxSystem {
        url = "https://github.com/anomalyco/opencode/releases/download/v1.18.30/opencode-linux-x64-baseline.tar.gz";
        hash = "sha256-cB72253PPAD6+r/7K9HeWQA6oT7F0u+Xazf/QASB3RM=";
      };

      dmsPackage = inputs.dms.packages.${linuxSystem}.default.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          ./patches/dms-core-disable-unauthenticated-unlock.patch
          ./patches/dms-core-pin-suspend-lock.patch
        ];
        nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ pkgsLinux.patch ];
        postInstall = oldAttrs.postInstall + ''
          chmod -R u+w "$out/share/quickshell/dms"
          ${pkgsLinux.patch}/bin/patch -p1 -d "$out/share/quickshell/dms" < ${./patches/dms-qml-disable-unauthenticated-unlock.patch}
          ${pkgsLinux.patch}/bin/patch -p1 -d "$out/share/quickshell/dms" < ${./patches/dms-qml-pin-pam-auth-boundary.patch}
          ${pkgsLinux.patch}/bin/patch -p1 -d "$out/share/quickshell/dms" < ${./patches/dms-qml-pin-lock-control.patch}
        '';
      });

      opencodePkgsDarwin = import nixpkgs {
        system = darwinSystem;
        config.allowUnfree = true;
        overlays = [
          (import ./overlays/darwin/direnv.nix)
          bun114Overlay
          inputs.opencode.overlays.default
        ];
      };

      opencodePackageDarwin = opencodePkgsDarwin.opencode;

      desktopHost = import ./hosts/desktop { inherit inputs dmsPackage; };

      darwinHomeProfile = ./home/darwin/profile.nix;

      darwinHomeExtraSpecialArgs = {
        inherit inputs;
        inherit darwinUser;
        isDarwin = true;
        hostId = "darwin";
        rustToolchain = pkgsDarwin.rustc;
        opencodePackage = opencodePackageDarwin;
      };
    in
    {
      nixosConfigurations = {
        desktop = nixpkgs.lib.nixosSystem {
          system = linuxSystem;
          specialArgs = { inherit inputs; };
          modules = [ desktopHost.nixosModule ];
        };

        wsl = nixpkgs.lib.nixosSystem {
          system = linuxSystem;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/wsl
          ];
        };
      };

      darwinConfigurations = {
        darwin = nix-darwin.lib.darwinSystem {
          system = darwinSystem;
          specialArgs = {
            inherit inputs darwinUser;
          };
          modules = [
            ./hosts/darwin
          ];
        };
      };

      homeConfigurations = {
        desktop = home-manager.lib.homeManagerConfiguration {
          pkgs = self.nixosConfigurations.desktop.pkgs;
          modules = [
            ./home/desktop/profile.nix
            { i18n.glibcLocales = self.nixosConfigurations.desktop.config.i18n.glibcLocales; }
          ];
          extraSpecialArgs = desktopHost.extraSpecialArgs // {
            inherit inputs;
            hostId = "desktop";
            isDarwin = false;
            rustToolchain = self.nixosConfigurations.desktop.pkgs.rustc;
            opencodePackage = opencodePackageLinux;
            wivrnPackage = self.nixosConfigurations.desktop.config.services.wivrn.package;
          };
        };

        wsl = home-manager.lib.homeManagerConfiguration {
          pkgs = self.nixosConfigurations.wsl.pkgs;
          modules = [
            ./home/wsl/profile.nix
            { i18n.glibcLocales = self.nixosConfigurations.wsl.config.i18n.glibcLocales; }
          ];
          extraSpecialArgs = {
            inherit inputs;
            hostId = "wsl";
            isDarwin = false;
            rustToolchain = self.nixosConfigurations.wsl.pkgs.rustc;
            opencodePackage = opencodePackageWsl;
          };
        };

        darwin = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsDarwin;
          modules = [
            darwinHomeProfile
          ];
          extraSpecialArgs = darwinHomeExtraSpecialArgs;
        };
      };

      checks = forAllSystems (
        system:
        let
          repoPolicyCheck = mkScriptCheck system "repo-policy" "tests/repo-policy.sh";
          skillsAuditCheck =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "skills-audit-check" { nativeBuildInputs = [ pkgs.python3 ]; } ''
              python3 -B ${self}/tests/skills-audit.py
              touch "$out"
            '';
          bbCheck =
            let
              pkgs = mkPkgs system;
              desktop = self.nixosConfigurations.desktop.config;
              home = self.homeConfigurations.desktop.config;
            in
            assert desktop.users.users.see2et.linger;
            assert !(self.nixosConfigurations.wsl.config.systemd.services ? bb-tailnet);
            assert !(self.homeConfigurations.wsl.config.systemd.user.services ? bb);
            assert !(self.homeConfigurations.darwin.config.systemd.user.services ? bb);
            assert builtins.elem "default.target" home.systemd.user.services.bb.Install.WantedBy;
            pkgs.runCommand "bb-config-check" { nativeBuildInputs = [ pkgs.python3 ]; } ''
              python3 -B ${self}/tests/bb.py
              export HOME="$TMPDIR/bb-home"
              mkdir -p "$HOME"
              ${home.systemd.user.services.bb.Service.ExecStartPre}
              ${self.packages.${system}.bb}/bin/bb-app config list --data-dir "$HOME/.bb"
              touch "$out"
            '';
          antidoteCacheCheck =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "antidote-cache-check"
              {
                nativeBuildInputs = [
                  pkgs.bash
                  pkgs.zsh
                  pkgs.coreutils
                  pkgs.diffutils
                ];
                ANTIDOTE_SOURCE = "${pkgs.antidote}/share/antidote/antidote.zsh";
              }
              ''
                bash ${self}/tests/antidote-cache.sh
                touch "$out"
              '';
          dmsShellPolicyCheck = mkScriptCheck system "dms-shell-policy" "tests/dms-shell-policy.sh";
          niriPipWorkspaceFollowerCheck =
            let
              service =
                self.homeConfigurations.desktop.config.systemd.user.services.niri-pip-workspace-follower.Service;
            in
            assert service.Restart == "always";
            assert service.RestartSec == 1;
            mkScriptCheck system "niri-pip-workspace-follower" "tests/niri-pip-workspace-follower.sh";
          storageNotificationCheck =
            let
              pkgs = mkPkgs system;
              desktop = self.nixosConfigurations.desktop.config;
              home = self.homeConfigurations.desktop.config;
              wsl = self.nixosConfigurations.wsl.config;
            in
            assert desktop.nix.gc.automatic && desktop.nix.gc.persistent;
            assert desktop.nix.gc.dates == [ "daily" ] && desktop.nix.gc.options == "";
            assert desktop.nix.optimise.automatic && desktop.nix.optimise.dates == [ "weekly" ];
            assert desktop.boot.lanzaboote.configurationLimit == 5;
            assert !wsl.nix.gc.automatic && !wsl.nix.optimise.automatic;
            assert !(self.homeConfigurations.wsl.config.systemd.user.timers ? desktop-storage-notification);
            assert !(self.homeConfigurations.darwin.config.systemd.user.timers ? desktop-storage-notification);
            assert
              home.systemd.user.services.desktop-storage-notification.Unit.Requisite == [
                "graphical-session.target"
              ];
            pkgs.runCommand "storage-notification-check"
              {
                nativeBuildInputs = [
                  pkgs.python3
                  pkgs.bash
                  pkgs.coreutils
                  pkgs.util-linux
                ];
              }
              ''
                python3 -B ${self}/tests/storage-notification.py
                touch "$out"
              '';
          steamvrToolsCheck = mkScriptCheck system "steamvr-tools" "tests/steamvr-tools.sh";
          remoteDevCheck =
            let
              pkgs = mkPkgs system;
              desktop = self.nixosConfigurations.desktop.config;
              home = self.homeConfigurations.desktop.config;
              sunshine = desktop.services.sunshine;
            in
            assert sunshine.enable && !sunshine.openFirewall && !sunshine.capSysAdmin;
            assert sunshine.settings.capture == "wlr";
            assert !(builtins.elem "-DSUNSHINE_ENABLE_CUDA:BOOL=FALSE" sunshine.package.cmakeFlags);
            assert sunshine.settings.system_tray == "disabled";
            assert
              desktop.systemd.user.services.sunshine.environment.LD_LIBRARY_PATH == "/run/opengl-driver/lib";
            assert sunshine.settings.origin_web_ui_allowed == "pc";
            assert !(builtins.elem 47990 desktop.networking.firewall.interfaces.tailscale0.allowedTCPPorts);
            assert desktop.boot.kernel.sysctl."net.ipv4.ip_local_reserved_ports" == "47984-48010";
            assert desktop.users.users.see2et.linger;
            assert !home.programs.zellij.enable;
            assert self.homeConfigurations.wsl.config.programs.zellij.enable;
            pkgs.runCommand "remote-development-check"
              {
                nativeBuildInputs = [
                  pkgs.python3
                  pkgs.bash
                  pkgs.fzf
                ];
                HERDR_BIN = "${inputs.herdr.packages.${system}.default}/bin/herdr";
              }
              ''
                export HOME="$TMPDIR"
                export XDG_CONFIG_HOME="$TMPDIR/config"
                export XDG_STATE_HOME="$TMPDIR/state"
                HERDR_CONFIG_PATH=${./home/desktop/dotfiles/herdr/config.toml} "$HERDR_BIN" config check
                python3 ${self}/tests/herdr-home.py
                python3 ${self}/tests/home-preview.py
                touch "$out"
              '';
          dmsCodexUsageCheck =
            let
              pkgs = mkPkgs system;
              dmsCodexUsage = import ./home/desktop/dms/codex-usage.nix { inherit pkgs; };
            in
            pkgs.runCommand "dms-codex-usage-check" { nativeBuildInputs = [ pkgs.gnugrep ]; } ''
              ${dmsCodexUsage}/bin/dms-codex-usage --self-test | grep -Fx 'dms-codex-usage self-test: ok'
              touch "$out"
            '';
          dmsSecurityCheck =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "dms-security"
              {
                nativeBuildInputs = with pkgs; [
                  binutils
                  coreutils
                  gnugrep
                ];
              }
              ''
                lock_qml="${dmsPackage}/share/quickshell/dms/Modules/Lock/Lock.qml"
                lock_content_qml="${dmsPackage}/share/quickshell/dms/Modules/Lock/LockScreenContent.qml"
                pam_qml="${dmsPackage}/share/quickshell/dms/Modules/Lock/Pam.qml"
                dms_service_qml="${dmsPackage}/share/quickshell/dms/Services/DMSService.qml"
                idle_service_qml="${dmsPackage}/share/quickshell/dms/Services/IdleService.qml"
                session_service_qml="${dmsPackage}/share/quickshell/dms/Services/SessionService.qml"
                settings_spec_js="${dmsPackage}/share/quickshell/dms/Common/settings/SettingsSpec.js"
                wrapped_bin="${dmsPackage}/bin/.dms-wrapped"

                test "$(grep -c 'function unlock()' "$lock_qml")" -eq 1
                ! grep -n 'forceReset' "$lock_qml"
                ! grep -n 'loginctl\.unlock' "$dms_service_qml"
                ! strings "$wrapped_bin" | grep -F 'loginctl.unlock'
                grep -F 'config: "dankshell"' "$pam_qml"
                grep -F 'configDirectory: "/etc/pam.d"' "$pam_qml"
                ! grep -E 'SettingsData\.lock(PamPath|U2fPamPath|PamExternallyManaged|PamInline)' "$pam_qml"
                ! grep -F 'userPamDir' "$pam_qml"
                ! grep -F 'resolve-lock' "$pam_qml"
                ! grep -F 'lockComponent' "$lock_qml" "$idle_service_qml"
                ! grep -F 'customPowerActionLock' "$lock_qml" "$settings_spec_js"
                ! grep -F 'handleLoginctlCustomLock' "$lock_qml"
                ! grep -F 'SettingsData.loginctlLockIntegration' "$lock_qml" "$session_service_qml"
                ! grep -F 'loginctl.lockerReady' "$lock_content_qml"
                ! grep -E 'loginctl\.(setLockBeforeSuspend|setSleepInhibitorEnabled)' "$session_service_qml"
                grep -F 'SETTINGS_PROTECTED_KEY' "${dmsPackage}/share/quickshell/dms/DMSShellIPC.qml"
                ! strings "$wrapped_bin" | grep -E 'loginctl\.(setLockBeforeSuspend|setSleepInhibitorEnabled|lockerReady)'

                touch "$out"
              '';
          codexPluginsCheck =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "codex-plugins-check"
              {
                nativeBuildInputs = [ pkgs.python3 ];
                CODEX_BIN = "${inputs.codex-cli-nix.packages.${system}.codex}/bin/codex";
              }
              ''
                export PYTHONDONTWRITEBYTECODE=1
                python3 ${self}/tests/codex-plugins.py
                touch "$out"
              '';
        in
        {
          formatting = mkFormattingCheck system;
          repo-policy = repoPolicyCheck;
          rebuild-helper =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "rebuild-helper"
              {
                nativeBuildInputs = [
                  pkgs.git
                  pkgs.python3
                ];
              }
              ''
                cd ${self}
                bash tests/rebuild-helper.sh
                touch "$out"
              '';
          antidote-cache = antidoteCacheCheck;
          neovim =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "neovim-config-check" { nativeBuildInputs = [ pkgs.neovim ]; } ''
              export HOME="$TMPDIR"
              cd ${self}
              nvim --headless -u NONE -l tests/neovim.lua
              touch "$out"
            '';
          pi-extensions =
            let
              pkgs = mkPkgs system;
            in
            pkgs.runCommand "pi-extensions-offline-tests"
              {
                nativeBuildInputs = [
                  pkgs.python3
                  pkgs.git
                ];
              }
              ''
                export HOME="$TMPDIR"
                export PYTHONDONTWRITEBYTECODE=1
                python3 ${self}/tests/pi-extensions.py
                python3 ${self}/packages/pi-extensions/test-mcp.py
                touch "$out"
              '';
        }
        // nixpkgs.lib.optionalAttrs (system == linuxSystem) {
          codex-plugins = codexPluginsCheck;
          skills-audit = skillsAuditCheck;
          storage-notification = storageNotificationCheck;
          dms-security = dmsSecurityCheck;
          dms-codex-usage = dmsCodexUsageCheck;
          dms-emoji-launcher = import ./home/desktop/dms/emoji-launcher.nix {
            pkgs = mkPkgs system;
          };
          dms-shell-policy = dmsShellPolicyCheck;
          niri-pip-workspace-follower = niriPipWorkspaceFollowerCheck;
          steamvr-tools = steamvrToolsCheck;
          remote-development = remoteDevCheck;
          bb-config = bbCheck;
        }
      );

      formatter = forAllSystems mkFormatter;

      # Build/run the configured Pi without activating a system generation.
      packages.${darwinSystem} = {
        agy = (mkPkgs darwinSystem).callPackage ./packages/agy { };
        bb-desktop = (mkPkgs darwinSystem).callPackage ./packages/bb-desktop { };
        update-pi-extensions = import ./pi-extensions {
          pkgs = mkPkgs darwinSystem;
        };
        pi = builtins.head (
          builtins.filter (
            p: nixpkgs.lib.hasPrefix "pi-configured-" (p.name or "")
          ) self.homeConfigurations.darwin.config.home.packages
        );
      };
      packages.${linuxSystem} = {
        bb = (mkPkgs linuxSystem).callPackage ./packages/bb { };
        bb-desktop = (mkPkgs linuxSystem).callPackage ./packages/bb-desktop { };
        agy = (mkPkgs linuxSystem).callPackage ./packages/agy { };
        update-pi-extensions = import ./pi-extensions {
          pkgs = mkPkgs linuxSystem;
        };
        pi = builtins.head (
          builtins.filter (
            p: nixpkgs.lib.hasPrefix "pi-configured-" (p.name or "")
          ) self.homeConfigurations.desktop.config.home.packages
        );
        herdr = inputs.herdr.packages.${linuxSystem}.default;
        herdr-home =
          let
            home = self.homeConfigurations.desktop.config;
          in
          builtins.head (builtins.filter (p: (p.name or "") == "herdr-home") home.home.packages);
        home-preview = builtins.head (
          builtins.filter (
            p: (p.name or "") == "home-preview"
          ) self.nixosConfigurations.desktop.config.environment.systemPackages
        );
      };
    };
}
