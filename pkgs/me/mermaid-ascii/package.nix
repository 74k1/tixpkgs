{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "mermaid-ascii";
  version = "1.6.2";

  src = fetchFromGitHub {
    owner = "AlexanderGrooff";
    repo = "mermaid-ascii";
    tag = finalAttrs.version;
    hash = "sha256-yZVQoQ9ynCIgHxRuG4FagdWkOtuxkRcF3/1NaMvQzvo=";
  };

  vendorHash = "sha256-S/K6W8KC6YzwZPioucoiwOMd29LPv0J22T3MS0X+W5g=";

  env.CGO_ENABLED = 0;

  # `mermaid-ascii web` looks for these directories relative to the working directory.
  postPatch = ''
    substituteInPlace cmd/web.go \
      --replace-fail '"templates/*"' "\"$out/share/mermaid-ascii/templates/*\"" \
      --replace-fail '"./static"' "\"$out/share/mermaid-ascii/static\""
  '';

  postInstall = ''
    mkdir -p $out/share/mermaid-ascii
    cp -r templates static $out/share/mermaid-ascii/
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Render Mermaid diagrams as ASCII or Unicode text in the terminal";
    homepage = "https://github.com/AlexanderGrooff/mermaid-ascii";
    changelog = "https://github.com/AlexanderGrooff/mermaid-ascii/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "mermaid-ascii";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.unix;
  };
})
