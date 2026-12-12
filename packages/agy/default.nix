{ pkgs }:
let
  inherit (pkgs.stdenv) hostPlatform;
  version = "1.5.29";
  release = "${version}-4984632496750592";
  sources = {
    x86_64-linux = {
      archive = "linux-x64/cli_linux_x64.tar.gz";
      hash = "sha512-wajaovuop+A9IoHFJL9I/4922D2Pkbjdok2WOLkT7tPJioO8ey0+RsooXOkIvDY6wNBDMqN7U/+iS6uYn4ksJg==";
    };
    aarch64-darwin = {
      archive = "darwin-arm/cli_mac_arm64.tar.gz";
      hash = "sha512-Ji8uqt2Xq/J9J6MTJAyDoFF56hkEyFq5RU2MDaE+xP9dxA19Hgzn6hWIBcjBxcasV7VzYRmdEfTs5hiyPaWQtQ==";
    };
  };
  source = sources.${hostPlatform.system};
in
pkgs.stdenv.mkDerivation {
  pname = "antigravity-cli";
  inherit version;
  src = pkgs.fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${release}/${source.archive}";
    inherit (source) hash;
  };
  sourceRoot = ".";
  nativeBuildInputs = pkgs.lib.optionals hostPlatform.isLinux [ pkgs.autoPatchelfHook ];
  buildInputs = pkgs.lib.optionals hostPlatform.isLinux [ pkgs.stdenv.cc.cc.lib ];
  # Preserve the upstream macOS code signature.
  dontStrip = hostPlatform.isDarwin;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    install -m755 antigravity "$out/bin/agy"
    runHook postInstall
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME="$TMPDIR/agy-home"
    mkdir -p "$HOME"
    "$out/bin/agy" --version
    "$out/bin/agy" acp --help
    runHook postInstallCheck
  '';
  meta = {
    description = "Google Antigravity CLI with ACP support";
    homepage = "https://antigravity.google";
    license = pkgs.lib.licenses.unfree;
    platforms = builtins.attrNames sources;
    mainProgram = "agy";
  };
}
