#!/bin/bash

seuil=${1:-25}

echo "seuil=$seuil"

docker exec -i mosquitto mosquitto_sub -t 'sensorhub/+/telemetry' -F '%t %p' | while read -r topic payload; do
  temp=$(echo "$payload" | jq -r '.temperature // empty' 2>/dev/null) || {
    echo "ignore $payload"
    continue
  }

  if [ -z "$temp" ] || [ "$temp" = "null" ]; then
    echo "ignore $payload"
    continue
  fi

  echo "$topic $payload"

  awk -v t="$temp" -v s="$seuil" 'BEGIN { if (t+0 > s+0) exit 0; exit 1 }' && echo "ALERTE $topic temp=$temp"
done
