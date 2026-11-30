#!/usr/bin/env bash

# Lab Health Check Script

set -euo pipefail

# Memory and Disk Usage

echo "Memory Usage:"
free -h | head -2
echo
echo "Disk Usage (/):"
df -h /
echo
# CPU Usage
echo "CPU Usage:"
top -bn1 | grep "Cpu(s)" | awk '{print "CPU Usage: " $2 + $4 "%"}'

# CPU Temp
echo "CPU Temperature:"
cat /sys/class/thermal/thermal_zone0/temp | awk '{print "CPU Temperature: " $1/1000 "°C"}'

# Check Python and Git Versions
echo
echo "Python Version:"
python3 --version || echo "Python3 is not installed."
echo
echo "Git Version:"
git --version || echo "Git is not installed."