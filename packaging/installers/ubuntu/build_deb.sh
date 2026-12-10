#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Ubuntu 24.04 x86_64 builder: package the validated R 4.5.0 runtime and locked packages.
# No downloads or scientific code modifications. Must run ON Ubuntu 24.04 x86_64.
set -euo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$HERE/../../.." && pwd)"
if [[ "${1:-}" == '--help' ]]; then
  echo 'Usage: [ALLOW_DIRTY=1] [RSCRIPT_BIN=/absolute/path/to/Rscript] bash packaging/installers/ubuntu/build_deb.sh'; exit 0
fi
source /etc/os-release
if [[ "$ID" != 'ubuntu' || "$VERSION_ID" != '24.04' || "$(uname -m)" != 'x86_64' ]]; then
  echo 'ERROR: Ubuntu 24.04 LTS x86_64 build host required' >&2; exit 2
fi
for cmd in git dpkg-deb cp sha256sum bash python3 file ldd; do command -v "$cmd" >/dev/null || { echo "ERROR: missing $cmd" >&2; exit 2; }; done
RSCRIPT_BIN="${RSCRIPT_BIN:-$(command -v Rscript || true)}"
if [[ -z "$RSCRIPT_BIN" || ! -x "$RSCRIPT_BIN" ]]; then echo 'ERROR: R 4.5.0 Rscript required on build host' >&2; exit 2; fi
RSCRIPT_BIN="$(readlink -f -- "$RSCRIPT_BIN")"
RHOME="$($RSCRIPT_BIN -e 'cat(R.home())')"
if [[ ! -d "$RHOME/library" || "$("$RSCRIPT_BIN" -e 'cat(as.character(getRversion()))')" != '4.5.0' ]]; then
  echo 'ERROR: complete R 4.5.0 installation required' >&2; exit 2
fi
for f in VERSION LICENSE CITATION.cff AUTHORS.md renv.lock app/app.R app/www/logo.png launchers/start_seeknsee.R; do
  [[ -f "$ROOT/$f" ]] || { echo "ERROR: missing $f" >&2; exit 2; }
done
[[ "$(tr -d '\n\r ' < "$ROOT/VERSION")" == 0.2.5 ]] || { echo 'ERROR: Unexpected VERSION' >&2; exit 2; }
SHA="$(git -C "$ROOT" rev-parse HEAD)"
if [[ "${ALLOW_DIRTY:-0}" != 1 && -n "$(git -C "$ROOT" status --porcelain)" ]]; then
  echo 'ERROR: uncommitted changes; review and commit them before release build.' >&2; exit 2
fi
DIST="$ROOT/dist/ubuntu"
STAGE="$DIST/stage"
PKG="$DIST/package"
mkdir -p "$DIST"
rm -rf -- "$STAGE" "$PKG"
mkdir -p "$STAGE/runtime/R" "$STAGE/runtime/library" "$PKG/DEBIAN"
# Resolve distribution symlinks (/etc/R and /usr/share/R) INTO the R_HOME tree.
cp -aL -- "$RHOME/." "$STAGE/runtime/R/"
install -m 0755 -- "$RSCRIPT_BIN" "$STAGE/runtime/R/bin/Rscript"
INVENTORY="$DIST/package-inventory.tsv"
"$RSCRIPT_BIN" "$ROOT/packaging/installers/common/enumerate_locked_packages.R" "$ROOT/renv.lock" "$RHOME" > "$INVENTORY"
while IFS=$'\t' read -r pkg src version; do
  [[ -z "$pkg" ]] && continue
  [[ -d "$src" ]] || { echo "ERROR: missing library $src" >&2; exit 2; }
  cp -aL -- "$src" "$STAGE/runtime/library/$pkg"
done < "$INVENTORY"
for name in app docs example-data launchers; do
  [[ -d "$ROOT/$name" ]] && cp -a -- "$ROOT/$name" "$STAGE/$name"
done
mkdir -p "$STAGE/tests"
cp -a -- "$ROOT/tests/scientific_regression" "$STAGE/tests/"
for f in VERSION LICENSE AUTHORS.md CITATION.cff renv.lock CHANGELOG.md; do
  [[ -f "$ROOT/$f" ]] && cp -a -- "$ROOT/$f" "$STAGE/"
done
printf '%s\n' "$SHA" > "$STAGE/SOURCE_COMMIT.txt"
"$RSCRIPT_BIN" "$ROOT/packaging/installers/common/write_dependency_inventory.R" \
  "$ROOT/renv.lock" "$STAGE/THIRD_PARTY_PACKAGE_INVENTORY.tsv"
sha256sum "$ROOT/renv.lock" > "$DIST/LOCKFILE_SHA256.txt"

# Verify that the staged PRIVATE runtime can load every locked R package.
R_HOME="$STAGE/runtime/R" \
R_LIBS="$STAGE/runtime/library" R_LIBS_USER="$STAGE/runtime/library" \
R_LIBS_SITE="$STAGE/runtime/library" R_PROFILE_USER=/dev/null R_ENVIRON_USER=/dev/null \
LD_LIBRARY_PATH="$STAGE/runtime/R/lib:${LD_LIBRARY_PATH:-}" \
"$STAGE/runtime/R/bin/Rscript" "$ROOT/packaging/installers/common/verify_runtime.R" "$STAGE/renv.lock" "$STAGE/runtime/library"
# In addition to load checks, run the actual scientific regression USING the staged R.
(
  cd "$STAGE"
  export R_HOME="$STAGE/runtime/R" R_LIBS="$STAGE/runtime/library" R_LIBS_USER="$STAGE/runtime/library"
  export R_LIBS_SITE="$STAGE/runtime/library" R_PROFILE_USER=/dev/null R_ENVIRON_USER=/dev/null
  export LD_LIBRARY_PATH="$STAGE/runtime/R/lib:${LD_LIBRARY_PATH:-}"
  "$STAGE/runtime/R/bin/Rscript" tests/scientific_regression/test_baseline.R
  "$STAGE/runtime/R/bin/Rscript" tests/scientific_regression/test_edge_cases.R
  "$STAGE/runtime/R/bin/Rscript" tests/scientific_regression/compare_full_outputs.R compare
)
# Native library dependency diagnostic on the builder. CLEAN-MACHINE validation is still required.
LDDAUDIT="$DIST/linked-libraries.txt"
: > "$LDDAUDIT"
while IFS= read -r -d '' lib; do
  if file -b -- "$lib" | grep -q 'ELF'; then
    printf '\n%s\n' "$lib" >> "$LDDAUDIT"
    ldd "$lib" >> "$LDDAUDIT" 2>&1 || true
  fi
done < <(find "$STAGE/runtime" -type f \( -name '*.so' -o -name '*.so.*' -o -name Rscript -o -name R \) -print0)
if grep -q 'not found' "$LDDAUDIT"; then
  echo 'ERROR: native libraries unresolved on build host; see linked-libraries.txt' >&2; exit 2
fi
mkdir -p "$PKG/opt/seeknsee" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/pixmaps"
cp -a -- "$STAGE/." "$PKG/opt/seeknsee/"
install -m 0755 -- "$HERE/seeknsee-wrapper.sh" "$PKG/usr/bin/seeknsee"
install -m 0644 -- "$HERE/seeknsee.desktop" "$PKG/usr/share/applications/seeknsee.desktop"
install -m 0644 -- "$ROOT/app/www/logo.png" "$PKG/usr/share/pixmaps/seeknsee.png"
# Dependencies below target Ubuntu Noble, not arbitrary Linux distributions.
cat > "$PKG/DEBIAN/control" <<'CONTROL'
Package: seeknsee
Version: 0.2.5-1
Section: science
Priority: optional
Architecture: amd64
Maintainer: SeekNSee maintainers <mauricio.camacho@lnbio.cnpem.br>
Depends: bash, libc6, libstdc++6, libcurl4t64, libssl3t64, libxml2, libpcre2-8-0, zlib1g, liblzma5, libbz2-1.0, libzstd1, libicu74, libfontconfig1, libcairo2
Description: SeekNSee traceable peptide prioritization for targeted proteomics
 R/Shiny graphical application with a private bundled R 4.5.0 runtime.
CONTROL
export SOURCE_DATE_EPOCH="$(git -C "$ROOT" show -s --format=%ct "$SHA")"
OUT="$DIST/SeekNSee-0.2.5-Ubuntu24.04-amd64.deb"
dpkg-deb --build --root-owner-group "$PKG" "$OUT"
dpkg-deb --info "$OUT" >/dev/null
dpkg-deb --contents "$OUT" | grep -q '/opt/seeknsee/runtime/R/bin/Rscript'
( cd "$DIST" && sha256sum "$(basename "$OUT")" > SHA256SUMS.txt )
echo "BUILT $OUT"
echo 'RELEASE GATE: install on CLEAN Ubuntu 24.04, test UI/FASTA/XLSX/uninstall, inspect ldd dependencies and license notices.'
