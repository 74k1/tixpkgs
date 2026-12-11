{
  lib,
  cacert,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  zstd,
  cmake,
  git,
}:

let
  rev = "e3deb34d39408d7548c212423a2c71812824f759";

  # Changes when a theme file changes, so browsers drop the cached stylesheet.
  themesHash = builtins.substring 0 7 (
    builtins.hashString "sha256" (
      lib.concatMapStrings builtins.readFile [
        ./snqnDark.css
        ./snqnLight.css
        ./snqnOled.css
      ]
    )
  );
in
rustPlatform.buildRustPackage {
  pname = "redlib";
  version = "2026.1210.1-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "Nachtalb";
    repo = "redlib";
    inherit rev;
    hash = "sha256-k0Bl44D0m+sXaFYTrIHDtWgLnN8KnzngUPb37Ol8SC8=";
  };

  cargoHash = "sha256-nDGwXOIb7JjnV9mvghUoh6qe/3OSiBKL+S1iUASNf90=";

  nativeBuildInputs = [
    pkg-config
    cmake
    git
    rustPlatform.bindgenHook
  ];
  buildInputs = [ zstd ];

  postPatch = ''
    cp ${./snqnDark.css} static/themes/snqnDark.css
    cp ${./snqnLight.css} static/themes/snqnLight.css
    cp ${./snqnOled.css} static/themes/snqnOled.css
    substituteInPlace src/utils.rs \
      --replace-fail '"rosebox" => "Rosebox",' '"rosebox" => "Rosebox",
        "snqnDark" => "snqn Dark",
        "snqnLight" => "snqn Light",
        "snqnOled" => "snqn OLED",'
    substituteInPlace templates/base.html \
      --replace-fail 'style.css?v={{ crate::utils::short_git_hash() }}' \
        'style.css?v={{ crate::utils::short_git_hash() }}-${themesHash}'
  '';

  postInstall = ''
    install --mode=444 -D contrib/redlib.service $out/lib/systemd/system/redlib.service
    substituteInPlace $out/lib/systemd/system/redlib.service \
      --replace-fail "/usr/bin/redlib" "$out/bin/redlib"
  '';

  checkFlags = [
    "--skip=backends::live_tests::"
    # These tests try to connect to Reddit.
    # utils.rs
    "--skip=test_fetching_subreddit_quarantined"
    "--skip=test_fetching_nsfw_subreddit"
    "--skip=test_fetching_ws"

    # client.rs
    "--skip=test_obfuscated_share_link"
    "--skip=test_share_link_strip_json"
    "--skip=test_localization_popular"
    "--skip=test_private_sub"
    "--skip=test_banned_sub"
    "--skip=test_gated_sub"
    "--skip=test_default_subscriptions"
    "--skip=test_rate_limit_check"

    # subreddit.rs
    "--skip=test_fetching_subreddit"
    "--skip=test_gated_and_quarantined"
    "--skip=test_left_out_names_the_members_of_no_combined_feed"
    "--skip=test_short_link_sub_finds_the_subreddit_of_an_nsfw_post"

    # user.rs
    "--skip=test_fetching_user"

    # These tests try to connect to the OAuth client.
    # oauth.rs
    "--skip=test_oauth_client"
    "--skip=test_oauth_client_refresh"
    "--skip=test_oauth_token_exists"
    "--skip=test_oauth_headers_len"
    "--skip=test_generic_web_backend"
    "--skip=test_mobile_spoof_backend"
  ];

  env = {
    # The source has no .git directory. Without this, every build reports "dev".
    GIT_HASH = rev;
    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  };

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
  };

  meta = {
    description = "Private front-end for Reddit (Continued fork of Libreddit)";
    homepage = "https://github.com/Nachtalb/redlib";
    license = lib.licenses.agpl3Only;
    mainProgram = "redlib";
    maintainers = with lib.maintainers; [
      Guanran928
      _74k1
    ];
  };
}
