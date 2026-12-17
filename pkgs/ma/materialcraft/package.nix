{
  lib,
  rustPlatform,
  autoPatchelfHook,
  stdenv,
  dbus,
  fetchFromGitHub,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  vulkan-loader,
  wayland,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "materialcraft";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "materialcraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nISD1zsguI/gt6gaCTnls9xXtbvyOVym5pTMwSWQpBM=";
  };

  buildInputs = [
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    stdenv.cc.cc.lib
  ];

  nativeBuildInputs = [ autoPatchelfHook ];

  postPatch = ''
    # Drop the [patch.crates-io] entries that Cargo.lock lists as unused: they are not vendored.
    sed -i -E '/^(egui_demo_lib|egui_extras|egui_inspection|egui_system_font_provider|hayro|hayro-cmap|hayro-interpret|hayro-jbig2|hayro-postscript|hayro-syntax|krilla|vello_common|vello_cpu) = \{ git = /d' Cargo.toml
  '';

  cargoHash = "sha256-zJz+RTukZTlA9Rcg9wzc29ozcnjvZh04O/fZyTGmoBo=";

  cargoBuildFlags = [
    "-p"
    "materialcraft"
    "-p"
    "materialcraft-cli"
  ];

  doCheck = false;

  runtimeDependencies = [
    libx11
    libxcb
    libxcursor
    libxi
    dbus.lib
    libxkbcommon
    libxrandr
    vulkan-loader
    wayland
  ];

  postInstall = ''
    install -Dm644 packaging/linux/ai.storyteller.materialcraft.desktop \
      $out/share/applications/ai.storyteller.materialcraft.desktop
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 \
        assets/app-icon/hicolor/$size\x$size/apps/ai.storyteller.materialcraft.png \
        $out/share/icons/hicolor/$size\x$size/apps/ai.storyteller.materialcraft.png
    done
  '';

  meta = {
    description = "Open-source, node-based material designer in pure Rust";
    homepage = "https://github.com/storytold/materialcraft";
    changelog = "https://github.com/storytold/materialcraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "materialcraft";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
