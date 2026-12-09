#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

# shellcheck source=../lib/config.bash
. "$repo_root/lib/config.bash"
# shellcheck source=../lib/timing.bash
. "$repo_root/lib/timing.bash"

failures=0
checks=0

expect_eq() {
  local label=$1 expected=$2 actual=$3
  checks=$((checks + 1))
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s: expected %s got %s\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

expect_eq "seconds_to_ms whole" 3000 "$(seconds_to_ms 3)"
expect_eq "seconds_to_ms fraction" 250 "$(seconds_to_ms 0.250)"
expect_eq "seconds_to_ms short fraction" 120 "$(seconds_to_ms .12)"
expect_eq "format_duration ms" "450ms" "$(format_duration 450)"
expect_eq "format_duration seconds" "2.500s" "$(format_duration 2500)"
expect_eq "format_duration empty" "n/a" "$(format_duration '')"
expect_eq "timing_line" "status=200 total=143ms connect=21ms" "$(timing_line 200 143 21 ms)"
expect_eq "timing_line raw" "status=500 total=1200ms connect=90ms" "$(timing_line 500 1200 90 raw)"

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/httpget-tests.XXXXXX")
trap 'rm -rf "$tmp_dir"' EXIT

cat > "$tmp_dir/good.toml" <<'TOML'
# sample config
timeout = 25
show_body = 0
user_agent = "probe/2.0"
TOML

config_defaults
config_load "$tmp_dir/good.toml"
expect_eq "config timeout" 25 "$CONFIG_TIMEOUT"
expect_eq "config show_body" 0 "$CONFIG_SHOW_BODY"
expect_eq "config user_agent" "probe/2.0" "$CONFIG_USER_AGENT"
expect_eq "config default format" "ms" "$CONFIG_TIMING_FORMAT"

printf 'bogus_key = 1\n' > "$tmp_dir/bad.toml"
if config_load "$tmp_dir/bad.toml" 2>/dev/null; then
  expect_eq "unknown key rejected" "rejected" "accepted"
else
  expect_eq "unknown key rejected" "rejected" "rejected"
fi

if config_load "$tmp_dir/missing.toml" 2>/dev/null; then
  expect_eq "missing file rejected" "rejected" "accepted"
else
  expect_eq "missing file rejected" "rejected" "rejected"
fi

printf '%d checks, %d failures\n' "$checks" "$failures"
[ "$failures" -eq 0 ]
