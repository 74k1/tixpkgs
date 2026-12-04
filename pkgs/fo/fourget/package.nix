{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-04";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "155d769f4b9b34e7a83cc5338027771e88ef1066";
    hash = "sha256-pDRhO+HBXuLUXJu7fpZc30Y0noZR6+kPAUCTFzvx+9g=";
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
