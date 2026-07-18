#!/usr/bin/env bash
# One-command pass/fail check: runs both configs headless and asserts the
# DVL stream arrived intact. Requires OMNeT++ (opp_run, opp_scavetool on
# PATH) and INET; point INET_ROOT at the INET checkout, e.g.:
#   INET_ROOT=~/inet ./verify.sh
set -euo pipefail

: "${INET_ROOT:?set INET_ROOT to your INET checkout (contains src/)}"
INET_LIB="$INET_ROOT/src/INET"
NED_PATH=".:$INET_ROOT/src"

# ~290 expected: 10 Hz from t=1s to the 30s limit. Allow a small margin for
# the boundary packet.
MIN_EXPECTED=289

run_config() {
  local config="$1"
  echo "== running $config (Cmdenv) =="
  opp_run -u Cmdenv -n "$NED_PATH" -l "$INET_LIB" omnetpp.ini -c "$config" \
    --result-dir="results/$config" > "results/${config}.log" 2>&1 \
    || { echo "FAIL: $config did not run - see results/${config}.log"; exit 1; }

  local count
  count=$(opp_scavetool query -f 'name(packetReceived:count) AND module("*.jetson.app[0]*")' \
            -g "results/$config"/*.sca 2>/dev/null | grep -oE '[0-9]+$' | tail -1)
  echo "   jetson received: ${count:-0} DVL packets"
  if [ "${count:-0}" -lt "$MIN_EXPECTED" ]; then
    echo "FAIL: $config delivered ${count:-0} < $MIN_EXPECTED packets"
    exit 1
  fi
}

mkdir -p results
run_config Direct
run_config Tethered
echo "PASS: both modes deliver the full DVL stream to 192.168.8.170"
