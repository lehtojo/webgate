#!/bin/sh
set -eu

extra_directory='/workspace/extra'

if [ -d "${extra_directory}/usr/bin/chromium" ]; then
  echo "INFO: Not syncing Chromium source code due to external Chromium in the extra directory"
  exit 0
fi

export PATH="$PATH:$PWD"

if ! command -v gclient >/dev/null 2>&1; then
  echo "ERROR: Failed to find Chromium depot_tools"
  exit 1
fi

echo "Syncing Chromium source code..."
run_hooks=0

if [ ! -f ".gclient" ]; then
  echo "Configuring..."
  gclient config --name="src" --unmanaged https://chromium.googlesource.com/chromium/src.git
  run_hooks=1
fi

commit=$(cat commit.txt | head -n1)

echo "Updating dependencies and syncing to commit $commit..."
gclient sync --nohooks --no-history --revision src@"$commit"
cd src/

# Patch the Chromium source code if it has not been patched
if [ -f ../chromium.patch ] && git diff --quiet; then
  echo "Patching Chromium source code..."
  if ! git apply "../chromium.patch"; then
    echo "ERROR: Failed to apply patch"
    exit 1
  fi
fi

if [ $run_hooks = 1 ]; then
  echo "Running Chromium hooks..."
  gclient runhooks
else
  echo "Skipping Chromium hooks as they have already been run"
fi

echo "Generating Chromium build files..."

if [ -f "../args.gn" ]; then
  gn gen out/zeroland --args="$(cat "../args.gn")"
else
  echo "ERROR: Failed to find Chromium build configuration"
  exit 1
fi
