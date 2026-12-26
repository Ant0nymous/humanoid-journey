Humanoid Journey Scripts

Module 1
lab-health.sh - Checks the CPU load & temperature, disk usage, memory usage, python version and git version
backup-journey.sh - Creates a backup of the repo, saves the last 3 backups and deletes older backups.
lab-metrics.sh - Prints date, time, memory usage, disk, CPU Usage, Load and temperature to a CSV file.
plot_metrics.py - Reads `lab_metrics.csv`, reports CPU temperature statistics, and saves a graph to `lab_metrics_plot.png` (requires NumPy and Matplotlib).

lab-metrics CSV Sample:
Date,Time,CPU-Usage,CPU-Load,CPU-Temperature,Disk-Usage-PCT,Memory-Usage-PCT
2026-11-30,23:04:40,3.3,0.22,47.6,30,37.8
2026-11-30,23:06:34,1.5,0.14,47.6,30,38.1
