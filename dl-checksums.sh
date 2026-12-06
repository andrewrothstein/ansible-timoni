#!/usr/bin/env sh
set -e
MIRROR=https://github.com/stefanprodan/timoni/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver=$1
    local lhashes=$2
    local os=$3
    local arch=$4
    local archive_type=${5:-"tar.gz"}
    local platform="${os}_${arch}"
    local file="timoni_${ver}_${platform}.${archive_type}"

    # https://github.com/stefanprodan/timoni/releases/download/v0.13.1/timoni_0.13.1_linux_amd64.tar.gz
    local url="${MIRROR}/v${ver}/${file}"
    local hash
    hash=$(awk -v f="$file" '$2 == f || $2 == "*" f { print $1 }' "$lhashes")
    if ! printf '%s' "$hash" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for ${file} in ${lhashes}" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$hash"
}

dl_ver() {
    local ver=$1

    local f="timoni_${ver}_checksums.txt"
    local lhashes="${DIR}/${f}"

    # https://github.com/stefanprodan/timoni/releases/download/v0.13.1/timoni_0.13.1_checksums.txt
    local url="${MIRROR}/v${ver}/${f}"

    curl -fsSL --proto '=https' --tlsv1.2 -o "$lhashes" "$url"

    printf "  # %s\n" "$url"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lhashes" darwin amd64
    dl "$ver" "$lhashes" darwin arm64
    dl "$ver" "$lhashes" linux amd64
    dl "$ver" "$lhashes" linux arm64
    dl "$ver" "$lhashes" windows amd64 zip
}

for v in "${@:-0.38.0}"; do
    dl_ver "$v"
done
