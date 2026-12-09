{ pkgs }:
let
  version = "0.26.0";
in
pkgs.stdenv.mkDerivation {
  pname = "open-artifacts";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://registry.npmjs.org/@openartifactsai/cli/-/cli-${version}.tgz";
    hash = "sha256-7+Oq2YXYeVay4wPnQjcoVrWANOgzZYQouafVYdb0Paw=";
  };

  sourceRoot = "package";
  nativeBuildInputs = [ pkgs.makeWrapper ];
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/open-artifacts/skill"
    cp -R . "$out/share/open-artifacts/skill/"
    makeWrapper ${pkgs.nodejs_24}/bin/node "$out/bin/open-artifacts" \
      --add-flags "$out/share/open-artifacts/skill/scripts/open-artifacts.mjs"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME="$TMPDIR/oa-home"
    export OPEN_ARTIFACTS_HOME="$TMPDIR/oa-state"
    mkdir -p "$HOME" "$OPEN_ARTIFACTS_HOME"
    test -f "$out/share/open-artifacts/skill/SKILL.md"
    "$out/bin/open-artifacts" --version
    runHook postInstallCheck
  '';

  meta = {
    description = "Local Open Artifacts daemon, CLI, MCP server, and agent skill";
    homepage = "https://github.com/openartifactsai/open-artifacts";
    license = pkgs.lib.licenses.asl20;
    platforms = pkgs.lib.platforms.unix;
    mainProgram = "open-artifacts";
  };
}
