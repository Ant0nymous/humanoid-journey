#!/usr/bin/env python3

import csv
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def load_imu_csv(csv_path: Path) -> dict[str, np.ndarray]:
    """Load valid seven-column IMU rows into arrays keyed by column name."""
    column_names = ("timestamp", "ax", "ay", "az", "gx", "gy", "gz")
    values = {name: [] for name in column_names}

    with csv_path.open(newline="", encoding="utf-8") as imu_file:
        rows = csv.reader(imu_file)
        next(rows, None)

        for row_number, row in enumerate(rows, start=2):
            if len(row) < len(column_names):
                print(
                    f"Skipping malformed row {row_number}: expected 7 columns.",
                    file=sys.stderr,
                )
                continue

            try:
                converted = [float(value) for value in row[: len(column_names)]]
            except ValueError:
                print(
                    f"Skipping malformed row {row_number}: values must be numeric.",
                    file=sys.stderr,
                )
                continue

            for name, value in zip(column_names, converted):
                values[name].append(value)

    return {
        name: np.array(column_values, dtype=float)
        for name, column_values in values.items()
    }


def moving_average(values: np.ndarray, window_size: int) -> np.ndarray:
    """Return averages for each complete window of consecutive values."""
    if window_size < 1 or window_size > values.size:
        raise ValueError("window_size must be between 1 and len(values)")

    kernel = np.ones(window_size) / window_size
    return np.convolve(values, kernel, mode="valid")


def plot_imu(
    timestamps: np.ndarray,
    raw: np.ndarray,
    filtered: np.ndarray,
    output_path: Path,
) -> None:
    """Plot raw and moving-average Z acceleration and save it as a PNG."""
    plt.figure()
    plt.plot(timestamps, raw, label="Raw az", alpha=0.5)
    plt.plot(timestamps[-filtered.size :], filtered, label="Filtered az")
    plt.xlabel("Time (s)")
    plt.ylabel("Z Acceleration (m/s²)")
    plt.title("Raw and Filtered IMU Z Acceleration")
    plt.legend()
    plt.tight_layout()
    plt.savefig(output_path)
    plt.close()
    print(f"IMU plot saved to {output_path}")


def main() -> None:
    """Load sample IMU data, summarize Z acceleration, and save its plot."""
    project_dir = Path(__file__).resolve().parent.parent
    csv_path = project_dir / "data" / "sample_imu.csv"
    data = load_imu_csv(csv_path)
    raw_az = data["az"]
    if raw_az.size == 0:
        raise SystemExit(f"No valid IMU readings found in {csv_path}.")

    filtered_az = moving_average(raw_az, window_size=3)

    print(f"Raw az max: {np.max(raw_az):.2f}, mean: {np.mean(raw_az):.2f}")
    print(
        f"Filtered az max: {np.max(filtered_az):.2f}, "
        f"mean: {np.mean(filtered_az):.2f}"
    )
    plot_imu(
        data["timestamp"],
        raw_az,
        filtered_az,
        project_dir / "imu_plot.png",
    )


if __name__ == "__main__":
    main()