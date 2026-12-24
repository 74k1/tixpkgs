{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ratex";
  version = "0.1.16";

  src = fetchFromGitHub {
    owner = "erweixin";
    repo = "RaTeX";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iSN29xs40YwRKqIYzhW4VGHbp43Izri0L4qMxPjhtQk=";
  };

  cargoHash = "sha256-Od8mvBK7eeaar23xz5rdBkZEpYVNyJlLlAns1TuLhKM=";

  # The other workspace members are libraries, language bindings and debug tools.
  cargoBuildFlags = [
    "-p"
    "ratex-render"
    "-p"
    "ratex-svg"
    "-p"
    "ratex-pdf"
  ];

  # Without embedded fonts, the programs look for `fonts` relative to the working directory.
  buildFeatures = [
    "ratex-render/embed-fonts"
    "ratex-svg/cli"
    "ratex-svg/embed-fonts"
    "ratex-pdf/cli"
    "ratex-pdf/embed-fonts"
  ];

  # Each test binary is linked with full LTO.
  doCheck = false;

  # `render` is too generic to look up on PATH.
  postInstall = ''
    ln -s render $out/bin/ratex-render
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Render LaTeX math to PNG, SVG and PDF without a browser or JavaScript";
    homepage = "https://github.com/erweixin/RaTeX";
    changelog = "https://github.com/erweixin/RaTeX/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      ofl # embedded KaTeX fonts
    ];
    mainProgram = "render";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
