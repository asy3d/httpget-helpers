# shellcheck shell=bash
# Timing conversion and formatting for httpget.

seconds_to_ms() {
  local value=${1:-0}
  local int frac
  int=${value%%.*}
  if [ "$int" = "$value" ]; then
    frac=0
  else
    frac=${value#*.}
  fi
  frac="${frac}000"
  frac=${frac:0:3}
  int=${int:-0}
  printf '%d\n' "$((10#$int * 1000 + 10#$frac))"
}

format_duration() {
  local ms=${1:-}
  case $ms in
    ''|*[!0-9]*)
      printf 'n/a\n'
      return 0
      ;;
  esac
  if [ "$ms" -lt 1000 ]; then
    printf '%dms\n' "$ms"
    return 0
  fi
  printf '%d.%03ds\n' "$((ms / 1000))" "$((ms % 1000))"
}

timing_line() {
  local status=$1 total=$2 connect=$3 label=${4:-ms}
  local total_text connect_text
  if [ "$label" = "raw" ]; then
    total_text="${total}ms"
    connect_text="${connect}ms"
  else
    total_text=$(format_duration "$total")
    connect_text=$(format_duration "$connect")
  fi
  printf 'status=%s total=%s connect=%s\n' "$status" "$total_text" "$connect_text"
}
