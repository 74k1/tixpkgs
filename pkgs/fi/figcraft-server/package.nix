{
  lib,
  rustPlatform,
  figcraft,
}:

# The server ships from the same workspace and lockfile as the app, so it reuses
# the app's source, patches and vendored crates. The version is inherited, so
# bumping `figcraft` keeps this package current.
rustPlatform.buildRustPackage {
  pname = "figcraft-server";
  inherit (figcraft)
    version
    src
    postPatch
    cargoDeps
    ;

  cargoBuildFlags = [
    "-p"
    "figcraft-server"
  ];

  doCheck = false;

  meta = {
    description = "Collaboration server for FigCraft: stored files, share links and live sessions";
    homepage = "https://github.com/storytold/figcraft/blob/main/docs/server.md";
    changelog = "https://github.com/storytold/figcraft/releases/tag/v${figcraft.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "figcraft-server";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
}
