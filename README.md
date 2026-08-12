# httpget-helpers

Curl wrappers that print the HTTP status code and request timing on one line.
`bin/httpget` reads its defaults from `config/curl-helpers.toml`, so repeated
endpoint probes stay short on the command line.

## Quick start

```sh
git clone https://github.com/asy3d/httpget-helpers
cd httpget-helpers
bin/httpget -o /tmp/body.json https://api.internal/health
```

```text
status=200 total=143ms connect=21ms
```

## Flags

| Flag | Default | Meaning |
| --- | --- | --- |
| `-X, --request` | `GET` | HTTP method |
| `-H, --header` | none | repeatable request header |
| `-d, --data` | none | request body |
| `-o, --output` | none | copy the body to this file |
| `-c, --config` | `config/curl-helpers.toml` | config file path |
| `-h, --help` | | usage text |

## Config keys

| Key | Default | Meaning |
| --- | --- | --- |
| `timeout` | `10` | curl `--max-time`, in seconds |
| `show_body` | `1` | print the body when `-o` is absent |
| `timing_format` | `ms` | `ms` for compact times, `raw` for bare milliseconds |
| `user_agent` | `httpget/1.0` | default User-Agent header |

Unknown keys abort the run instead of being ignored.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | request completed, status below 400 |
| `7` | curl failed (DNS, TLS, timeout) |
| `22` | response status 400 or higher |
| `64` | bad usage |
| `78` | config file missing or unknown key |

## Sample run

```sh
bin/httpget -X POST -H 'Content-Type: application/json' \
  -d '{"probe":"ping"}' https://api.internal/probe
```

```text
status=201 total=1.204s connect=18ms
{"accepted":true}
```

## Tests

```sh
tests/run_tests.sh
```

The suite sources `lib/config.bash` and `lib/timing.bash` directly, so it runs
without curl or network access.
