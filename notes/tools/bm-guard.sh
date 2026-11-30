#!/usr/bin/env bash
# Guard: every few seconds, restore locked exposure/audio/stabilization settings if they drift.
# - Never touches focus (it changes per item) and never touches /transports (no recording control).
# - Skips restoring while the camera is recording; logs the drift instead.
# - Pause: create bm-guard.pause   Stop: create bm-guard.stop   Auto-exit after 4 hours.
HOST="${HOST:?set HOST to the phone IP address}"
B="https://$HOST:4444/control/api/v1"
DIR="${BM_STATE_DIR:-$HOME/.bm-camera}"; mkdir -p "$DIR"
LOG="$DIR/bm-guard.log"
PAUSE="$DIR/bm-guard.pause"; STOP="$DIR/bm-guard.stop"
rm -f "$STOP"

WANT_ISO=100; WANT_SHUTTER=500; WANT_WB=5500; WANT_TINT=0

log() { echo "$(date '+%H:%M:%S') $*" >> "$LOG"; }
get() { curl -k -s -m 4 "$B/$1"; }
put() { curl -k -s -m 4 -o /dev/null -w "%{http_code}" -X PUT -H 'Content-Type: application/json' -d "$2" "$B/$1"; }
num() { sed -n "s/.*\"$1\":\([-0-9.]*\).*/\1/p"; }
fix() { # label path json current wanted
  local c; c=$(put "$2" "$3"); log "DRIFT $1: was $4, want $5 -> restore PUT $c"
}

log "guard started (pid $$): iso=$WANT_ISO shutter=1/$WANT_SHUTTER wb=$WANT_WB tint=$WANT_TINT ae=Off af=off ois=off audio=None"
END=$(( $(date +%s) + 4*3600 )); up=1
while [ "$(date +%s)" -lt "$END" ]; do
  [ -f "$STOP" ] && { log "guard stopped by stop file"; rm -f "$STOP"; exit 0; }
  if [ -f "$PAUSE" ]; then sleep 3; continue; fi

  REC=$(get transports/0/record)
  if [ -z "$REC" ]; then [ "$up" = 1 ] && { log "connection lost (will keep retrying)"; up=0; }; sleep 3; continue; fi
  [ "$up" = 0 ] && { log "connection back"; up=1; }
  recording=$(echo "$REC" | sed -n 's/.*"recording":\(true\|false\).*/\1/p')

  ISO=$(get video/iso | num iso)
  SH=$(get video/shutter | num shutterSpeed)
  WB=$(get video/whiteBalance | num whiteBalance)
  TINT=$(get video/whiteBalanceTint | num whiteBalanceTint)
  AE=$(get video/autoExposure | sed -n 's/.*"mode":"\([^"]*\)".*/\1/p')
  AF=$(get lens/focus/autoFocus | sed -n 's/.*"enabled":\(true\|false\).*/\1/p')
  OIS=$(get lens/opticalImageStabilization | sed -n 's/.*"enabled":\(true\|false\).*/\1/p')
  A0=$(get audio/channel/0/input | sed -n 's/.*"input":"\([^"]*\)".*/\1/p')
  A1=$(get audio/channel/1/input | sed -n 's/.*"input":"\([^"]*\)".*/\1/p')

  if [ "$recording" = "true" ]; then
    [ "$ISO" != "$WANT_ISO" ] && log "WHILE RECORDING: iso=$ISO (not restored)"
    [ "$SH" != "$WANT_SHUTTER" ] && log "WHILE RECORDING: shutter=1/$SH (not restored)"
    sleep 3; continue
  fi

  [ -n "$AE" ]   && [ "$AE" != "Off" ]            && fix "autoExposure" video/autoExposure '{"mode":"Off"}' "$AE" Off
  [ -n "$SH" ]   && [ "$SH" != "$WANT_SHUTTER" ]  && fix "shutter" video/shutter "{\"shutterSpeed\":$WANT_SHUTTER}" "1/$SH" "1/$WANT_SHUTTER"
  [ -n "$ISO" ]  && [ "$ISO" != "$WANT_ISO" ]     && fix "iso" video/iso "{\"iso\":$WANT_ISO}" "$ISO" "$WANT_ISO"
  [ -n "$WB" ]   && [ "$WB" != "$WANT_WB" ]       && fix "whiteBalance" video/whiteBalance "{\"whiteBalance\":$WANT_WB}" "$WB" "$WANT_WB"
  [ -n "$TINT" ] && [ "$TINT" != "$WANT_TINT" ]   && fix "tint" video/whiteBalanceTint "{\"whiteBalanceTint\":$WANT_TINT}" "$TINT" "$WANT_TINT"
  # autofocus: log only. Restoring it could interrupt a one-shot autofocus the user just triggered.
  [ -n "$AF" ]   && [ "$AF" != "$LAST_AF" ]       && { log "note: autofocus enabled=$AF (not restored)"; LAST_AF="$AF"; }
  [ -n "$OIS" ]  && [ "$OIS" != "false" ]         && fix "stabilization(OIS)" lens/opticalImageStabilization '{"enabled":false}' "$OIS" off
  [ -n "$A0" ]   && [ "$A0" != "None" ]           && fix "audio ch0" audio/channel/0/input '{"input":"None"}' "$A0" None
  [ -n "$A1" ]   && [ "$A1" != "None" ]           && fix "audio ch1" audio/channel/1/input '{"input":"None"}' "$A1" None
  sleep 3
done
log "guard ended (4 h limit)"
