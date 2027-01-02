{
  lib,
  clangStdenv,
  fetchFromGitHub,
  bzip2,
  fontconfig,
  freetype,
  gettext,
  glib,
  harfbuzz,
  libGL,
  libpng,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  ncurses,
  oniguruma,
  pandoc,
  pkg-config,
  removeReferencesTo,
  spirv-cross,
  versionCheckHook,
  vlang,
  writableTmpDirAsHomeHook,
  zlib,
}:

let
  # Witty follows V master and does not compile with the V release in nixpkgs.
  # The SBOM of each Witty release records the V and vc revisions of its build.
  vlang' = vlang.overrideAttrs (old: {
    version = "0.5.3-unstable-2027-01-01";

    src = fetchFromGitHub {
      owner = "vlang";
      repo = "v";
      rev = "95c608d888b5b08f69ef3d575587d2693f80eee4";
      hash = "sha256-LS9Yopw/KQYTVuXXJjTMMrR1kNrUFY8MX9OzrVyoIl0=";
    };

    env = old.env // {
      VC = fetchFromGitHub {
        owner = "vlang";
        repo = "vc";
        rev = "c178114792930a3b6445692fe56c1232dda9a074";
        hash = "sha256-7KZHQvendrtO+ahL9z/eiompNoxU8kCAFG+qVk9FcOk=";
      };
      BOOTSTRAP_CACHE_WARMUP = 0;
    };

    # Witty uses only the compiler and its libraries, not the V tools.
    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib
      cp -r cmd thirdparty v v.mod vlib $out/lib

      runHook postInstall
    '';
  });

  ui = fetchFromGitHub {
    owner = "vlang";
    repo = "ui";
    rev = "c7b05b6dc2dea4757959e42176e2e79536e3d31d";
    hash = "sha256-0q5AGi4Zj1ST6asv5ZvwXVMkb1pEoYqH8jlWyxXWT+g=";
  };
in
clangStdenv.mkDerivation (finalAttrs: {
  pname = "witty";
  version = "0.0.16";

  src = fetchFromGitHub {
    owner = "witty-terminal";
    repo = "witty";
    tag = finalAttrs.version;
    hash = "sha256-zBGG6Z7onbheMGTgrdB8QokqPAqn23yr0v08mRJZUbA=";
  };

  # The build fetches V UI unless this marker names the revision that it expects.
  postPatch = ''
    mkdir -p .witty-build/ui-modules
    cp -r --no-preserve=mode ${ui} .witty-build/ui-modules/ui
    echo ${ui.rev} > .witty-build/ui-modules/ui/.witty-ui
  '';

  strictDeps = true;

  nativeBuildInputs = [
    gettext
    ncurses
    pandoc
    pkg-config
    removeReferencesTo
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    bzip2
    fontconfig
    freetype
    glib
    harfbuzz
    libGL
    libpng
    libx11
    libxcursor
    libxi
    libxrandr
    oniguruma
    spirv-cross
    zlib
  ];

  env = {
    VEXE = "${vlang'}/lib/v";
    # The C backend is the one that upstream uses for Linux releases.
    WITTY_BACKEND = "c";
    # Compile the bundled glslang instead of downloading an archive. The glslang
    # in nixpkgs has no pkg-config file, which the build needs to find it.
    WITTY_SHADERS_SOURCE = 1;
  };

  buildPhase = ''
    runHook preBuild

    export VJOBS=$NIX_BUILD_CORES
    $VEXE -b c -path "$PWD|@vlib|@vmodules" run tools/build install \
      --system \
      -fsys=spirv-cross \
      -Doptimize=ReleaseFast \
      -Dversion-string=${finalAttrs.version} \
      --prefix "$PWD/stage"

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -r stage $out

    runHook postInstall
  '';

  # Assertion messages contain source paths of the compiler.
  postFixup = ''
    remove-references-to -t ${vlang'} $out/bin/witty
  '';

  disallowedReferences = [ vlang' ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "GPU-accelerated terminal emulator written in V";
    homepage = "https://witty-terminal.github.io/";
    changelog = "https://github.com/witty-terminal/witty/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ _74k1 ];
    mainProgram = "witty";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
