{
  config,
  pkgs,
  ...
}:
let
  cargoConfigFormat = pkgs.formats.toml { };
  cargoConfig = cargoConfigFormat.generate "cargo-config.toml" {
    build = {
      rustc-wrapper = "${pkgs.sccache}/bin/sccache";
    };
    profile.dev = {
      debug = "line-tables-only";
    };
  };

  rustTargetCleanup = pkgs.writeShellApplication {
    name = "desktop-rust-target-cleanup";
    runtimeInputs = [
      pkgs.cargo-sweep
      pkgs.coreutils
      pkgs.findutils
      pkgs.util-linux
    ];
    text = builtins.readFile ./scripts/rust-target-cleanup.sh;
  };
in
{
  home.packages = [
    pkgs.sccache
    pkgs.cargo-sweep
    rustTargetCleanup
  ];

  home.file.".cargo/config.toml".source = cargoConfig;

  home.sessionVariables = {
    SCCACHE_CACHE_SIZE = "15G";
    SCCACHE_DIR = "${config.xdg.cacheHome}/sccache";
  };

  systemd.user.services.desktop-rust-target-cleanup = {
    Unit = {
      Description = "Clean stale Rust target directories (including bb-factory worktrees)";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${rustTargetCleanup}/bin/desktop-rust-target-cleanup";
      Nice = 19;
      IOSchedulingClass = "idle";
      TimeoutStartSec = "30min";
    };
  };

  systemd.user.timers.desktop-rust-target-cleanup = {
    Unit = {
      Description = "Periodically clean stale Rust target directories";
    };
    Timer = {
      OnBootSec = "15min";
      OnUnitActiveSec = "2h";
      Persistent = true;
      Unit = "desktop-rust-target-cleanup.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
