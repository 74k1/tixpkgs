#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash curl git jq perl coreutils nix
set -euo pipefail

root="${UPDATE_NIXPKGS_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
package_file="$root/pkgs/wi/witty/package.nix"
api="https://api.github.com/repos/witty-terminal/witty/releases/latest"

old_version="$(perl -0ne 'print $1 if /pname = "witty";\s*version = "([^"]+)";/' "$package_file")"
new_version="$(curl -fsSL "$api" | jq -r '.tag_name // empty')"

if [[ -z "$old_version" || -z "$new_version" ]]; then
  echo "failed to read the current version from $package_file or the latest version from $api" >&2
  exit 1
fi

if [[ "$old_version" == "$new_version" ]]; then
  echo "witty is already up to date ($new_version)." >&2
  printf '[]\n'
  exit 0
fi

# The SBOM records the V and vc revisions of each archive, and one V UI revision.
sbom="$(curl -fsSL "https://github.com/witty-terminal/witty/releases/download/$new_version/witty-$new_version-sbom.cdx.json")"

toolchain_rev() {
  jq -er --arg name "$1" '
    .dependencies[] | select(.ref == "asset:witty-linux-x86_64.tar.gz") | .dependsOn[]
    | capture("^pkg:github/" + $name + "@(?<rev>[0-9a-f]{40})$").rev
  ' <<< "$sbom"
}

prefetch() {
  nix --extra-experimental-features nix-command store prefetch-file \
    --json --unpack --name source "https://github.com/$1/archive/$2.tar.gz" | jq -er '.hash'
}

v_rev="$(toolchain_rev vlang/v)"
vc_rev="$(toolchain_rev vlang/vc)"
ui_rev="$(jq -er '.components[] | select(.name == "vlang/ui") | .version' <<< "$sbom")"

v_release="$(curl -fsSL "https://raw.githubusercontent.com/vlang/v/$v_rev/v.mod" | perl -ne "print \$1 if /version: '([^']+)'/")"
v_date="$(curl -fsSL "https://api.github.com/repos/vlang/v/commits/$v_rev" | jq -er '.commit.committer.date[:10]')"

if [[ -z "$v_release" ]]; then
  echo "failed to read the V version at $v_rev" >&2
  exit 1
fi

src_hash="$(prefetch witty-terminal/witty "refs/tags/$new_version")"
v_hash="$(prefetch vlang/v "$v_rev")"
vc_hash="$(prefetch vlang/vc "$vc_rev")"
ui_hash="$(prefetch vlang/ui "$ui_rev")"

NEW_VERSION="$new_version" SRC_HASH="$src_hash" \
V_VERSION="$v_release-unstable-$v_date" V_REV="$v_rev" V_HASH="$v_hash" \
VC_REV="$vc_rev" VC_HASH="$vc_hash" UI_REV="$ui_rev" UI_HASH="$ui_hash" \
perl -0pi -e '
  s/(pname = "witty";\s*version = ")[^"]+/$1$ENV{NEW_VERSION}/ or die "failed to replace version\n";
  s/(tag = finalAttrs\.version;\s*hash = ")[^"]+/$1$ENV{SRC_HASH}/ or die "failed to replace src hash\n";
  s/(version = ")[^"]+-unstable-[^"]+/$1$ENV{V_VERSION}/ or die "failed to replace V version\n";
  for my $name ("v", "vc", "ui") {
    my ($rev, $hash) = @ENV{uc($name) . "_REV", uc($name) . "_HASH"};
    s/(repo = "$name";\s*rev = ")[^"]+(";\s*hash = ")[^"]+/$1$rev$2$hash/ or die "failed to replace $name\n";
  }
' "$package_file"

printf '[{"attrPath":"witty","oldVersion":"%s","newVersion":"%s","files":["%s"]}]\n' \
  "$old_version" "$new_version" "$package_file"
