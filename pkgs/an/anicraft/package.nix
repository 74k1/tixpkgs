{
  lib,
  rustPlatform,
  alsa-lib,
  autoPatchelfHook,
  pkg-config,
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
  pname = "anicraft";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "anicraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JhWzrIZqcC3V76BDP7buBBLnT/h+AQFbyY/kmCqYWVo=";
  };

  buildInputs = [
    alsa-lib
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    stdenv.cc.cc.lib
  ];

  nativeBuildInputs = [
    autoPatchelfHook
    pkg-config
  ];

  cargoHash = "sha256-dDw0+exdRF/7/WZBb9+2mF6Vsc8Zvi+CMwmuQrKcgq0=";

  cargoBuildFlags = [
    "-p"
    "anicraft"
    "-p"
    "anicraft-cli"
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
    install -Dm644 packaging/linux/ai.storyteller.anicraft.desktop \
      $out/share/applications/ai.storyteller.anicraft.desktop
    for size in 16 24 32 48 64 128 256 512; do
      install -Dm644 \
        assets/app-icon/hicolor/$size\x$size/apps/ai.storyteller.anicraft.png \
        $out/share/icons/hicolor/$size\x$size/apps/ai.storyteller.anicraft.png
    done
  '';

  meta = {
    description = "Open-source 2D animation editor in pure Rust";
    homepage = "https://github.com/storytold/anicraft";
    changelog = "https://github.com/storytold/anicraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "anicraft";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
