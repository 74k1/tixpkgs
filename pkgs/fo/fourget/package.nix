{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-26";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "c8ae754f243b51556adb5942ca7b1c1f43c651ad";
    hash = "sha256-m56Dyt713ZNgZ/wf4+KmMhMHKBw0S+/XzrzS74jCLmU=";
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
