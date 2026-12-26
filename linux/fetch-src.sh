#!/usr/bin/env bash
# downloads the smartmontools source we build from. Runs in the build container
set -eu

if [[ -z ${1:-} ]]; then
    echo "args: <src-dir>"
    exit 1
fi

# unmodified release 7.5: `svn/tags/RELEASE_7_5` branch
url="https://github.com/smartmontools/smartmontools"
commit="7cf0ad1b7b7c45d087fa29c4eff683d8578037c9"

git init --quiet "$1"
cd "$1"
# a commit hash also pins the content
git fetch --quiet --depth 1 "$url" "$commit"
git -c advice.detachedHead=false checkout --quiet FETCH_HEAD
echo "source: $url at $(git rev-parse HEAD)"
