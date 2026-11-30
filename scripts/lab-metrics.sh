#!/usr/bin/env bash

set -euo pipefail

# Adds a line with the date, time, CPU load, CPU temperature and disk usage to a CSV file in the project root, one level above this script.
# Locate the project root and create the CSV file if it doesn't exist. The metrics are collected using the same commands as in lab-health.sh, and the output is formatted as a CSV line.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_DIR="$(dirname -- "$SCRIPT_DIR")"
CSV_FILE="$SOURCE_DIR/lab_metrics.csv"

if [[ ! -s "$CSV_FILE" ]]; then
    printf 'Date,Time,CPU-Load,CPU-Temperature,Disk-Usage\n' > "$CSV_FILE"
fi

# Collect metrics
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M:%S)
CPU_LOAD=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
CPU_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp | awk '{print $1/1000}')
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')

# Append the metrics to the CSV file
printf '%s,%s,%s,%s,%s\n' "$DATE" "$TIME" "$CPU_LOAD" "$CPU_TEMP" "$DISK_USAGE" >> "$CSV_FILE"

# Print the metrics to the console
echo "Metrics collected and saved to $CSV_FILE:"
echo "Date: $DATE"
echo "Time: $TIME"
echo "CPU Load: $CPU_LOAD%"
echo "CPU Temperature: $CPU_TEMP°C"
echo "Disk Usage: $DISK_USAGE"
