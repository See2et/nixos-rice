# Common packages shared across all platforms
# Platform-specific packages (wl-clipboard, xclip, libnotify) belong in home/linux
{
  pkgs,
  rustToolchain,
  inputs,
  opencodePackage,
  ...
}:
let
  agy = pkgs.callPackage ../../packages/agy { };
  claudeCode = pkgs.callPackage ../../packages/claude-code { };
  gwscli = pkgs.callPackage ../../packages/gwscli { };
  open-artifacts = pkgs.callPackage ../../packages/open-artifacts { };
  pencil-cli = pkgs.callPackage ../../packages/pencil-cli { };
  vite-plus = pkgs.callPackage ../../packages/vite-plus { };
  python-debug = pkgs.python3.withPackages (ps: [ ps.debugpy ]);
in
{
  xdg.configFile."vite-plus/config.json".source = ../../packages/vite-plus/config.json;

  home.packages =
    (with pkgs; [
      python-debug
      (writeShellScriptBin "python-debugpy" ''
        exec "${python-debug}/bin/python" "$@"
      '')
      basedpyright
      ruff
      zsh
      gcc
      zip
      unzip
      cargo
      clippy
      biome
      rust-analyzer
      lua-language-server
      typescript-language-server
      yaml-language-server
      taplo
      omnisharp-roslyn
      tre-command
      lsd
      nixfmt
      nixd
      gh
      ghq
      lazygit
      agy
      claudeCode
      zenn-cli
      peco
      zoxide
      nodejs_24
      bun
      pnpm
      yarn
      deno
      uv
      fastfetch
      tree-sitter
      yt-dlp
      poppler-utils
      (tesseract.override { enableLanguages = [ "eng" ]; })
      ripgrep
      jq
      fd
      ffmpeg
      tinymist
      typst
      websocat
      fzf
      markdownlint-cli2
      (lib.hiPrio textlint)
      yubikey-manager
      wget
      openssl
      pkg-config
    ])
    ++ [
      rustToolchain
      inputs.ax.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.codex
      opencodePackage
      gwscli
      open-artifacts
      pencil-cli
      vite-plus
    ];
}
