#!/usr/bin/env bash
set -e

name="rebel"

if [[ -f "RELEASE" ]]; then
    version="$(<RELEASE)"
    version="$(echo "$version" | tr -d '[:space:]')"  # trim whitespace/newlines
else
    echo "RELEASE file not found. Using default version 0.0"
    version="0.0"
fi

isPublish=false
isRun=false

for arg in "$@"; do
    case "$arg" in
        -p|--publish) isPublish=true ;;
        -r|--run)     isRun=true ;;
    esac
done

buildDir="../build"
mkdir -p "$buildDir"

if $isPublish; then
    pairs=(
    "windows 386 win-x86.exe"
    "windows amd64 win-x64.exe"
    "windows arm64 win-arm64.exe"

    "linux 386 linux-x86"
    "linux amd64 linux-x64"
    "linux arm linux-arm"
    "linux arm64 linux-arm64"

    "darwin amd64 macos-x64"
    "darwin arm64 macos-arm64"
    )
else
    pairs=("linux amd64 linux")
fi

for entry in "${pairs[@]}"; do
    read -r os arch suffix <<< "$entry"
    filename="${name}-${suffix}"
    outpath="${buildDir}/${filename}"

    GOOS="$os" GOARCH="$arch" go build \
        -o "$outpath" \
        -ldflags "-X main.versionString=${version} -s -w" \
        .
done

if $isRun; then
    exePath="${buildDir}/${name}-linux-amd64"
    "$exePath"
fi