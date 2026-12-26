#!/usr/bin/env python3

import csv
import sys
from datetime import datetime
from pathlib import Path

import matplotlib.pyplot as plt
import matplotlib.dates as mdates
import numpy as np


# Resolve input and output paths relative to the repository, not the caller's working directory.
PROJECT_DIR = Path(__file__).resolve().parent.parent
CSV_FILE = PROJECT_DIR / "lab_metrics.csv"
OUTPUT_FILE = PROJECT_DIR / "lab_metrics_plot.png"


def load_metrics(csv_path: Path) -> tuple[np.ndarray, list[datetime]]:
    """Read valid timestamps and CPU temperatures, skipping malformed CSV rows."""
    temperatures = []
    timestamps = []

    with csv_path.open(newline="", encoding="utf-8") as metrics_file:
        rows = csv.reader(metrics_file)
        next(rows, None)

        for row_number, row in enumerate(rows, start=2):
            if len(row) <= 4:
                print(f"Skipping malformed row {row_number}: expected at least 5 columns.", file=sys.stderr)
                continue

            try:
                timestamp = datetime.strptime(f"{row[0]} {row[1]}", "%Y-%m-%d %H:%M:%S")
                temperature = float(row[4])
            except ValueError:
                print(f"Skipping malformed row {row_number}: invalid timestamp or CPU temperature.", file=sys.stderr)
                continue

            timestamps.append(timestamp)
            temperatures.append(temperature)

    return np.array(temperatures, dtype=float), timestamps


def print_temperature_summary(temperatures: np.ndarray) -> None:
    """Print the mean and maximum CPU temperatures."""
    print(f"Mean CPU temperature: {np.mean(temperatures):.2f}°C")
    print(f"Maximum CPU temperature: {np.max(temperatures):.2f}°C")


def plot_temperature(
    timestamps: list[datetime], temperatures: np.ndarray, output_path: Path
) -> None:
    """Plot CPU temperatures over time and save the figure as a PNG."""
    plt.figure()
    plt.plot(timestamps, temperatures, marker="o")
    plt.xlabel("Time")
    plt.ylabel("CPU Temperature (°C)")
    plt.title("CPU Temperature Over Time")
    date_locator = mdates.AutoDateLocator(minticks=4, maxticks=7)
    axis = plt.gca()
    axis.xaxis.set_major_locator(date_locator)
    axis.xaxis.set_major_formatter(mdates.ConciseDateFormatter(date_locator))
    plt.tight_layout()
    plt.savefig(output_path)
    plt.close()
    print(f"Temperature graph saved to {output_path}")


def main() -> None:
    """Load the metrics, report temperature statistics, and create the graph."""
    temperatures, timestamps = load_metrics(CSV_FILE)
    if temperatures.size == 0:
        raise SystemExit(f"No valid CPU temperature readings found in {CSV_FILE}.")

    print_temperature_summary(temperatures)
    plot_temperature(timestamps, temperatures, OUTPUT_FILE)


if __name__ == "__main__":
    main()