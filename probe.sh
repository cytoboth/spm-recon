#!/bin/bash
set -u
for c in us gb ca au; do
  echo "== $c"
  curl -s --max-time 25 "https://itunes.apple.com/search?term=SetPoint+Programmer&entity=software&country=$c&limit=50" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); [print(x.get('trackId'),'|',x.get('bundleId'),'|',x.get('trackName'),'|',x.get('sellerName')) for x in d.get('results',[])]"
  sleep 1
done
echo "== us dev search: SetPoint"
curl -s --max-time 25 "https://itunes.apple.com/search?term=SetPoint&attribute=softwareDeveloper&entity=software&country=us&limit=50" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); [print(x.get('trackId'),'|',x.get('bundleId'),'|',x.get('trackName'),'|',x.get('sellerName')) for x in d.get('results',[])]"
echo "== us name search: SetPoint Programmer (attr allTrackNames)"
curl -s --max-time 25 "https://itunes.apple.com/search?term=Programmer&attribute=allTrackNames&entity=software&country=us&limit=50" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); [print(x.get('trackId'),'|',x.get('bundleId'),'|',x.get('trackName'),'|',x.get('sellerName')) for x in d.get('results',[]) if 'setpoint' in (x.get('trackName','')+x.get('sellerName','')).lower()]"
exit 0
