{
  lib,
  stdenvNoCC,
  fetchurl,
  buildFHSEnv,
  glibc,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libGL,
  libgbm,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxkbfile,
  libxrandr,
  nspr,
  nss,
  pango,
  udev,
}:

let
  pname = "revng-studio";
  version = "0-unstable-2026-12-03";

  # Self-contained distribution: bundled python, node, LLVM and toolchains with
  # $ORIGIN rpaths. Only the host loader, glibc and the electron UI libraries
  # come from outside, so it runs in an FHS env untouched.
  unwrapped = stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://revng-website-downloads.s3.fr-par.scw.cloud/binary-archives/private/linux-x86-64/revng-studio-distributable/default/none_fefcc7672dcf07f52977673e72efaf4fb2979fef.tar.xz";
      hash = "sha256-s0ugk4adh117qNCzKcwCC8M0JhAKQsa1gRjCgiVpKNg=";
    };

    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/revng-studio
      tar -xJf $src -C $out/share/revng-studio --strip-components=1

      # The store resets mtimes, which invalidates every shipped timestamp-based
      # .pyc. Rebuild them hash-based with the bundled interpreter.
      root=$out/share/revng-studio/root
      ${glibc}/lib/ld-linux-x86-64.so.2 $root/bin/python3.14 -m compileall \
        -f -q --invalidation-mode unchecked-hash $root/lib64/python3.14
      runHook postInstall
    '';

    # 4.4 GiB of prebuilt binaries: stripping, patchelf and shebang patching
    # would only break the bundled toolchains.
    dontFixup = true;
  };
in
buildFHSEnv {
  inherit pname version;
  executableName = "revng";

  runScript = "${unwrapped}/share/revng-studio/revng";

  targetPkgs = _: [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libGL
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxkbfile
    libxrandr
    nspr
    nss
    pango
    udev
  ];

  meta = {
    description = "rev.ng decompiler and its VS Code based UI, rev.ng Studio (prebuilt binary)";
    homepage = "https://rev.ng";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ _74k1 ];
    mainProgram = "revng";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
