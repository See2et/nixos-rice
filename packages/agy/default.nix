{ pkgs }:
let
  inherit (pkgs.stdenv) hostPlatform;
  version = "1.6.4";
  release = "${version}-4620199824064512";
  sources = {
    x86_64-linux = {
      archive = "linux-x64/cli_linux_x64.tar.gz";
      hash = "sha512-7FhEwxMM14uczbEOyb9vbslgkztMw+/nwjxqgLRjVZHSpLPMnY4lxa/gtgrd3KNFLL6mcRK63kLwkkCtXh0ycg==";
    };
    aarch64-darwin = {
      archive = "darwin-arm/cli_mac_arm64.tar.gz";
      hash = "sha512-4lD9+7cgNJnmbxUWZoN4pCaVzkUAgIz8K+1XFXnA9WfWb9eRjGB4ICFoVkLPSsHMs3H4eF5bPGm26pe2tDwx6Q==";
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
