#!/usr/bin/env bash
# Main script for getting today's weather and printing a quick brief.

CONFIG="config/config.txt"

if [ "$1" = "--help" ]; then
    echo "Usage: ./weather-brief.sh [--refresh] [--save] [--help]"
    echo "  --refresh   download a new forecast instead of using the saved one"
    echo "  --save      add the brief to logs/briefs.txt instead of printing it"
    echo "Change your location and limits in $CONFIG"
    exit 0
fi

REFRESH=""
SAVE="no"

case "$1" in
    "")
        ;;
    "--refresh")
        REFRESH="--refresh"
        ;;
    "--save")
        SAVE="yes"
        ;;
    *)
        echo "Error: unknown option $1 (try --help)"
        exit 1
        ;;
esac

# Read the location and weather limits from the config.
if [ ! -f "$CONFIG" ]; then
    echo "Error: can't find $CONFIG"
    exit 1
fi

LAT=$(grep "^LAT=" "$CONFIG" | sed 's/LAT=//')
LON=$(grep "^LON=" "$CONFIG" | sed 's/LON=//')
RAIN_LIMIT=$(grep "^RAIN_CHANCE_THRESHOLD=" "$CONFIG" | sed 's/RAIN_CHANCE_THRESHOLD=//')
COLD_LIMIT=$(grep "^COLD_TEMP_F=" "$CONFIG" | sed 's/COLD_TEMP_F=//')
WIND_LIMIT=$(grep "^WINDY_MPH=" "$CONFIG" | sed 's/WINDY_MPH=//')

if [ -z "$LAT" ] || [ -z "$LON" ] || [ -z "$RAIN_LIMIT" ] || [ -z "$COLD_LIMIT" ] || [ -z "$WIND_LIMIT" ]; then
    echo "Error: $CONFIG is missing one or more settings"
    exit 1
fi

# Get the forecast first, then pull out the numbers we need.
if ! FORECAST_FILE=$(./src/fetch_weather.sh "$LAT" "$LON" "$REFRESH"); then
    echo "$FORECAST_FILE"
    exit 1
fi

if ! NUMBERS=$(./src/parse_weather.sh "$FORECAST_FILE"); then
    echo "$NUMBERS"
    exit 1
fi

read -r HIGH LOW RAIN WIND <<< "$NUMBERS"

# Use cyan instead of yellow if rain is likely.
COLOR="\033[1;33m"

if [ "$RAIN" -ge "$RAIN_LIMIT" ]; then
    COLOR="\033[1;36m"
fi

RESET="\033[0m"

# Don't put color codes in the saved log.
if [ "$SAVE" = "yes" ]; then
    COLOR=""
    RESET=""
fi

BRIEF="cache/latest_brief.txt"

printf '%b\n' "${COLOR}Weather Brief - $(date)${RESET}" > "$BRIEF"

echo "High $HIGH°F | Low $LOW°F | Rain $RAIN% | Wind $WIND mph" >> "$BRIEF"

./src/recommend.sh "$LOW" "$RAIN" "$WIND" "$RAIN_LIMIT" "$COLD_LIMIT" "$WIND_LIMIT" >> "$BRIEF"

if [ "$SAVE" = "no" ]; then
    cat "$BRIEF"
else
    mkdir -p logs
    cat "$BRIEF" >> logs/briefs.txt
    echo "" >> logs/briefs.txt
fi
