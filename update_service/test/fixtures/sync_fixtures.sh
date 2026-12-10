#!/bin/sh
# Refreshes the store responses used by the tests with their current state.
# Run from anywhere; files are written next to this script.
set -eu
cd "$(dirname "$0")"

UA="Mozilla/5.0"
curl -fsSL -A "$UA" "https://play.google.com/store/apps/details?id=org.mozilla.firefox" -o playstore_firefox.html
curl -fsSL "https://itunes.apple.com/lookup?bundleId=org.mozilla.ios.Firefox" -o appstore_firefox.json
