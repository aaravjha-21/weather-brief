# Weather Brief

A Bash command-line tool that tells you in one glance whether you need an umbrella or a jacket today.

## The Problem

Every morning I open a weather app and read through temperature, rain chance, and wind to figure out whether I need a jacket or an umbrella. It's more information than I need, and I've still gotten caught in rain I could have planned for. I walk to class every day and just want a quick answer.

Weather Brief fetches today's forecast and prints a short summary (high, low, rain chance, and wind) plus plain-English advice like "Bring an umbrella" or "Wear a jacket."

## How It Works

![System diagram](docs/system_diagram.png)

`weather-brief.sh` is the entry point. It runs four steps, each handled by its own small script:

1. **Read settings:** loads my location and limits from `config/config.txt` and stops with a clear message if anything is missing.
2. **Fetch:** `src/fetch_weather.sh` downloads today's forecast from the Open-Meteo API with `curl` and caches it in `cache/forecast.json`. If the cache is under an hour old and for the same location, it's reused instead of calling the API again. If there's no internet, it falls back to the cached forecast.
3. **Parse:** `src/parse_weather.sh` uses `jq` to pull out the high, low, rain chance, and max wind, and `sed` to cut them to whole numbers.
4. **Recommend:** `src/recommend.sh` compares those numbers to the limits in the config and prints the advice.

The header is colored cyan on rainy days and yellow otherwise.

## Tech Stack

- **Language:** Bash
- **Tools:** `curl` (download the forecast), `jq` (read the JSON), `grep`, `sed`, `awk`, `wc`, `find`, `date`, `cron`
- **Data source:** [Open-Meteo](https://open-meteo.com/) forecast API (free, no API key)
- **Storage:** `config/config.txt` (location and limits), `cache/forecast.json` (saved forecast), `logs/briefs.txt` (saved morning briefs)

## Setup

You need `bash`, `curl`, `jq`, and `git`.

```bash
# 1. Install jq if you don't have it
brew install jq            # macOS
sudo apt install jq        # Ubuntu / WSL

# 2. Clone the repo
git clone https://github.com/aaravjha-21/weather-brief.git
cd weather-brief

# 3. Make the scripts executable
chmod +x weather-brief.sh src/*.sh tests/*.sh

# 4. Run it
./weather-brief.sh
```

### Changing the location or limits

Edit `config/config.txt`. The defaults are for Purdue (West Lafayette, IN):

```
LAT=40.4259
LON=-86.9081
RAIN_CHANCE_THRESHOLD=40
COLD_TEMP_F=50
WINDY_MPH=15
```

- `RAIN_CHANCE_THRESHOLD`: rain chance (%) at or above which you get "Bring an umbrella"
- `COLD_TEMP_F`: morning low (°F) below which you get "Wear a jacket"
- `WINDY_MPH`: wind speed (mph) at or above which you get the wind warning

Keep each line as `KEY=value` with no spaces or comments on the line.

You can look up any city's latitude and longitude on [latlong.net](https://www.latlong.net/).

## Usage

Run every command from inside the `weather-brief` folder.

```
./weather-brief.sh            # today's brief (uses the cache if it's fresh)
./weather-brief.sh --refresh  # ignore the cache and download a new forecast
./weather-brief.sh --save     # append the brief to logs/briefs.txt (for cron)
./weather-brief.sh --help     # show options
./tests/test_recommend.sh     # try the advice rules on made-up days (no internet needed)
```

### Example

Input:

```bash
./weather-brief.sh
```

Output:

```
Weather Brief - Sun Nov 29 21:42:23 EST 2026
High 44°F | Low 39°F | Rain 100% | Wind 14 mph
Bring an umbrella - 100% chance of rain.
Wear a jacket - it gets down to 39°F.
```

On a nice day:

```
Weather Brief - Mon Nov 30 07:30:00 EST 2026
High 64°F | Low 52°F | Rain 10% | Wind 6 mph
No umbrella or jacket needed. Enjoy the walk!
```

Errors are explained instead of crashing:

```
$ ./weather-brief.sh          # with Wi-Fi off and no saved forecast
Error: couldn't reach the weather API and there is no saved forecast (are you offline?)
```

### Getting a brief automatically every morning (cron)

Open your crontab with `crontab -e` and add this line, replacing the path with where you cloned the repo (on WSL, start cron first with `sudo service cron start`):

```
30 7 * * 1-5 cd /full/path/to/weather-brief; ./weather-brief.sh --save
```

This runs at 7:30 AM on weekdays and adds that day's brief to `logs/briefs.txt`.

## Testing

Run the recommendation tests with:

    bash tests/test_recommend.sh

The tests cover different weather conditions, values right at
the limits, and days when multiple warnings are needed.

## Roadmap

**MVP**
- [x] Set up the Git repo, folder structure, and README
- [x] Fetch the forecast with `curl` (`fetch_weather.sh`)
- [x] Cache the forecast and reuse it if under an hour old
- [x] Parse high, low, rain chance, and wind with `jq` (`parse_weather.sh`)
- [x] Read location and limits from `config.txt`
- [x] Turn the numbers into advice (`recommend.sh`)
- [x] Handle no network, bad location, and a missing config
- [x] Combine everything into `weather-brief.sh` with `--help`

**Version 2.0 and later**
- [x] Automatic morning brief with cron (`--save` writes to `logs/briefs.txt`)
- [ ] Send the morning brief as an email or text instead of a file
- [ ] Multi-day outlook
- [ ] Multiple saved locations
- [ ] Severe weather alerts

## Demo

[Video walkthrough](https://www.youtube.com/watch?v=11fID6beorg)
