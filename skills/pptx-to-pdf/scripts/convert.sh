#!/usr/bin/env bash
# Convert Office files (.pptx/.ppt/.odp, also docx/xlsx/...) to PDF with the flatpak LibreOffice (headless).
#
# Usage: convert.sh [--outdir DIR] [--force] FILE_OR_DIR...
#   Directories are scanned one level deep for *.pptx *.ppt *.odp.
#   PDFs are written next to each source unless --outdir is given.
#   Existing PDFs are skipped unless --force.
#   Exit code 0 only if every conversion succeeded. /tmp paths are rejected
#   because the flatpak sandbox cannot see the host /tmp.
set -euo pipefail

LO_APP="org.libreoffice.LibreOffice"
LO_PROFILE="file://$HOME/.cache/lo-headless-profile"
TIMEOUT_S=180

usage() {
  cat <<'EOF'
Usage: convert.sh [--outdir DIR] [--force] FILE_OR_DIR...
Convert .pptx/.ppt/.odp (or any Office file) to PDF via flatpak LibreOffice.
  --outdir DIR   write PDFs to DIR instead of next to each source
  --force        overwrite existing PDFs instead of skipping them
EOF
}

outdir=""
force=0
inputs=()
while [ $# -gt 0 ]; do
  case "$1" in
    --outdir) [ $# -ge 2 ] || { echo "--outdir needs a directory" >&2; exit 2; }; outdir="$2"; shift 2 ;;
    --force) force=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) inputs+=("$1"); shift ;;
  esac
done

[ ${#inputs[@]} -gt 0 ] || { usage >&2; exit 2; }

if [ -n "$outdir" ]; then
  mkdir -p "$outdir"
  outdir="$(realpath "$outdir")"
  case "$outdir" in
    /tmp/*|/var/tmp/*) echo "ERROR: flatpak LibreOffice cannot write to $outdir (sandbox /tmp is private)" >&2; exit 1 ;;
  esac
fi

files=()
for p in "${inputs[@]}"; do
  if [ -d "$p" ]; then
    while IFS= read -r -d '' f; do files+=("$f"); done < \
      <(find "$p" -maxdepth 1 -type f \( -iname '*.pptx' -o -iname '*.ppt' -o -iname '*.odp' \) -print0 | sort -z)
  elif [ -f "$p" ]; then
    files+=("$p")
  else
    echo "skip (not found): $p" >&2
  fi
done

[ ${#files[@]} -gt 0 ] || { echo "nothing to convert" >&2; exit 1; }

for f in "${files[@]}"; do
  fabs="$(realpath "$f")"
  case "$fabs" in
    /tmp/*|/var/tmp/*) echo "ERROR: flatpak LibreOffice cannot read $fabs (sandbox /tmp is private)" >&2; exit 1 ;;
  esac
done

ok=0; skipped=0; fail=0
for f in "${files[@]}"; do
  src="$(realpath "$f")"
  od="${outdir:-$(dirname "$src")}"
  out="$od/$(basename "${src%.*}").pdf"
  if [ -f "$out" ] && [ "$force" -ne 1 ]; then
    echo "skip (exists): $out"
    skipped=$((skipped + 1))
    continue
  fi
  echo "convert: $src"
  if timeout "$TIMEOUT_S" flatpak run "$LO_APP" \
       -env:UserInstallation="$LO_PROFILE" --headless --norestore \
       --convert-to pdf --outdir "$od" "$src" >/dev/null 2>&1 && [ -f "$out" ]; then
    pages="$(pdfinfo "$out" 2>/dev/null | awk '/^Pages:/{print $2}' || true)"
    echo "  ok: $out${pages:+ (${pages} pages)}"
    ok=$((ok + 1))
  else
    echo "  FAILED: $src" >&2
    fail=$((fail + 1))
  fi
done

echo "done: $ok converted, $skipped skipped, $fail failed"
[ "$fail" -eq 0 ]
