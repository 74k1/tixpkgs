{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-25";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "b26850e5abcf0479e37f252d927917bce4dd6cc3";
    hash = "sha256-Mc2HdBvNZ9+0VxeyFLriKeUD1K50ImaK14kO1Cla1Pc=";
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
