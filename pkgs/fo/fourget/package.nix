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
    rev = "2b06b1cf649dd930020d6f75cde261c7fd22fdd4";
    hash = "sha256-AJYx0Fi/0dsgGoUX9QbR9rM6+hWRJIZn5s3NjvyLjOA=";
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
