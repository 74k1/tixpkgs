{
  lib,
  stdenvNoCC,
  fetchgit,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "unstable-2026-12-14";

  src = fetchgit {
    url = "https://git.lolcat.ca/lolcat/4get.git";
    rev = "280cb166bf8fa7a1ea78b58f7649d03832ef9f34";
    hash = "sha256-LGqz/UzBdbBeh1c2RGUUagi9p3dfNqeC7EbgYskqfoQ=";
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
