{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-10";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "d6c7c6cb446b22a0dcb74f2dfa11879468b0a035";
    hash = "sha256-J90cw8uIER1QzUkST0NFFrB90NGriBy7SKA9qy5/86M=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r . $out/share/4get

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = with lib; {
    description = "4get: a proxy search engine that doesn't suck";
    homepage = "https://git.lolcat.ca/lolcat/4get";
    license = licenses.agpl3Plus;
    mainProgram = "index.php";
    platforms = platforms.unix;
    maintainers = with lib.maintainers; [ _74k1 ];
  };
}
