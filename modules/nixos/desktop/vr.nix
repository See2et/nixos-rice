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

  # WiVRn is reachable from the headset LAN connected to the Desktop Ethernet port.
  networking.firewall.interfaces.enp12s0 = {
    allowedTCPPorts = [ 9757 ];
    allowedUDPPorts = [ 9757 ];
  };

  environment = {
    systemPackages = [ vrchatWivrn ];
    pathsToLink = [ "/share/wivrn" ];
  };

  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;
}
