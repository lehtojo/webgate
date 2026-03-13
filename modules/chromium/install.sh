#!/bin/sh
set -eu

usage() {
  echo "Usage: $0 <output-directory>"
}

if [ "$#" -ne 1 ]; then
  usage
  exit 1
fi

extra_directory="/workspace/extra"

# If the user has included external Chromium build in the extra directory,
# do not overwrite it in the final root filesystem.
[ ! -d "${extra_directory}/usr/bin/chromium" ] || exit 0

output_directory="$1"
target_directory="${output_directory}/root/usr/bin/chromium"
ui_application="${output_directory}/root/usr/bin/ui"

build_directory='./src/out/zeroland/'

mkdir -p "${target_directory}"

# Copy shared libraries
find "${build_directory}" -maxdepth 1 -name "*.so" -exec cp {} "${target_directory}/" \;

# Copy resource packages
find "${build_directory}" -maxdepth 1 -name "*.pak" -exec cp {} "${target_directory}/" \; 2>/dev/null

# Copy V8 snapshot files
find "${build_directory}" -maxdepth 1 -name "snapshot_*" -exec cp {} "${target_directory}/" \; 2>/dev/null

# Copy Unicode/locale data
cp "${build_directory}/icudtl.dat" "${target_directory}/" 2>/dev/null || true

# Copy V8 context snapshot
cp "${build_directory}/v8_context_snapshot.bin" "${target_directory}/" 2>/dev/null || true

# Copy the Chromium binary
cp "${build_directory}/content_shell" "${target_directory}/content_shell"
chmod +x "${target_directory}/content_shell"

# Set the Chromium binary as the default UI application implementation
ln -sf '/usr/bin/chromium/content_shell' "$ui_application"

echo "Chromium prebuilt files installed to ${target_directory}"
