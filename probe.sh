#!/bin/bash
# iTunes search via clean IP (Apple rate-limited the VPS)
set -u
q() { curl -s --max-time 20 -A "iTunes/12.8 (Macintosh; OS X 10.14.6) AppleWebKit/605.1.15" "https://itunes.apple.com/search?term=$1&entity=software&country=$2&limit=25" | head -c 4000; echo; }
for c in us gb ca au de fr; do
  echo "== country $c : SetPoint+Programmer"
  q "SetPoint+Programmer" $c
  sleep 1
done
echo "== us : SetPoint (dev attr)"
curl -s --max-time 20 -A "iTunes/12.8 (Macintosh; OS X 10.14.6)" "https://itunes.apple.com/search?term=SetPoint&attribute=softwareDeveloper&entity=software&country=us&limit=25" | head -c 4000; echo
echo "== amp-api public search (unauth)"
curl -s --max-time 20 "https://amp-api.apps.apple.com/v1/catalog/us/apps?filter[name]=SetPoint" | head -c 600; echo
exit 0
