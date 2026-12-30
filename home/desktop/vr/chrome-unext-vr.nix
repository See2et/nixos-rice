{
  lib,
  pkgs,
  wivrnPackage,
  ...
}:
let
  isX86_64 = pkgs.stdenv.hostPlatform.isx86_64;

  # Chromium 161+ includes NixOS/NVIDIA paths in the Linux XR sandbox hook,
  # allowing WebXR over WiVRn without --no-sandbox.
  googleChromeBeta = pkgs.google-chrome.overrideAttrs (old: {
    pname = "google-chrome-beta";
    version = "161.0.8219.4";
    src = pkgs.fetchurl {
      url = "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-beta/google-chrome-beta_161.0.8219.4-1_amd64.deb";
      hash = "sha256-1AXqNAnE6nBOXUI64y1MW7fV8+VrmkhWD7d+fMZciWQ=";
    };
    installPhase =
      builtins.replaceStrings
        [
          "appname=chrome"
          "dist=stable"
          "com.google.Chrome.desktop"
        ]
        [
          "appname=chrome-beta"
          "dist=beta"
          "com.google.Chrome.beta.desktop"
        ]
        old.installPhase;
    postInstall = "";
  });

  chromeUnextVr = pkgs.writeShellApplication {
    name = "chrome-unext-vr";
    text = ''
      export XR_RUNTIME_JSON=${wivrnPackage}/share/openxr/1/openxr_wivrn.json
      profile_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/chrome-unext-vr"
      if [ "$#" -eq 0 ]; then
        set -- "https://video.unext.jp"
      fi
      exec ${googleChromeBeta}/bin/google-chrome-beta \
        --user-data-dir="$profile_dir" \
        --ozone-platform=wayland \
        --use-gl=angle \
        --use-angle=gl \
        --disable-accelerated-video-decode \
        --enable-features=OpenXR \
        "$@"
    '';
  };
in
{
  home.packages = lib.optionals isX86_64 [
    chromeUnextVr
  ];
}
