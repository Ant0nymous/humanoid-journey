import numpy as np
import pytest

from sensor_logger.imu import load_imu_csv, moving_average, plot_imu


def test_load_imu_csv_valid(tmp_path):
    csv_file = tmp_path / "imu.csv"
    csv_file.write_text(
        "timestamp,ax,ay,az,gx,gy,gz\n"
        "0.0,0.1,0.2,9.8,0.01,0.02,0.03\n"
        "0.1,0.2,0.3,9.9,0.02,0.03,0.04\n",
        encoding="utf-8",
    )

    data = load_imu_csv(csv_file)

    assert len(data["az"]) == 2
    assert np.allclose(data["az"], [9.8, 9.9])


def test_load_imu_csv_skips_malformed_rows(tmp_path):
    csv_file = tmp_path / "imu.csv"
    csv_file.write_text(
        "timestamp,ax,ay,az,gx,gy,gz\n"
        "0.0,0.1,0.2,9.8,0.01,0.02,0.03\n"
        "0.1,0.2,0.3\n"
        "0.2,0.2,bad,9.9,0.02,0.03,0.04\n",
        encoding="utf-8",
    )

    data = load_imu_csv(csv_file)

    assert len(data["az"]) == 1
    assert np.allclose(data["az"], [9.8])


def test_moving_average_values():
    result = moving_average(
        np.array([1.0, 2.0, 3.0, 4.0, 5.0]), window_size=3
    )

    assert np.allclose(result, [2.0, 3.0, 4.0])


def test_moving_average_invalid_window():
    values = np.array([1.0, 2.0, 3.0])
    for bad_window in (0, -1, 4):
        with pytest.raises(ValueError):
            moving_average(values, bad_window)


def test_plot_imu_creates_png(tmp_path):
    timestamps = np.array([0.0, 1.0, 2.0])
    raw = np.array([9.8, 9.9, 10.0])
    filtered = np.array([9.85, 9.95])
    output = tmp_path / "imu_plot.png"

    plot_imu(timestamps, raw, filtered, output)

    assert output.exists()
    assert output.stat().st_size > 0

