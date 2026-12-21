#!/usr/bin/env bash
set -euo pipefail

# Work around BlueBuild 0.9.35's .gz / .tar.gz archive filename mismatch.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
output_dir="$PWD/build"
archive_dir="$output_dir/iso-image"
recipe=recipes/experimental/recipe-x64.yml
fedora_version=45

# Accept a recipe and/or Fedora version, preserving the original version argument.
if (( $# > 2 )); then
    echo "Usage: bash scripts/build-iso.sh [recipe path] [Fedora major version, default: 45]" >&2
    exit 2
fi
for arg in "$@"; do
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
        fedora_version="$arg"
    else
        recipe="$arg"
    fi
done

if [[ ! -f "$recipe" ]]; then
    echo "Recipe not found: $recipe" >&2
    exit 2
fi

# BlueBuild names its archive after the recipe's top-level image name.
image_name=$(sed -nE "s/^name:[[:space:]]*['\"]?([a-z0-9][a-z0-9._-]*)['\"]?[[:space:]]*(#.*)?$/\1/p" "$recipe")
if [[ -z "$image_name" || "$image_name" == *$'\n'* ]]; then
    echo "Recipe must contain a single top-level name: $recipe" >&2
    exit 2
fi
iso_name="$image_name.iso"

mkdir -p "$archive_dir"
bluebuild build --build-driver podman --archive "$archive_dir" \
    "$recipe"

# Prefer the actual output of the affected version, also accepting fixed versions.
archive="$image_name.gz"
if [[ ! -s "$archive_dir/$archive" ]]; then
    archive="$image_name.tar.gz"
fi
if [[ ! -s "$archive_dir/$archive" ]]; then
    echo "BlueBuild did not produce an archive in $archive_dir" >&2
    exit 1
fi

podman run --rm --privileged --platform linux/amd64 \
    --volume "$output_dir:/build-container-installer/build:Z" \
    --volume "$archive_dir:/img_src:ro,Z" \
    --volume thetaos-iso-dnf-cache:/cache/dnf:Z \
    ghcr.io/jasonn3/build-container-installer:v1.5.0 \
    VARIANT=Kinoite \
    "ISO_NAME=build/$iso_name" \
    DNF_CACHE=/cache/dnf \
    SECURE_BOOT_KEY_URL=https://github.com/ublue-os/bazzite/raw/main/secure_boot.der \
    ENROLLMENT_PASSWORD=universalblue \
    WEB_UI=false \
    "IMAGE_SRC=oci-archive:/img_src/$archive" \
    "VERSION=$fedora_version"

if [[ ! -s "$output_dir/$iso_name" ]]; then
    echo "Installer finished but the ISO was not found: $output_dir/$iso_name" >&2
    exit 1
fi
echo "ISO saved to: $output_dir/$iso_name"
