#!/bin/sh
set -eu

usage() {
  echo "Usage: $0 <output-directory>"
}

if [ "$#" -ne 1 ]; then
  usage
  exit 1
fi

output_directory="$1"
target_directory="${output_directory}/root/usr/bin"

mkdir -p "${target_directory}"

cp ./target/release/compositor "${target_directory}/"
cp ./target/release/proxy "${target_directory}/"

chmod +x "${target_directory}/compositor"
chmod +x "${target_directory}/proxy"

echo "Zeroland compositor installed to ${target_directory}"
