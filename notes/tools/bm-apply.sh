#!/usr/bin/env bash
# Apply the turntable-capture plan to Blackmagic Camera via its REST API.
# Idempotent: reads each value, writes only what differs, verifies at the end.
# Never touches /transports (no recording).
HOST="${HOST:?set HOST to the phone IP address}"
B="https://$HOST:4444/control/api/v1"
OUT="${BM_STATE_DIR:-$HOME/.bm-camera}/snapshots"; mkdir -p "$OUT"
STAMP="$(date +%Y%m%d-%H%M%S)"

# ---- plan ----
WANT_ISO=100
WANT_TINT=0
WANT_WB=5500
WANT_SHUTTER=500        # 1/500 s
WANT_FPS=60

get() { curl -k -s -m 8 "$B/$1"; }
# put <path> <json>  -> echoes HTTP code
put() { curl -k -s -m 8 -o /tmp/bm_put_body -w "%{http_code}" -X PUT -H 'Content-Type: application/json' -d "$2" "$B/$1"; }
retry_put() { # path json
  local code i
  for i in 1 2 3 4 5; do
    code=$(put "$1" "$2")
    case "$code" in 2*) echo "  PUT $1 $2 -> $code OK"; return 0;; 000) sleep 2;; *) echo "  PUT $1 $2 -> $code: $(cat /tmp/bm_put_body)"; return 1;; esac
  done
  echo "  PUT $1 $2 -> no connection"; return 1
}
num() { sed -n "s/.*\"$1\":\([-0-9.]*\).*/\1/p"; }

echo "== waiting for $HOST:4444 (open Blackmagic Camera, keep screen on) =="
for i in $(seq 1 90); do
  if get system/product | grep -q productName; then echo "connected after ~$((i*3))s"; break; fi
  [ "$i" = 90 ] && { echo "GAVE UP: server never answered"; exit 2; }
  sleep 3
done

echo "== snapshot (restore point) =="
SNAP="$OUT/$STAMP.json"
{
  for p in video/iso video/shutter video/autoExposure video/whiteBalance video/whiteBalanceTint \
           lens/focus lens/focus/autoFocus system/format system/codecFormat system/dynamicRange; do
    printf '"%s": %s,\n' "$p" "$(get $p)"
  done
} > "$SNAP"; echo "saved $SNAP"

echo "== current values =="
ISO=$(get video/iso | num iso)
TINT=$(get video/whiteBalanceTint | num whiteBalanceTint)
WB=$(get video/whiteBalance | num whiteBalance)
SH=$(get video/shutter | num shutterSpeed)
AE=$(get video/autoExposure | sed -n 's/.*"mode":"\([^"]*\)".*/\1/p')
AF=$(get lens/focus/autoFocus | sed -n 's/.*"enabled":\(true\|false\).*/\1/p')
FPS=$(get system | sed -n 's/.*"frameRate":"\([^"]*\)".*/\1/p')
echo "iso=$ISO tint=$TINT wb=$WB shutter=1/$SH ae=$AE autofocus=$AF fps=$FPS"

echo "== applying =="
[ "$AE" != "Off" ]            && retry_put video/autoExposure '{"mode":"Off"}'
[ "$SH" != "$WANT_SHUTTER" ]  && retry_put video/shutter "{\"shutterSpeed\":$WANT_SHUTTER}"
[ "$ISO" != "$WANT_ISO" ]     && retry_put video/iso "{\"iso\":$WANT_ISO}"
[ "$WB" != "$WANT_WB" ]       && retry_put video/whiteBalance "{\"whiteBalance\":$WANT_WB}"
[ "$TINT" != "$WANT_TINT" ]   && retry_put video/whiteBalanceTint "{\"whiteBalanceTint\":$WANT_TINT}"
[ "$AF" != "false" ]          && retry_put lens/focus/autoFocus '{"enabled":false}'
[ "$FPS" != "$WANT_FPS" ]     && echo "  NOTE: fps is $FPS, plan is $WANT_FPS (not changed automatically; format PUT needs full format)"

echo "== verify =="
sleep 1
for p in video/iso video/shutter video/autoExposure video/whiteBalance video/whiteBalanceTint lens/focus lens/focus/autoFocus transports/0/record; do
  printf "%-28s %s\n" "$p" "$(get $p)"
done
echo "== resolutions this build supports (not changed) =="
get system/supportedFormats | grep -o '"recordResolution":{[^}]*}' | sort -u
echo "current: $(get system/format | grep -o '"recordResolution":{[^}]*}')"
