{
  aws-lc,
  cacert,
  fetchFromGitHub,
  fetchYarnDeps,
  lib,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  pkg-config,
  rustPlatform,
  stdenvNoCC,
  yarnBuildHook,
  yarnConfigHook,
}:
let
  version = "17.0.0";

  src = fetchFromGitHub {
    owner = "jhaals";
    repo = "yopass";
    rev = version;
    hash = "sha256-CJR0ewpoGZCkEVi9urHBGBv1gSdgSDW5sN47inURQrA=";
  };

  website = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "yopass-website";
    inherit version;

    src = src + "/website";

    yarnOfflineCache = fetchYarnDeps {
      yarnLock = "${finalAttrs.src}/yarn.lock";
      hash = "sha256-uEClxMlVoO/5WH0U+OqiHwizK4qNqqGJ/UCAiqKMxE4=";
    };

    nativeBuildInputs = [
      nodejs
      yarnBuildHook
      yarnConfigHook
    ];

    installPhase = ''
      runHook preInstall

      mv dist $out

      runHook postInstall
    '';
  });

  cli = rustPlatform.buildRustPackage {
    pname = "yopass-cli";
    inherit version src;

    cargoRoot = "cli";
    buildAndTestSubdir = "cli";
    cargoLock.lockFile = src + "/cli/Cargo.lock";

    # Integration tests in cli/tests/ require Go and the website's OpenPGP.js.
    cargoTestFlags = [ "--bins" ];
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  inherit version src;
  pname = "yopass";

  cargoRoot = "server";
  buildAndTestSubdir = "server";
  cargoLock.lockFile = src + "/server/Cargo.lock";

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeCheckInputs = [ cacert ];

  env.YOPASS_VERSION = version;

  # Integration tests in server/tests/ require the Go server, Redis, or Memcached.
  cargoTestFlags = [ "--lib" ];

  postInstall = ''
    ln -s ${cli}/bin/yopass $out/bin/yopass
    wrapProgram $out/bin/yopass-server \
      --add-flags "--asset-path ${website}"
  '';

  meta = {
    description = "Secure sharing of secrets, passwords and files";
    homepage = "https://github.com/jhaals/yopass";
    changelog = "https://github.com/jhaals/yopass/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ _74k1 ];
    mainProgram = "yopass";
    platforms = lib.platforms.unix;
  };

  passthru = {
    inherit cli website;
    updateScript = nix-update-script { extraArgs = [ "--subpackage=website" ]; };
  };
})
