{
  lib,
  stdenv,
  dbus,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  vulkan-loader,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "texturecraft-bin";
  version = "0.7.4";

  src = fetchurl {
    url = "https://github.com/storytold/texturecraft/releases/download/v${finalAttrs.version}/texturecraft-${finalAttrs.version}-linux-${stdenv.hostPlatform.parsed.cpu.name}.deb";
    hash =
      {
        x86_64-linux = "sha256-iPuuk9RelOt4RIWNYOQGHLuNXBJVusukWiI3sPs6gSc=";
        aarch64-linux = "sha256-gBNFKvZXvBPYYDqYGyVOcASWXJS/4zl853JN9LlN75o=";
      }
      .${stdenv.hostPlatform.system};
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;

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

  unpackPhase = ''
    dpkg-deb -x $src .
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/bin usr/share $out/
    chmod -R u+w $out
    runHook postInstall
  '';

  meta = {
    description = "Open-source 3D texture painting workflow in pure Rust (prebuilt binary)";
    homepage = "https://github.com/storytold/texturecraft";
    changelog = "https://github.com/storytold/texturecraft/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ _74k1 ];
    mainProgram = "texturecraft";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
