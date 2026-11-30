#!/usr/bin/env bash
# test_recommend.sh - runs the advice rules on made-up days.
# Run from the project folder: ./tests/test_recommend.sh
# Limits used every time: rain 40%, cold 50°F, wind 15 mph.

echo "Rainy day (expect umbrella):"
./src/recommend.sh 60 70 5 40 50 15

echo "Cold morning (expect jacket):"
./src/recommend.sh 38 10 5 40 50 15

echo "Windy day (expect windy):"
./src/recommend.sh 60 10 20 40 50 15

echo "Nice day (expect enjoy the walk):"
./src/recommend.sh 60 10 5 40 50 15

echo "Rain exactly at the limit (expect umbrella):"
./src/recommend.sh 60 40 5 40 50 15
