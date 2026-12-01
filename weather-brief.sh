#!/usr/bin/env bash
# Gets today's weather and gives advice before heading outside.
# few tweaks after inital code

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

if [ "$1" = "--refresh" ]; then
    REFRESH="--refresh"
elif [ "$1" = "--save" ]; then
    SAVE="yes"
elif [ "$1" != "" ]; then
    echo "Error: unknown option $1 (try --help)"
    exit 1
fi

# Get the coordinates and limits from config.txt.
LAT=$(grep "^LAT=" "$CONFIG" | sed 's/LAT=//')
LON=$(grep "^LON=" "$CONFIG" | sed 's/LON=//')
RAIN_LIMIT=$(grep "^RAIN_CHANCE_THRESHOLD=" "$CONFIG" | sed 's/RAIN_CHANCE_THRESHOLD=//')
COLD_LIMIT=$(grep "^COLD_TEMP_F=" "$CONFIG" | sed 's/COLD_TEMP_F=//')
WIND_LIMIT=$(grep "^WINDY_MPH=" "$CONFIG" | sed 's/WINDY_MPH=//')

COUNT=$(echo "$LAT $LON $RAIN_LIMIT $COLD_LIMIT $WIND_LIMIT" | wc -w)

if [ "$COUNT" -ne 5 ]; then
    echo "Error: $CONFIG is missing one or more settings"
    exit 1
fi

FORECAST_FILE=$(./src/fetch_weather.sh "$LAT" "$LON" "$REFRESH")
ERROR=$(echo "$FORECAST_FILE" | grep -c "^Error:")

if [ "$ERROR" -gt 0 ]; then
    echo "$FORECAST_FILE"
    exit 1
fi

NUMBERS=$(./src/parse_weather.sh "$FORECAST_FILE")
ERROR=$(echo "$NUMBERS" | grep -c "^Error:")

if [ "$ERROR" -gt 0 ]; then
    echo "$NUMBERS"
    exit 1
fi

# The parser returns the four numbers on one line.
HIGH=$(echo "$NUMBERS" | awk '{print $1}')
LOW=$(echo "$NUMBERS" | awk '{print $2}')
RAIN=$(echo "$NUMBERS" | awk '{print $3}')
WIND=$(echo "$NUMBERS" | awk '{print $4}')

# Switch to cyan if rain reaches the limit.
COLOR="\033[1;33m"

if [ "$RAIN" -ge "$RAIN_LIMIT" ]; then
    COLOR="\033[1;36m"
fi

RESET="\033[0m"

# Keep the log readable without terminal colors.
if [ "$SAVE" = "yes" ]; then
    COLOR=""
    RESET=""
fi

BRIEF="cache/latest_brief.txt"

echo -e "${COLOR}Weather Brief - $(date)${RESET}" > "$BRIEF"
echo "High $HIGH°F | Low $LOW°F | Rain $RAIN% | Wind $WIND mph" >> "$BRIEF"

./src/recommend.sh "$LOW" "$RAIN" "$WIND" "$RAIN_LIMIT" "$COLD_LIMIT" "$WIND_LIMIT" >> "$BRIEF"

if [ "$SAVE" = "no" ]; then
    cat "$BRIEF"
else
    mkdir -p logs
    cat "$BRIEF" >> logs/briefs.txt
    echo "" >> logs/briefs.txt
fi
