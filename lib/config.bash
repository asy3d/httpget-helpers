# shellcheck shell=bash
# Flat TOML reader for config/curl-helpers.toml.

config_trim() {
  local text=$1
  text=${text#"${text%%[![:space:]]*}"}
  text=${text%"${text##*[![:space:]]}"}
  printf '%s' "$text"
}

config_defaults() {
  CONFIG_TIMEOUT=10
  CONFIG_SHOW_BODY=1
  CONFIG_TIMING_FORMAT=ms
  CONFIG_USER_AGENT="httpget/1.0"
}

config_set() {
  local key=$1 value=$2
  case $key in
    timeout) CONFIG_TIMEOUT=$value ;;
    show_body) CONFIG_SHOW_BODY=$value ;;
    timing_format) CONFIG_TIMING_FORMAT=$value ;;
    user_agent) CONFIG_USER_AGENT=$value ;;
    *)
      printf 'config: unknown key %s\n' "$key" >&2
      return 1
      ;;
  esac
}

config_load() {
  local file=$1 line key value
  if [ ! -f "$file" ]; then
    printf 'config: missing %s\n' "$file" >&2
    return 1
  fi
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%%#*}
    line=$(config_trim "$line")
    [ -n "$line" ] || continue
    case $line in
      \[?*\]) continue ;;
    esac
    key=$(config_trim "${line%%=*}")
    value=$(config_trim "${line#*=}")
    value=${value#\"}
    value=${value%\"}
    value=${value#\'}
    value=${value%\'}
    config_set "$key" "$value" || return 1
  done < "$file"
  return 0
}
