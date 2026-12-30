{ inputs, pkgs, ... }:

let
  # The Desktop XR overlay tracks commits. The PICO client needs a tagged release.
  releasePkgs = inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  xrizerPath = "${releasePkgs.xrizer}/lib/xrizer";
  wivrnRelease = releasePkgs.wivrn.override {
    cudaSupport = true;
    ovrCompatSearchPaths = xrizerPath;
  };
  clientApk = pkgs.fetchurl {
    url = "https://github.com/WiVRn/WiVRn/releases/download/v${wivrnRelease.version}/WiVRn-release.apk";
    hash = "sha256-9zWl2gsixifJvLuuW4mZZBzTtQBqfZGUNabQ7RySGac=";
  };
  wivrn = wivrnRelease.overrideAttrs (oldAttrs: {
    postPatch = (oldAttrs.postPatch or "") + ''
      substituteInPlace dashboard/wivrn_server.cpp \
        --replace-fail 'QApplication::arguments().mid(1)' \
                       'QStringList{"--no-manage-active-runtime"} + QApplication::arguments().mid(1)'
      # Fit UDP video shards inside Tailscale's 1280-byte MTU without IP fragmentation.
      substituteInPlace common/wivrn_packets.h \
        --replace-fail 'inline static const size_t max_payload_size = 1400;' \
                       'inline static const size_t max_payload_size = 1100;'
    '';
    postInstall = (oldAttrs.postInstall or "") + ''
      install -Dm644 ${clientApk} "$out/share/wivrn/WiVRn-release.apk"
    '';
  });
  # Proton reads a registry before honoring VR_OVERRIDE, even on fresh Steam profiles.
  protonOpenvrPaths = pkgs.writeText "wivrn-openvrpaths.vrpath" (
    builtins.toJSON {
      jsonid = "vrpathreg";
      version = 1;
      runtime = [ xrizerPath ];
      config = [ ];
      log = [ ];
      external_drivers = null;
    }
  );
  # shortcut: assumes primary desktop user see2et is UID 1000; update if UID becomes configurable
  vrchatCgroupRel = "user.slice/user-1000.slice/user@1000.service/vrchat.slice";
  vrchatWivrn = pkgs.writeShellApplication {
    name = "vrchat-wivrn";
    text = ''
      if [ "$#" -eq 0 ]; then
        echo 'Set the VRChat Steam launch options to /run/current-system/sw/bin/vrchat-wivrn %command%.' >&2
        exit 2
      fi

      socket_dir="''${XDG_RUNTIME_DIR:?Start VRChat from the Desktop session}/wivrn"
      if [ ! -S "$socket_dir/comp_ipc" ]; then
        echo 'Start WiVRn and connect the headset before launching VRChat.' >&2
        exit 1
      fi

      export XR_RUNTIME_JSON=${wivrn}/share/openxr/1/openxr_wivrn.json
      export VR_OVERRIDE=${xrizerPath}
      export VR_PATHREG_OVERRIDE=${protonOpenvrPaths}
      export PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES=1
      export PRESSURE_VESSEL_FILESYSTEMS_RW="''${PRESSURE_VESSEL_FILESYSTEMS_RW:+$PRESSURE_VESSEL_FILESYSTEMS_RW:}$socket_dir"
      exec "$@"
    '';
  };
in
{
  services.wivrn = {
    enable = true;
    package = wivrn;
    autoStart = false;
    extraServerFlags = [ "--no-manage-active-runtime" ];
    steam.importOXRRuntimes = false;
  };

  # WiVRn is reachable from the headset LAN and Tailscale.
  networking.firewall.interfaces.enp12s0 = {
    allowedTCPPorts = [ 9757 ];
    allowedUDPPorts = [ 9757 ];
  };
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 9757 ];
    allowedUDPPorts = [ 9757 ];
  };

  environment = {
    systemPackages = [ vrchatWivrn ];
    pathsToLink = [ "/share/wivrn" ];
  };

  # Steam's pressure-vessel drops /etc/gai.conf; isolate VRChat's Steam scope into a dedicated slice.
  systemd.user.units."app-steam-app438100-.scope" = {
    overrideStrategy = "asDropin";
    text = ''
      [Scope]
      Slice=vrchat.slice
    '';
  };

  systemd.user.slices.vrchat = {
    description = "VRChat Steam scope slice (IPv4-only external egress)";
    wantedBy = [ "default.target" ];
  };

  systemd.services.vrchat-ipv4-only = {
    description = "Reject external IPv6 egress for VRChat cgroup so yt-dlp falls back to IPv4";
    wantedBy = [
      "multi-user.target"
      "firewall.service"
      "user@1000.service"
    ];
    after = [
      "firewall.service"
      "user@1000.service"
    ];
    partOf = [
      "firewall.service"
      "user@1000.service"
    ];
    path = [
      pkgs.iptables
      pkgs.coreutils
      pkgs.systemd
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "vrchat-ipv4-only-start" ''
        set -eu
        cgroup_rel="${vrchatCgroupRel}"
        cgroup_fs="/sys/fs/cgroup/$cgroup_rel"

        ip6tables -w -D OUTPUT -j vrchat-ipv4-only 2>/dev/null || true
        ip6tables -w -F vrchat-ipv4-only 2>/dev/null || true
        ip6tables -w -X vrchat-ipv4-only 2>/dev/null || true

        # Skip cleanly at early boot before user@1000.service starts.
        if ! [ -d "/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service" ]; then
          exit 0
        fi

        if ! [ -d "$cgroup_fs" ]; then
          systemctl --machine=see2et@.host --user daemon-reload 2>/dev/null || true
          systemctl --machine=see2et@.host --user start vrchat.slice 2>/dev/null || true
        fi

        for _ in $(seq 1 30); do
          [ -d "$cgroup_fs" ] && break
          sleep 0.2
        done

        if ! [ -d "$cgroup_fs" ]; then
          echo "vrchat.slice cgroup not found: $cgroup_fs" >&2
          exit 1
        fi

        ip6tables -w -N vrchat-ipv4-only
        ip6tables -w -A vrchat-ipv4-only -m cgroup --path "$cgroup_rel" -p tcp ! -d ::1/128 -j REJECT --reject-with tcp-reset
        ip6tables -w -A vrchat-ipv4-only -m cgroup --path "$cgroup_rel" ! -d ::1/128 -j REJECT --reject-with icmp6-adm-prohibited
        ip6tables -w -I OUTPUT 1 -j vrchat-ipv4-only
      '';
      ExecStop = pkgs.writeShellScript "vrchat-ipv4-only-stop" ''
        set -u
        ip6tables -w -D OUTPUT -j vrchat-ipv4-only 2>/dev/null || true
        ip6tables -w -F vrchat-ipv4-only 2>/dev/null || true
        ip6tables -w -X vrchat-ipv4-only 2>/dev/null || true
        exit 0
      '';
    };
  };

  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;
}
