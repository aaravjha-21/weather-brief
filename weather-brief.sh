#!/usr/bin/env bash
# weather-brief.sh - tells you if you need an umbrella or jacket today.
# Usage (from the project folder): ./weather-brief.sh [--refresh] [--help]
#
# Steps: read config -> fetch forecast -> parse numbers -> print advice

CONFIG="config/config.txt"

# --- 1. Read the option ---
if [ "$1" = "--help" ]; then
    echo "Usage: ./weather-brief.sh [--refresh] [--help]"
    echo "  --refresh   download a new forecast instead of using the saved one"
    echo "Change your location and limits in $CONFIG"
    exit 0
fi

REFRESH=""
OPTION_OK="no"
if [ "$1" = "" ]; then
    OPTION_OK="yes"
fi
if [ "$1" = "--refresh" ]; then
    REFRESH="--refresh"
    OPTION_OK="yes"
fi
if [ $OPTION_OK = "no" ]; then
    echo "Error: unknown option $1 (try --help)"
    exit 1
fi

# --- 2. Read the config ---
# Each line looks like LAT=40.4259. grep finds the line,
# sed deletes the "LAT=" part, leaving just the value.
LAT=$(grep "^LAT=" $CONFIG 2> /dev/null | sed 's/LAT=//')
LON=$(grep "^LON=" $CONFIG 2> /dev/null | sed 's/LON=//')
RAIN_LIMIT=$(grep "^RAIN_CHANCE_THRESHOLD=" $CONFIG 2> /dev/null | sed 's/RAIN_CHANCE_THRESHOLD=//')
COLD_LIMIT=$(grep "^COLD_TEMP_F=" $CONFIG 2> /dev/null | sed 's/COLD_TEMP_F=//')
WIND_LIMIT=$(grep "^WINDY_MPH=" $CONFIG 2> /dev/null | sed 's/WINDY_MPH=//')

# If the file is missing or a setting is blank, we'll have fewer than 5 words.
COUNT=$(echo $LAT $LON $RAIN_LIMIT $COLD_LIMIT $WIND_LIMIT | wc -w)
if [ $COUNT -ne 5 ]; then
    echo "Error: $CONFIG is missing or doesn't have all 5 settings"
    echo "It needs LAT, LON, RAIN_CHANCE_THRESHOLD, COLD_TEMP_F and WINDY_MPH"
    exit 1
fi

# --- 3. Get the forecast ---
# fetch_weather.sh prints the forecast file's path, or a line starting
# with "Error" (no internet, bad location) that we show to the user.
FORECAST_FILE=$(./src/fetch_weather.sh $LAT $LON $REFRESH)
FAILED=$(echo "$FORECAST_FILE" | grep -c "Error")
if [ $FAILED -gt 0 ]; then
    echo "$FORECAST_FILE"
    exit 1
fi

# --- 4. Pull out the numbers ---
NUMBERS=$(./src/parse_weather.sh $FORECAST_FILE)
FAILED=$(echo "$NUMBERS" | grep -c "Error")
if [ $FAILED -gt 0 ]; then
    echo "$NUMBERS"
    exit 1
fi

HIGH=$(echo $NUMBERS | awk '{print $1}')
LOW=$(echo $NUMBERS | awk '{print $2}')
RAIN=$(echo $NUMBERS | awk '{print $3}')
WIND=$(echo $NUMBERS | awk '{print $4}')

# --- 5. Print the brief ---
# ANSI color codes: cyan title on rainy days, yellow otherwise.
COLOR="\033[1;33m"
if [ $RAIN -ge $RAIN_LIMIT ]; then
    COLOR="\033[1;36m"
fi
RESET="\033[0m"

echo -e "${COLOR}Weather Brief - $(date)${RESET}"
echo "High $HIGH°F | Low $LOW°F | Rain $RAIN% | Wind $WIND mph"
./src/recommend.sh $LOW $RAIN $WIND $RAIN_LIMIT $COLD_LIMIT $WIND_LIMIT
