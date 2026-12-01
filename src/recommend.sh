#!/usr/bin/env bash
# Checks today's weather against the limits set in config.txt.

if [ $# -ne 6 ]; then
    echo "Error: usage is ./src/recommend.sh LOW RAIN WIND RAIN_LIMIT COLD_LIMIT WIND_LIMIT"
    exit 1
fi

LOW="$1"
RAIN="$2"
WIND="$3"
RAIN_LIMIT="$4"
COLD_LIMIT="$5"
WIND_LIMIT="$6"

NICE_DAY="yes"

if [ "$RAIN" -ge "$RAIN_LIMIT" ]; then
    echo "Bring an umbrella - $RAIN% chance of rain."
    NICE_DAY="no"
fi

# I use the low since mornings are usually colder when walking to class.
if [ "$LOW" -lt "$COLD_LIMIT" ]; then
    echo "Wear a jacket - it gets down to $LOW°F."
    NICE_DAY="no"
fi

if [ "$WIND" -ge "$WIND_LIMIT" ]; then
    echo "It's windy - up to $WIND mph."
    NICE_DAY="no"
fi

if [ "$NICE_DAY" = "yes" ]; then
    echo "No umbrella or jacket needed. Enjoy the walk!"
fi
