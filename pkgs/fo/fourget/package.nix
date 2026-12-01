{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-01";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "f2fe2a5ba637f91072cc8e998c8609b21ab9bd00";
    hash = "sha256-mZz+yxS8DfU2AA4lL7GW/Ny3cd88Pqs1Ym5zEr15Wbw=";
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
