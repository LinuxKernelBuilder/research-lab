#!/usr/bin/env bash
# Assemble redistributable source inputs and all three build instruction trees.
set -euo pipefail
out=$(realpath -m "${1:?new kit tar.zst}")
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
[[ ! -e $out ]]
cd "$root"
get() {
  local name=$1 url=$2 sha=$3
  git init -q "$name"
  git -C "$name" fetch -q --depth 1 "$url" "$sha"
  git -C "$name" checkout -q --detach FETCH_HEAD
  test "$(git -C "$name" rev-parse HEAD)" = "$sha"
  printf '%s %s %s\n' "$name" "$sha" "$url" >> revisions.txt
}
get builder https://github.com/LinuxKernelBuilder/linux-lfs-builder "${LFS_REVISION:?pin builder revision}"
get book https://git.linuxfromscratch.org/lfs.git f0b3f9227374d70a90af83fc9a885bdef20e4123
get jhalfs https://git.linuxfromscratch.org/jhalfs.git a13fd9828b8c28d02dfde824a441cd7dd3a1643d
builder/sources.sh "$root/packages"
(cd packages && sha256sum -- * | LC_ALL=C sort -k2) > packages.sha256
if [[ -n ${EXPECTED_LOCK:-} ]]; then cmp "$EXPECTED_LOCK" packages.sha256; fi
cp packages.sha256 "$out.packages.sha256"
tar --exclude=.git --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | zstd -T0 -3 -o "$out"
sha256sum "$out"
