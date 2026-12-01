#!/usr/bin/env bash
# Pulls today's high, low, rain chance and wind from the saved forecast.

if [ $# -ne 1 ]; then
    echo "Error: usage is ./src/parse_weather.sh FORECAST_FILE"
    exit 1
fi

FILE="$1"

if [ ! -f "$FILE" ]; then
    echo "Error: couldn't find $FILE"
    exit 1
fi

# [0] gets today's forecast, and sed removes the decimals for Bash comparisons.
HIGH=$(jq '.daily.temperature_2m_max[0]' "$FILE" 2>/dev/null | sed 's/\..*//')
LOW=$(jq '.daily.temperature_2m_min[0]' "$FILE" 2>/dev/null | sed 's/\..*//')
RAIN=$(jq '.daily.precipitation_probability_max[0]' "$FILE" 2>/dev/null | sed 's/\..*//')
WIND=$(jq '.daily.wind_speed_10m_max[0]' "$FILE" 2>/dev/null | sed 's/\..*//')

NUMBERS="$HIGH $LOW $RAIN $WIND"

# Check that all four values are whole numbers before passing them back.
VALID=$(echo "$NUMBERS" | grep -c -E '^-?[0-9]+ -?[0-9]+ -?[0-9]+ -?[0-9]+$')

if [ "$VALID" -eq 0 ]; then
    echo "Error: couldn't read the forecast in $FILE"
    exit 1
fi

echo "$NUMBERS"
