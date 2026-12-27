{
  lib,
  stdenvNoCC,
  bun,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
}:

let
  version = "0.1.182";
  src = fetchFromGitHub {
    owner = "thunderbird";
    repo = "thunderbolt";
    tag = "v${version}";
    hash = "sha256-O8VeRO6dG52IPcWQSHsO9vJbbewnX0x3foFL0V/UQMk=";
  };
in

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "thunderbolt-cli";
  inherit version;

  inherit src;

  cliNodeModules = stdenvNoCC.mkDerivation {
    pname = "thunderbolt-cli-node-modules";
    inherit version;
    src = src;
    sourceRoot = "${src.name}/cli";

    impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
      "GIT_PROXY_COMMAND"
      "SOCKS_SERVER"
    ];

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;
    dontFixup = true;
    dontPatchShebangs = true;

    buildPhase = ''
      runHook preBuild

      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      bun install --frozen-lockfile --no-progress

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -R node_modules $out

      runHook postInstall
    '';

    outputHash = "sha256-Pj8GSXUlwS+gjQUALab5azYcnLtRchj8jHuaxk37eyE=";
    outputHashMode = "recursive";
  };

  sourceRoot = "${src.name}/cli";

  nativeBuildInputs = [
    bun
    writableTmpDirAsHomeHook
  ];

  configurePhase = ''
    runHook preConfigure

    cp -R ${finalAttrs.cliNodeModules} node_modules
    chmod -R u+rwX node_modules
    # Shared code under ../shared/ resolves bare imports from the repo root.
    chmod u+w ..
    ln -s "$PWD/node_modules" ../node_modules

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    bun build --compile --minify --sourcemap src/index.ts --outfile dist/thunderbolt

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp dist/thunderbolt $out/bin/thunderbolt
    chmod +x $out/bin/thunderbolt

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Thunderbolt CLI — a portable, single-binary terminal coding agent";
    homepage = "https://thunderbolt.io";
    license = lib.licenses.mpl20;
    mainProgram = "thunderbolt";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.linux;
  };
})