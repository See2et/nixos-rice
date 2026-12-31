{ pkgs }:
let
  inherit (pkgs.stdenv) hostPlatform;
  version = "1.0.24.1047115588";
  # shortcut: upstream serves unversioned URLs; update version and hashes together when bumping.
  sources = {
    x86_64-linux = {
      platform = "linux";
      hash = "sha256-DfUjBIlJinOYP94/FnEGjoAb7iHvk/xk3G4YbJAvAVA=";
    };
    aarch64-darwin = {
      platform = "macos_silicon";
      hash = "sha256-opM0HOKm5L3n3eA6uff5TkoZgbdXjpASOGTqniLOcRc=";
    };
  };
  source = sources.${hostPlatform.system};
in
pkgs.stdenv.mkDerivation {
  pname = "gwscli";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://dl.google.com/workspace-cli/${source.platform}/gwscli";
    inherit (source) hash;
  };

  dontUnpack = true;
  dontBuild = true;
  # Static binary on Linux; preserve upstream code signature on macOS.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/gwscli/skills"
    install -m755 "$src" "$out/bin/gwscli"
    "$out/bin/gwscli" skills install --dir "$out/share/gwscli/skills"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test -f "$out/share/gwscli/skills/gwscli/SKILL.md"
    "$out/bin/gwscli" version | grep -Fx "gwscli version ${version}"
    runHook postInstallCheck
  '';

  meta = {
    description = "Google Workspace CLI and bundled agent skill";
    homepage = "https://dl.google.com/workspace-cli/README.md";
    license = pkgs.lib.licenses.unfree;
    platforms = builtins.attrNames sources;
    mainProgram = "gwscli";
  };
}
