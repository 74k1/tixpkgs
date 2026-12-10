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

let
  # craft-font-subset depends on the git crate harfbuzz-subset-sys. Its build.rs
  # compiles ../../src/harfbuzz-subset.cc from the root of the harfbuzz
  # repository, but the cargo vendor step keeps only the crate directory.
  harfbuzz = fetchFromGitHub {
    owner = "storytold";
    repo = "harfbuzz";
    rev = "f32ed1e548eaa8852bff47e49a90629a013a2faa";
    hash = "sha256-PlEbAy24wV10hgRVj5hNVA+x9f6nR6ltWKOPC2LTDZw=";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wordcraft";
  version = "0.21.0";

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "wordcraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Qos4vrmK4DX8ZWrdjS/Y64/DbUxWjj3WgOE62qlUkg8=";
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
    sed -i '/^egui_demo_lib = /d; /^egui_inspection = /d; /^egui_system_font_provider = /d; /^hayro = /d' Cargo.toml

    if ! grep -qF 'storytold/harfbuzz.git?rev=${harfbuzz.rev}#' Cargo.lock; then
      echo 'Cargo.lock uses another harfbuzz revision: update harfbuzz in package.nix' >&2
      exit 1
    fi
    substituteInPlace "$cargoDepsCopy"/source-git-*/harfbuzz-subset-sys-*/build.rs \
      --replace-fail '"../../src/harfbuzz-subset.cc"' '"${harfbuzz}/src/harfbuzz-subset.cc"'
  '';

  cargoHash = "sha256-a58tG5ymz3kNeEwjGXchuc43pWskIN+MD/ToOCoy9Rw=";

  cargoBuildFlags = [
    "-p"
    "wordcraft"
    "-p"
    "wordcraft-cli"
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
    install -Dm644 packaging/linux/ai.storyteller.wordcraft.desktop \
      $out/share/applications/ai.storyteller.wordcraft.desktop
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 \
        assets/app-icon/hicolor/$size\x$size/apps/ai.storyteller.wordcraft.png \
        $out/share/icons/hicolor/$size\x$size/apps/ai.storyteller.wordcraft.png
    done
  '';

  meta = {
    description = "Open-source, clean-room reimplementation of Microsoft Word in pure Rust";
    homepage = "https://github.com/storytold/wordcraft";
    changelog = "https://github.com/storytold/wordcraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "wordcraft";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
