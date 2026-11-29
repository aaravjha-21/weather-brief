#!/usr/bin/env bash
# fetch_weather.sh — make sure cache/forecast.json holds a recent forecast, then print its path.
# Usage: fetch_weather.sh LATITUDE LONGITUDE [--refresh]
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

API_URL="https://api.open-meteo.com/v1/forecast"
CACHE_FILE="$CACHE_DIR/forecast.json"
KEY_FILE="$CACHE_DIR/forecast.key"   # remembers which location the cached file is for
MAX_AGE_MIN=60

[ $# -ge 2 ] || die 2 "usage: fetch_weather.sh LATITUDE LONGITUDE [--refresh]"
LAT=$1
LON=$2
REFRESH=${3:-}
CACHE_KEY="$LAT,$LON"

# The key check matters: without it, changing config/config.txt to a new city would
# keep serving the old city's forecast for up to an hour.
cache_matches_location() {
  [ -s "$CACHE_FILE" ] && [ "$(cat "$KEY_FILE" 2>/dev/null)" = "$CACHE_KEY" ]
}

# find -mmin is used instead of stat because stat's flags differ between macOS and Linux.
cache_is_fresh() {
  cache_matches_location && [ -n "$(find "$CACHE_FILE" -mmin "-$MAX_AGE_MIN" 2>/dev/null)" ]
}

if [ "$REFRESH" != "--refresh" ] && cache_is_fresh; then
  echo "$CACHE_FILE"
  exit 0
fi

mkdir -p "$CACHE_DIR"
# Download to a temp file first so a failed request never clobbers a good cache.
tmp="$(mktemp "$CACHE_DIR/forecast.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

url="$API_URL?latitude=$LAT&longitude=$LON"
url+="&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max"
url+="&temperature_unit=fahrenheit&wind_speed_unit=mph&timezone=auto&forecast_days=1"

curl --silent --fail --max-time 10 --output "$tmp" "$url"
status=$?

case $status in
  0) ;;
  22)
    # --fail turns HTTP 4xx into exit 22. Open-Meteo answers 400 for impossible coordinates.
    die 4 "the weather API rejected the request; check LATITUDE and LONGITUDE in config/config.txt"
    ;;
  *)
    # Network trouble. An old forecast for the same place beats no forecast at all.
    if cache_matches_location; then
      warn "no network, showing a cached forecast that may be out of date"
      echo "$CACHE_FILE"
      exit 0
    fi
    die 3 "could not reach the weather API and there is no cached forecast (are you offline?)"
    ;;
esac

# A 200 response can still lack the fields we need, so check before caching it.
if ! jq -e '.daily.temperature_2m_max[0]' "$tmp" >/dev/null 2>&1; then
  die 4 "the weather API returned data in an unexpected format"
fi

mv "$tmp" "$CACHE_FILE"
echo "$CACHE_KEY" > "$KEY_FILE"
echo "$CACHE_FILE"
