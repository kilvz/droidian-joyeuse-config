#!/bin/bash
LOG="/home/droidian/suspend-detect.log"
echo "=== Suspend detector started $(date) ===" > "$LOG"
echo "Monitoring... gaps in timestamps = system was suspended" >> "$LOG"

PREV=$(date +%s)
while true; do
    NOW=$(date +%s)
    DELTA=$((NOW - PREV))
    if [ $DELTA -gt 3 ]; then
        echo "[SUSPEND DETECTED] gap of ${DELTA}s at $(date)" >> "$LOG"
    fi
    echo "$(date +%H:%M:%S) - awake" >> "$LOG"
    PREV=$NOW
    sleep 1
done
