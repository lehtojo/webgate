#!/bin/sh
set -eu

error() {
  echo "ERROR: $1" >&2
}

panic() {
  error "$1"
  exit 1
}

usage() {
  echo "Usage: $0 <data-directory>"
  exit 1
}

[ "$#" -eq 1 ] || usage

command -v jq >/dev/null 2>&1 || panic 'jq is required but not installed'

module_directory="$(dirname "$0")"
data_directory="$1"

. "${module_directory}/filter.sh"

echo "Syncing modules to ${data_directory}..."

[ -d "${data_directory}" ] || panic "Data directory ${data_directory} does not exist"

status=0

for module_path in "${module_directory}"/*/; do
  [ -d "${module_path}" ] || continue

  module_name="$(basename "${module_path}")"
  should_process_module "${module_name}" || continue

  config_file="${module_path}config.json"

  echo "Processing module: ${module_name}"

  if [ ! -f "${config_file}" ]; then
    # If the module directory does not contain a config file, copy the module directory to the data directory
    echo "INFO: No config file found for module ${module_name}"
    target_directory="${data_directory}/${module_name}"
    cp -r "${module_path}/." "${target_directory}"
    continue
  fi

  remote_url=$(jq -r '.remote_url // empty' "${config_file}")
  commit_hash=$(jq -r '.commit_hash // empty' "${config_file}")

  if [ -z "${remote_url}" ]; then
    error 'Remote URL is not set'
    status=1
    continue
  fi

  if [ -z "${commit_hash}" ]; then
    error 'Commit hash is not set'
    status=1
    continue
  fi

  target_directory="${data_directory}/${module_name}"

  if [ ! -d "${target_directory}/.git" ]; then
    if ! git clone "${remote_url}" "${target_directory}"; then
      error "Failed to clone ${module_name} from ${remote_url}"
      status=1
      continue
    fi
  fi

  echo "Fetching updates and checking out commit ${commit_hash}..."
  cd "${target_directory}" || {
    error 'Failed to enter module directory'
    status=1
    continue
  }
  if (git fetch --quiet && git checkout --quiet "${commit_hash}"); then
    echo "Successfully checked out commit ${commit_hash} for ${module_name}"
  else
    error "Failed to checkout commit ${commit_hash} for ${module_name}"
    status=1
  fi
done

if [ $status = 0 ]; then
  echo 'All modules synced successfully.'
else
  echo 'Failed to sync all modules.'
fi
