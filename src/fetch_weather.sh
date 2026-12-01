#!/usr/bin/env bash
# Gets the forecast from Open-Meteo and saves it for later.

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

# Make sure the saved forecast is recent and for the right location.
if [ "$REFRESH" = "" ]; then
    FRESH=$(find "$CACHE" -mmin -60 2>/dev/null | wc -l)

    if [ "$FRESH" -gt 0 ]; then
        if [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
            echo "$CACHE"
            exit 0
        fi
    fi
fi

URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON"
URL="$URL&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max"
URL="$URL&temperature_unit=fahrenheit&wind_speed_unit=mph&timezone=auto&forecast_days=1"

# Keep the old forecast until we know the new download worked.
rm -f "$DOWNLOAD"

if curl -s -o "$DOWNLOAD" "$URL"; then
    BAD_PLACE=$(grep -c -E '"error": ?true' "$DOWNLOAD")
    GOT_FORECAST=$(grep -c "temperature_2m_max" "$DOWNLOAD")

    if [ "$BAD_PLACE" -gt 0 ]; then
        echo "Error: the weather API rejected $LAT, $LON - check LAT and LON in config/config.txt"
        exit 1
    fi

    if [ "$GOT_FORECAST" -gt 0 ]; then
        if mv "$DOWNLOAD" "$CACHE"; then
            echo "$LAT,$LON" > "$PLACE_FILE"
            echo "$CACHE"
            exit 0
        fi

        echo "Error: couldn't save the forecast"
        exit 1
    fi
fi

# Use the previous forecast if the internet isn't working.
if [ -f "$CACHE" ]; then
    if [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
        echo "$CACHE"
        exit 0
    fi
fi

echo "Error: couldn't reach the weather API and there is no saved forecast (are you offline?)"
exit 1
