#!/bin/bash
# SetPoint bug bounty — authorized VDP probes (scope: *.setpointmedical.cloud), unauth only
set -u
OUT=/tmp/results.jsonl; > $OUT
p() { # method url data
  local m=$1 u=$2 d=${3:-}
  code=$(curl -s -o /tmp/b -w '%{http_code}' --max-time 15 -A 'Mozilla/5.0' -X $m "$u" ${d:+-d "$d"})
  body=$(head -c 300 /tmp/b | tr -d '\n')
  echo "$m $u -> $code :: $body"
}
H=https://identity.setpointmedical.cloud
A=https://api.setpointmedical.cloud
# authorize with custom-scheme redirect (what real apps use)
p GET "$H/oauth/authorize?client_id=x&response_type=code&scope=openid&redirect_uri=app%3A%2F%2Fsetpointmedical%2Fcb"
p GET "$H/oauth/authorize?client_id=x&response_type=code&scope=openid&redirect_uri=setpointmedical%3A%2F%2Fcb"
p GET "$H/oauth/authorize?client_id=x&response_type=code&scope=openid&redirect_uri=com.setpointmedical%3A%2F%2Fcb"
p GET "$H/oauth/authorize?client_id=x&response_type=code&scope=openid%20email&redirect_uri=app%3A%2F%2Fcb&code_challenge=y&code_challenge_method=S256"
# token grants (full shape)
p POST "$H/oauth/token" "grant_type=authorization_code&code=x&client_id=x&redirect_uri=app%3A%2F%2Fcb&code_verifier=y"
p POST "$H/oauth/token" "grant_type=authorization_code&code=x&client_id=x&redirect_uri=https%3A%2F%2Fexample.com%2Fcb&code_verifier=y"
p POST "$H/oauth/revoke" "token=x&client_id=x"
# api prefix x resource matrix
for pre in "" "api/" "v1/" "v2/" "api/v1/" "api/v2/" "cloud/" "spm/" "setpoint/" "programmer/" "app/" "prod/" "gateway/" "device/"; do
  for res in users sessions devices implants chargers commands therapy patients clinicians invitations provisioning mfa passkeys events login register oauth; do
    p GET "$A/$pre$res"
  done
done
# identity web auth paths
for path in set-password password/set reset-password forgot-password verify verify-email webauthn passkey account; do
  p GET "$H/$path"
done
cp $OUT .
exit 0
