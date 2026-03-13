#!/bin/sh
set -eu

usage() {
  echo "Usage: $0 <chromium-build-directory>"
  echo ""
  echo "Imports prebuilt Chromium binaries from a host build directory into the"
  echo "extra directory, which is copied on top of root filesystem during postinstall."
}

if [ "$#" -ne 1 ]; then
  usage
  exit 1
fi

build_directory="$1"

if [ ! -d "$build_directory" ]; then
  echo "ERROR: Build directory '$build_directory' does not exist."
  exit 1
fi

# Resolve the project root
script_directory="$(cd "$(dirname "$0")" && pwd)"
project_directory="$(cd "$script_directory/.." && pwd)"

extra_directory="${project_directory}/extra"
target_directory="${extra_directory}/usr/bin/chromium"
ui_application="${extra_directory}/usr/bin/ui"

mkdir -p "${target_directory}"

# Copy shared libraries
find "${build_directory}" -maxdepth 1 -name "*.so" -exec cp {} "${target_directory}/" \; 2>/dev/null

# Copy resource packages
find "${build_directory}" -maxdepth 1 -name "*.pak" -exec cp {} "${target_directory}/" \; 2>/dev/null

# Copy V8 snapshot files
find "${build_directory}" -maxdepth 1 -name "snapshot_*" -exec cp {} "${target_directory}/" \; 2>/dev/null

# Copy Unicode/locale data
cp "${build_directory}/icudtl.dat" "${target_directory}/" 2>/dev/null || true

# Copy the Chromium binary
cp "${build_directory}/content_shell" "${target_directory}/content_shell"
chmod +x "${target_directory}/content_shell"

# Set the Chromium binary as the default UI application implementation
ln -sf '/usr/bin/chromium/content_shell' "$ui_application"

echo "Chromium imported to ${target_directory}"
