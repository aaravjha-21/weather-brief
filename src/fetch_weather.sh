#!/usr/bin/env bash
# fetch_weather.sh — download today's forecast from Open-Meteo into cache/forecast.json.
# Usage: fetch_weather.sh LATITUDE LONGITUDE
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[ $# -eq 2 ] || die 2 "usage: fetch_weather.sh LATITUDE LONGITUDE"

mkdir -p "$CACHE_DIR"
url="https://api.open-meteo.com/v1/forecast?latitude=$1&longitude=$2"
url+="&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max"
url+="&temperature_unit=fahrenheit&wind_speed_unit=mph&timezone=auto&forecast_days=1"

curl --silent --fail --max-time 10 --output "$CACHE_DIR/forecast.json" "$url" \
  || die 3 "could not download the forecast"
echo "$CACHE_DIR/forecast.json"
