{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-30";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "9ec8fa6bb2a08d8bbb4064c0c426f57b3b85ab6a";
    hash = "sha256-m5Mdw5sb9Beq+fD0NKyR4xSjsyTZdlP9CqlalRBESkQ=";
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
