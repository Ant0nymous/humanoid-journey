#!/usr/bin/env bash

# Lab Health Check Script

set -euo pipefail
usage() {
    echo "Usage: $(basename "$0") [-h]"
    echo "Prints memory, disk, CPU and temperature, plus Python and git versions."
}
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
elif [[ $# -gt 0 ]]; then
    usage >&2
    exit 1
fi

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
MEM_USAGE_PCT=$(free -m | awk '/^Mem:/ {printf "%.1f", $3 / $2 * 100}')
DISK_USAGE_PCT=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Lab Health Check Report:"
echo "------------------------"
echo "CPU Usage: $CPU_USAGE_PERCENT%"
echo "CPU Load (1 min): $CPU_LOAD_1M"
echo "CPU Temperature: $CPU_TEMP°C"
echo "Disk Usage Percentage: $DISK_USAGE_PCT%"
echo "Memory Usage Percentage: $MEM_USAGE_PCT%./lab-health.sh"
echo
echo "Python Version:"
python3 --version || echo "Python3 is not installed."
echo
echo "Git Version:"
git --version || echo "Git is not installed."
