#!/usr/bin/env bash
# parse_weather.sh - reads today's numbers from the saved forecast.
# Usage:  ./src/parse_weather.sh FORECAST_FILE
# Prints: HIGH LOW RAIN WIND   (example: 47 34 65 17)

if [ $# -ne 1 ]; then
    echo "Error: usage is ./src/parse_weather.sh FORECAST_FILE"
    exit 1
fi

FILE=$1

# jq pulls one value out of the JSON. [0] means today, because the API
# gives one value per day. sed 's/\..*//' cuts off the decimal part
# (61.7 -> 61) because bash's -ge / -lt can only compare whole numbers.
# 2> /dev/null hides jq's own error if the file is missing or broken.
HIGH=$(jq '.daily.temperature_2m_max[0]' "$FILE" 2> /dev/null | sed 's/\..*//')
LOW=$(jq '.daily.temperature_2m_min[0]' "$FILE" 2> /dev/null | sed 's/\..*//')
RAIN=$(jq '.daily.precipitation_probability_max[0]' "$FILE" 2> /dev/null | sed 's/\..*//')
WIND=$(jq '.daily.wind_speed_10m_max[0]' "$FILE" 2> /dev/null | sed 's/\..*//')

NUMBERS="$HIGH $LOW $RAIN $WIND"

# Make sure we really got 4 whole numbers (a missing value would show up
# as "null" or nothing). The regex means: 4 numbers, each maybe negative.
VALID=$(echo "$NUMBERS" | grep -c -E '^-?[0-9]+ -?[0-9]+ -?[0-9]+ -?[0-9]+$')
if [ $VALID -eq 0 ]; then
    echo "Error: couldn't read the forecast in $FILE"
    exit 1
fi

echo "$NUMBERS"
