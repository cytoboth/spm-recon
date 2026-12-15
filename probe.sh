#!/bin/bash
# SetPoint bug bounty — authorized VDP probes (scope: *.setpointmedical.cloud)
set -u
OUT=/tmp/results.jsonl
> $OUT
probe() { # method url data
  local m=$1 u=$2 d=${3:-}
  code=$(curl -s -o /tmp/b -w '%{http_code}' --max-time 20 -A 'Mozilla/5.0' -X $m "$u" ${d:+-d "$d"})
  body=$(head -c 400 /tmp/b | tr -d '\n')
  echo "{\"m\":\"$m\",\"u\":\"$u\",\"code\":$code,\"body\":$(python3 -c "import json,sys;print(json.dumps(sys.stdin.read()[:400]))" <<< "$body")}" >> $OUT
  echo "$m $u -> $code"
}
H=https://identity.setpointmedical.cloud
A=https://api.setpointmedical.cloud
probe GET "$H/.well-known/openid-configuration"
probe GET "$H/.well-known/jwks"
probe GET "$H/authorize"
probe GET "$H/authorize?client_id=test&response_type=code&redirect_uri=https://example.com/cb&scope=openid"
probe GET "$H/oauth/authorize"
probe GET "$H/oauth/authorize?client_id=test&response_type=code&redirect_uri=https://example.com/cb&scope=openid"
probe GET "$H/oauth/token"
probe POST "$H/oauth/token" "grant_type=client_credentials"
probe POST "$H/oauth/token" "grant_type=password&username=t@e.st&password=x"
probe POST "$H/oauth/revoke" "token=x"
probe GET "$A/"
probe GET "$A/api"
probe GET "$A/v1/users"
probe GET "$A/health"
probe POST "$A/api" '{}'
cp $OUT .
exit 0
