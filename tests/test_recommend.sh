#!/usr/bin/env bash
# Try different weather conditions using the same limits.

echo "Rainy day (expect umbrella):"
./src/recommend.sh 60 70 5 40 50 15

echo "Cold morning (expect jacket):"
./src/recommend.sh 38 10 5 40 50 15

echo "Windy day (expect windy):"
./src/recommend.sh 60 10 20 40 50 15

echo "Nice day (expect enjoy the walk):"
./src/recommend.sh 60 10 5 40 50 15

# Check what happens right at the limits.
echo "Rain at the limit (expect umbrella):"
./src/recommend.sh 60 40 5 40 50 15

echo "Wind at the limit (expect windy):"
./src/recommend.sh 60 10 15 40 50 15

echo "Temperature at the limit (expect enjoy the walk):"
./src/recommend.sh 50 10 5 40 50 15

echo "Cold, rainy and windy day (expect all three):"
./src/recommend.sh 35 80 20 40 50 15
