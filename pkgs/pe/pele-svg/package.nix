{
  lib,
  stdenv,
  fetchurl,
  quickjs,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pele-svg";
  version = "1.13.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/pele/-/pele-${finalAttrs.version}.tgz";
    hash = "sha512-Ie8UKY9x00MsuR3jO6AzUwzK2Z6MIV3Tf4EDdITiuk8Uaz8K7g0R082WqsqNaSU8DdgkrRvZThzhit83mi/uiw==";
  };

  nativeBuildInputs = [ quickjs ];

  # Upstream ships only the library. main.js reads Mermaid text from stdin and writes SVG to stdout.
  buildPhase = ''
    runHook preBuild
    cp ${./main.js} main.js
    qjsc -o pele-svg main.js
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 pele-svg -t $out/bin
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Render Mermaid diagrams to SVG with Pele";
    homepage = "https://github.com/obsidianmd/pele";
    changelog = "https://github.com/obsidianmd/pele/releases/tag/${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      isc # Lucide icons
    ];
    mainProgram = "pele-svg";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
