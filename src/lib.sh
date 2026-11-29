#!/usr/bin/env bash
# lib.sh — shared helpers, sourced by every other script in this project.

# Scripts live in src/, so the project root (where cache/ and config/ live) is one level up.
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SRC_DIR")"
CACHE_DIR="${WEATHER_BRIEF_CACHE_DIR:-$ROOT_DIR/cache}"

# printf and awk must treat "." as the decimal separator, whatever the user's locale.
export LC_NUMERIC=C

# cron starts with a tiny PATH, so jq (installed by Homebrew) would not be found there.
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

# Exit codes, so callers and cron logs can tell failures apart:
#   2 = bad usage or config, 3 = network problem, 4 = bad location or bad API data
die() {
  local code=$1
  shift
  echo "weather-brief: $*" >&2
  exit "$code"
}

warn() {
  echo "weather-brief: warning: $*" >&2
}
