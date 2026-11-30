#!/usr/bin/env bash
# fetch_weather.sh - gets today's forecast and prints where it's saved.
# Usage (from the project folder): ./src/fetch_weather.sh LAT LON [--refresh]
# Prints: cache/forecast.json   (or a line starting with "Error:")

if [ $# -lt 2 ]; then
    echo "Error: usage is ./src/fetch_weather.sh LAT LON [--refresh]"
    exit 1
fi

LAT=$1
LON=$2
REFRESH=$3

CACHE="cache/forecast.json"
PLACE_FILE="cache/forecast.key"      # remembers which location the cache is for
DOWNLOAD="cache/download.json"

mkdir cache 2> /dev/null             # 2> /dev/null hides "already exists"
SAVED_PLACE=$(cat $PLACE_FILE 2> /dev/null)

# --- 1. Reuse the saved forecast if it's under an hour old ---
# The place check matters: without it, changing config.txt to a new city
# would keep showing the old city's forecast for up to an hour.
# find -mmin -60 prints the file only if it was changed in the last 60 minutes.
if [ "$REFRESH" = "" ]; then
    FRESH=$(find $CACHE -mmin -60 2> /dev/null | wc -l)
    if [ $FRESH -gt 0 ]; then
        if [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
            echo $CACHE
            exit 0
        fi
    fi
fi

# --- 2. Download a new forecast ---
URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON"
URL="$URL&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max"
URL="$URL&temperature_unit=fahrenheit&wind_speed_unit=mph&timezone=auto&forecast_days=1"

# Download into a separate file first, so a failed download never
# overwrites a good saved forecast. Delete the old one so we can't
# mistake it for a new download.
rm $DOWNLOAD 2> /dev/null
curl -s -o $DOWNLOAD "$URL"

# Count matching lines (0 if the download failed and the file doesn't exist).
GOT_FORECAST=$(cat $DOWNLOAD 2> /dev/null | grep -c "temperature_2m_max")
BAD_PLACE=$(cat $DOWNLOAD 2> /dev/null | grep -c -E '"error": ?true')

# Open-Meteo answers {"error":true, ...} for impossible coordinates.
if [ $BAD_PLACE -gt 0 ]; then
    echo "Error: the weather API rejected $LAT, $LON - check LAT and LON in config/config.txt"
    exit 1
fi

if [ $GOT_FORECAST -gt 0 ]; then
    cat $DOWNLOAD > $CACHE
    echo "$LAT,$LON" > $PLACE_FILE
    echo $CACHE
    exit 0
fi

# --- 3. No internet: an old forecast for the same place beats nothing ---
if [ "$SAVED_PLACE" = "$LAT,$LON" ]; then
    echo $CACHE
    exit 0
fi

echo "Error: couldn't reach the weather API and there is no saved forecast (are you offline?)"
exit 1
