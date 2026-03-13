should_process_module() {
  name="$1"

  if [ -n "${MODULES:-}" ]; then
    echo "${MODULES}" | grep --quiet --word-regexp "${name}" || return 1
  fi

  if [ -n "${SKIP_MODULES:-}" ]; then
    echo "${SKIP_MODULES}" | grep --quiet --word-regexp "${name}" && return 1
  fi

  return 0
}
