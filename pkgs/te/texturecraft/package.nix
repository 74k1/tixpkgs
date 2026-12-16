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
  pname = "texturecraft";
  version = "0.7.3";

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "texturecraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-np74KHJFUs8cCqsmc/Hrplf/zzU9588qodGg0kmmjB8=";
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

  cargoHash = "sha256-mn73LzdzgBW7WFzehKvlZWJEomwYI+IOMZvw4+SI+t4=";

  cargoBuildFlags = [
    "-p"
    "texturecraft"
    "-p"
    "texturecraft-cli"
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
    install -Dm644 packaging/linux/ai.storyteller.texturecraft.desktop \
      $out/share/applications/ai.storyteller.texturecraft.desktop
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 \
        assets/app-icon/hicolor/$size\x$size/apps/ai.storyteller.texturecraft.png \
        $out/share/icons/hicolor/$size\x$size/apps/ai.storyteller.texturecraft.png
    done
  '';

  meta = {
    description = "Open-source 3D texture painting workflow in pure Rust";
    homepage = "https://github.com/storytold/texturecraft";
    changelog = "https://github.com/storytold/texturecraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "texturecraft";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
