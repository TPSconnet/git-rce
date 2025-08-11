#!/usr/bin/env bash
# bitcoin_echo.sh — print a fake Bitcoin-mining style log every second with timestamps
# Usage:
#   WORKER=myrig INTERVAL=1 ./bitcoin_echo.sh

set -euo pipefail

WORKER="${WORKER:-worker-$(hostname)}"
INTERVAL="${INTERVAL:-1}"

ts() { date '+%Y-%m-%d %H:%M:%S'; }

random_hex() {
  local n="${1:-32}" # bytes
  od -A n -t x1 -N "$n" /dev/urandom | tr -d ' \n'
}

nonce=0

trap 'echo -e "\n[$(ts)] [${WORKER}] stopped."; exit 0' INT TERM

echo "[$(ts)] [${WORKER}] starting fake mining… interval=${INTERVAL}s"
while :; do
  nonce=$(( nonce + (RANDOM % 5000) + 1 ))
  hr=$(( (RANDOM % 151) + 100 )) # 100..250 MH/s
  if (( RANDOM % 12 == 0 )); then
    share_hash="$(random_hex 32)"
    raw=$(( (RANDOM % 900) + 100 )) # 1.00..9.99
    diff="$(printf "%d.%02d" "$((raw/100))" "$((raw%100))")"
    latency=$(( (RANDOM % 80) + 20 )) # 20..99 ms
    echo "[$(ts)] [${WORKER}] share accepted ✓ | nonce=${nonce} | diff=${diff} | latency=${latency}ms | hashrate=${hr} MH/s | hash=${share_hash}"
  else
    cand_hash="$(random_hex 32)"
    echo "[$(ts)] [${WORKER}] mining… | nonce=${nonce} | hashrate=${hr} MH/s | candidate=${cand_hash}"
  fi
  sleep "${INTERVAL}"
done
