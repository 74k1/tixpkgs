{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  imagemagick,
  makeDesktopItem,
  makeWrapper,
  alsa-lib,
  curl,
  dbus,
  ffmpeg,
  libGL,
  libx11,
  libxcursor,
  libxfixes,
  libxi,
  sqlite,
  xdg-utils,
  zenity,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "umoupen";
  version = "0.9.67";

  src = fetchurl {
    url = "https://github.com/umousoft/umoupen-releases/releases/download/v${finalAttrs.version}/Umoupen-linux-x86_64.tar.gz";
    hash = "sha256-CoMMs2klQxPgMpClY1MBCce75Pqi1bVe5pw4GIoDWKU=";
  };

  # The tarball contains no icon.
  icon = fetchurl {
    url = "https://umoupen.app/icon.png";
    hash = "sha256-oQfrSibElvHJLHprZx8P51McRm7PLYVcxQwGUwab/lI=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    libGL
    libx11
    libxcursor
    libxfixes
    libxi
  ];

  # Loaded with dlopen.
  runtimeDependencies = map lib.getLib [
    curl
    dbus
    sqlite
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 Umoupen $out/bin/umoupen
    wrapProgram $out/bin/umoupen \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --suffix PATH : ${
        lib.makeBinPath [
          xdg-utils
          zenity
        ]
      }

    mkdir -p $out/share/icons/hicolor/512x512/apps
    magick ${finalAttrs.icon} -resize 512x512 $out/share/icons/hicolor/512x512/apps/umoupen.png

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "umoupen";
      desktopName = "Umoupen";
      comment = "Animate and draw";
      exec = "umoupen %F";
      icon = "umoupen";
      startupWMClass = "Umoupen";
      categories = [
        "Graphics"
        "2DGraphics"
        "RasterGraphics"
        "VectorGraphics"
      ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Drawing and animation program with vector and raster layers";
    homepage = "https://umoupen.app";
    downloadPage = "https://umoupen.app/download/linux/";
    changelog = "https://github.com/umousoft/umoupen-releases/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ _74k1 ];
    mainProgram = "umoupen";
    platforms = [ "x86_64-linux" ];
  };
})
