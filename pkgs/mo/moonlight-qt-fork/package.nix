{
  stdenv,
  lib,
  fetchFromGitHub,
  nix-update-script,
  qt6,
  pkg-config,
  python3,
  vulkan-headers,
  SDL2,
  SDL2_ttf,
  ffmpeg,
  libopus,
  libplacebo,
  openssl,
  alsa-lib,
  libpulseaudio,
  libva,
  libvdpau,
  libxcb,
  libxkbcommon,
  wayland,
  libdrm,
  linuxPackages,
  pipewire,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "moonlight-qt-fork";
  version = "6.5.12";

  src = fetchFromGitHub {
    owner = "qiin2333";
    repo = "moonlight-qt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-imzF6XnOOJ5YGpkBJ4tOAv6kFLrO5IYQVfQYKBOt6Zo=";
    fetchSubmodules = true;
  };

  patches = [
    ./fix-async-loader.patch
  ];

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    pkg-config
    python3
    vulkan-headers
  ];

  buildInputs = [
    SDL2
    SDL2_ttf
    ffmpeg
    libopus
    libplacebo
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libpulseaudio
    libva
    libvdpau
    libxcb
    libxkbcommon
    pipewire
    qt6.qtwayland
    wayland
    libdrm
  ];

  env.CI_VERSION = finalAttrs.version;

  qmakeFlags = [ "CONFIG+=disable-prebuilts" ];

  qtWrapperArgs = lib.optionals stdenv.hostPlatform.isLinux [
    "--suffix PATH : ${linuxPackages.usbip}/bin"
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir $out/Applications $out/bin
    mv app/Moonlight.app $out/Applications
    ln -s $out/Applications/Moonlight.app/Contents/MacOS/Moonlight $out/bin/moonlight
  '';

  # Qt Multimedia dlopens libpipewire at runtime for audio capture.
  # Since nothing links against it directly, Nix doesn't add its lib
  # path to RPATH. Add it manually so the PipeWire backend can load.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath ${pipewire}/lib $out/bin/.moonlight-wrapped
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "GameStream client for PCs (qiin2333 fork with enhanced streaming features)";
    homepage = "https://github.com/qiin2333/moonlight-qt";
    changelog = "https://github.com/qiin2333/moonlight-qt/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.all;
    mainProgram = "moonlight";
  };
})
