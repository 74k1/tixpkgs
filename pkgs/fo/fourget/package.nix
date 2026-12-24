{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-24";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "5f071494b67805050b9d1b063f44c9b89ad4cf12";
    hash = "sha256-bJrTFpw/n9OVZZ/Gxa1pjYCVELiZuqapctOR4D1GNtY=";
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
