#!/usr/bin/env bash
# downloads the smartmontools source we build from. Runs in the build container
set -eu

if [[ -z ${1:-} ]]; then
    echo "args: <src-dir>"
    exit 1
fi

# release 7.5 with support for Intel RST: `intel-rst-7.5` branch of our fork
url="https://github.com/everzoo/smartmontools"
commit="ee6362e1107bb7dea990a8942dd3ee5830bf6b82"

git init --quiet "$1"
cd "$1"
# a commit hash also pins the content
git fetch --quiet --depth 1 "$url" "$commit"
git -c advice.detachedHead=false checkout --quiet FETCH_HEAD
echo "source: $url at $(git rev-parse HEAD)"
