#!/usr/bin/env bash

set -euo pipefail
usage() {
    echo "Usage: $(basename "$0") [-h]"
    echo "Prints date, time, CPU usage, CPU load, CPU temperature, disk usage percentage and memory usage percentage to a CSV file."
}
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
elif [[ $# -gt 0 ]]; then
    usage >&2
    exit 1
fi

# Adds a line with the date, time, CPU usage, CPU load, CPU temperature, disk usage percentage and memory usage percentage to a CSV file in the project root, one level above this script.
# Locate the project root and create the CSV file if it doesn't exist. The metrics are collected using the same commands as in lab-health.sh, and the output is formatted as a CSV line.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_DIR="$(dirname -- "$SCRIPT_DIR")"
CSV_FILE="$SOURCE_DIR/lab_metrics.csv"

if [[ ! -s "$CSV_FILE" ]]; then
    printf 'Date,Time,CPU-Usage,CPU-Load,CPU-Temperature,Disk-Usage-PCT,Memory-Usage-PCT\n' > "$CSV_FILE"
fi

# Collect metrics
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M:%S)
CPU_USAGE_PERCENT=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
CPU_LOAD_1M=$(cut -d' ' -f1 /proc/loadavg)
CPU_TEMP_SENSOR=""
for hwmon_dir in /sys/class/hwmon/hwmon*; do
    [[ -r "$hwmon_dir/name" ]] || continue
    sensor_name=$(<"$hwmon_dir/name")
    [[ "$sensor_name" == "k10temp" ]] || continue
    [[ -r "$hwmon_dir/temp1_input" ]] || continue
    CPU_TEMP_SENSOR="$hwmon_dir/temp1_input"
    break
done

if [[ -n "$CPU_TEMP_SENSOR" ]]; then
    CPU_TEMP=$(awk '{printf "%.1f", $1 / 1000}' "$CPU_TEMP_SENSOR")
else
    echo "CPU temperature sensor (k10temp) not found." >&2
    CPU_TEMP="N/A"
fi
DISK_USAGE_PCT=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')
MEM_USAGE_PCT=$(free -m | awk '/^Mem:/ {printf "%.1f", $3 / $2 * 100}')

# Append the metrics to the CSV file
printf '%s,%s,%s,%s,%s,%s,%s\n' "$DATE" "$TIME" "$CPU_USAGE_PERCENT" "$CPU_LOAD_1M" "$CPU_TEMP" "$DISK_USAGE_PCT" "$MEM_USAGE_PCT" >> "$CSV_FILE"

# Print the metrics to the console
echo "Metrics collected and saved to $CSV_FILE:"
echo "Date: $DATE"
echo "Time: $TIME"
echo "CPU Usage: $CPU_USAGE_PERCENT%"
echo "CPU Load (1 min): $CPU_LOAD_1M"
echo "CPU Temperature: $CPU_TEMP°C"
echo "Disk Usage Percentage: $DISK_USAGE_PCT%"
echo "Memory Usage Percentage: $MEM_USAGE_PCT%"