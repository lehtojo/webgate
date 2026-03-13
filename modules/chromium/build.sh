#!/bin/sh
set -eu

extra_directory='/workspace/extra'

if [ -d "${extra_directory}/usr/bin/chromium" ]; then
  echo "INFO: Not building Chromium due to external Chromium in the extra directory"
  exit 0
fi

export PATH="$PATH:$PWD"

echo "Clean build might take hours"
echo "Building Chromium..."
cd ./src/
autoninja -C out/zeroland content_shell
echo "Chromium build completed successfully"
