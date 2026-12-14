{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  glib,
  glib-networking,
  gettext,
  wrapGAppsHook4,
  desktop-file-utils,
  gtk4,
  libadwaita,
  webkitgtk_6_0,
  poppler,
  openssl,
  sqlcipher,
  wayland,
  shared-mime-info,
  tzdata,
  gnupg,
  xdg-utils,
  gst_all_1,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hylki";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "hyprlab";
    repo = "hylki";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q5TBE0dfGllsBq9UkF+DTOWsD92hHDcaujMkWkz7H70=";
  };

  cargoHash = "sha256-D5kMtHh4+eVwyq3Uv0WsFshEjxn5aYGgZERv+wAx14Q=";

  nativeBuildInputs = [
    pkg-config
    # sequoia-openpgp's crypto-openssl backend (ossl) builds openssl-sys with bindgen.
    rustPlatform.bindgenHook
    glib
    gettext
    wrapGAppsHook4
    desktop-file-utils
  ];

  buildInputs = [
    glib-networking
    gtk4
    libadwaita
    webkitgtk_6_0
    poppler
    openssl
    sqlcipher
    wayland
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ];

  nativeCheckInputs = [
    gnupg
    tzdata
  ];

  preCheck = ''
    export XDG_DATA_DIRS=${shared-mime-info}/share
    export TZDIR=${tzdata}/share/zoneinfo
  '';

  postInstall = ''
    app_id=co.hyprlab.Hylki

    for size in 256x256 512x512; do
      install -Dm644 data/icons/hicolor/$size/apps/$app_id.png \
        $out/share/icons/hicolor/$size/apps/$app_id.png
    done
    install -Dm644 data/icons/hicolor/scalable/apps/$app_id.svg \
      $out/share/icons/hicolor/scalable/apps/$app_id.svg
    install -Dm644 data/icons/hicolor/symbolic/apps/$app_id-symbolic.svg \
      $out/share/icons/hicolor/symbolic/apps/$app_id-symbolic.svg

    install -d $out/share/applications $out/share/metainfo
    msgfmt --desktop --template=data/$app_id.desktop -d po \
      -o $out/share/applications/$app_id.desktop
    msgfmt --xml --template=data/$app_id.metainfo.xml -d po \
      -o $out/share/metainfo/$app_id.metainfo.xml
    desktop-file-validate $out/share/applications/$app_id.desktop

    for po in po/*.po; do
      lang=$(basename "$po" .po)
      install -d $out/share/locale/$lang/LC_MESSAGES
      msgfmt -o $out/share/locale/$lang/LC_MESSAGES/hylki.mo "$po"
    done
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix XDG_DATA_DIRS : ${shared-mime-info}/share)
    gappsWrapperArgs+=(--prefix PATH : ${
      lib.makeBinPath [
        gnupg
        xdg-utils
      ]
    })
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Clean, fast GNOME-native email client";
    homepage = "https://hylki.hyprlab.co";
    changelog = "https://github.com/hyprlab/hylki/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    mainProgram = "hylki";
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.linux;
  };
})
