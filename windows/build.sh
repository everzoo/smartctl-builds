#!/usr/bin/env bash
# Builds the smartctl binary that Sentinowl ships for windows, and checks that it's identical.
set -eu

usage() {
    echo "args: [<output-dir>]"
    echo "  default: \`build\` dir next to this script"
}

if (( $# > 1 )); then
    usage
    exit 1
elif [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
    usage
    exit 0
fi

if ! command -v docker >/dev/null; then
    echo "error: \`docker\` not installed"
    exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out_dir="${1:-${script_dir}/build}"
mkdir -p "$out_dir"
out_dir="$(cd "$out_dir" && pwd)"

img_name="smartctl-windows-builder"
docker build --platform linux/amd64 --tag "$img_name" "$script_dir"

echo "building, this takes about a minute..."
# note: the source path can affect the binary, so it's fixed. Everything but the hash goes to stderr
hash="$(docker run \
    --rm \
    --platform linux/amd64 \
    -v "$out_dir":/out \
    "$img_name" \
    bash -euc '
        src_dir="/src/smartmontools"
        bash /scripts/fetch-src.sh "$src_dir" >&2
        bash /scripts/build-src.sh "$src_dir" >/tmp/build.log 2>&1 || { tail -n 50 /tmp/build.log >&2; exit 1; }
        install -o "$(stat -c %u /out)" -g "$(stat -c %g /out)" -m 755 "${src_dir}/smartmontools/smartctl.exe" /out/
        sha512sum "/out/smartctl.exe" | cut -d" " -f1
    ')"

echo
echo "binary:  ${out_dir}/smartctl.exe"
echo "sha512:  $hash"
if match="$(grep "^${hash} " "${script_dir}/../checksums.txt")"; then
    echo "matches: ${match#"$hash  "}"
else
    echo "error: doesn't match any binary listed in checksums.txt"
    exit 1
fi
