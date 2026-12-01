#!/usr/bin/env bash
# Gets today's forecast from Open-Meteo and keeps a local copy.

if [ $# -lt 2 ]; then
    echo "Error: usage is ./src/fetch_weather.sh LAT LON [--refresh]"
    exit 1
fi

LAT="$1"
LON="$2"
REFRESH="$3"

CACHE="cache/forecast.json"
PLACE_FILE="cache/forecast.key"
DOWNLOAD="cache/download.json"

mkdir -p cache
SAVED_PLACE=$(cat "$PLACE_FILE" 2>/dev/null)

# Only reuse the forecast if it's under an hour old and for the same location.
if [ "$REFRESH" = "" ] && [ -f "$CACHE" ]; then
    FRESH=$(find "$CACHE" -mmin -60 | wc -l)

    if [ "$FRESH" -gt 0 ] && [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
        echo "$CACHE"
        exit 0
    fi
fi

URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON"
URL="$URL&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max"
URL="$URL&temperature_unit=fahrenheit&wind_speed_unit=mph&timezone=auto&forecast_days=1"

# Download separately so a failed request doesn't replace the saved forecast.
rm -f "$DOWNLOAD"

if curl -s -o "$DOWNLOAD" "$URL"; then

    if grep -qE '"error": ?true' "$DOWNLOAD"; then
        echo "Error: the weather API rejected $LAT, $LON - check LAT and LON in config/config.txt"
        exit 1
    fi

    if grep -q "temperature_2m_max" "$DOWNLOAD"; then
        if mv "$DOWNLOAD" "$CACHE" && echo "$LAT,$LON" > "$PLACE_FILE"; then
            echo "$CACHE"
            exit 0
        fi

        echo "Error: couldn't save the forecast"
        exit 1
    fi
fi

# If the API isn't reachable, use the last forecast for this location.
if [ -f "$CACHE" ] && [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
    echo "$CACHE"
    exit 0
fi

echo "Error: couldn't reach the weather API and there is no saved forecast (are you offline?)"
exit 1
