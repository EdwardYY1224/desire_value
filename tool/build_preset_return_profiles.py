"""Build the bundled preset return profile JSON from local adjusted-close CSVs.

This script is intentionally offline-only. Put source CSV files under an input
directory, run the script, then review the generated asset before shipping it.

Expected CSV columns:
  date, adjusted_close

Accepted aliases:
  Date/date and Adj Close/adj_close/adjusted_close/close
"""

from __future__ import annotations

import argparse
import calendar
import csv
import json
from dataclasses import dataclass
from datetime import date, datetime
from pathlib import Path
from typing import Iterable


PRESETS = [
    {
        "id": "sp500",
        "name": "SPY.US",
        "proxy": "SPY adjusted close or S&P 500 Total Return Index",
        "sourcePriority": ["licensed total return index", "SPY adjusted close"],
        "annualReturnAssumption": 0.08,
        "fileName": "sp500.csv",
    },
    {
        "id": "nasdaq",
        "name": "QQQ.US",
        "proxy": "QQQ adjusted close or Nasdaq total return index",
        "sourcePriority": ["licensed total return index", "QQQ adjusted close"],
        "annualReturnAssumption": 0.10,
        "fileName": "nasdaq.csv",
    },
    {
        "id": "vt",
        "name": "VT.US",
        "proxy": "VT adjusted close",
        "sourcePriority": ["VT adjusted close"],
        "annualReturnAssumption": 0.07,
        "fileName": "vt.csv",
    },
    {
        "id": "tw0050",
        "name": "0050.TW",
        "proxy": "0050.TW adjusted close or reconstructed total return from price and distributions",
        "sourcePriority": [
            "0050.TW adjusted close",
            "TWSE price plus distribution reconstruction",
        ],
        "annualReturnAssumption": 0.07,
        "fileName": "tw0050.csv",
    },
    {
        "id": "high_dividend",
        "name": "0056.TW",
        "proxy": "Selected high-dividend ETF adjusted close",
        "sourcePriority": [
            "selected ETF adjusted close",
            "price plus distribution reconstruction",
        ],
        "annualReturnAssumption": 0.05,
        "fileName": "high_dividend.csv",
    },
    {
        "id": "savings",
        "name": "Savings account",
        "proxy": "Manual savings-rate assumption",
        "sourcePriority": ["manual policy assumption"],
        "annualReturnAssumption": 0.015,
        "fileName": None,
    },
    {
        "id": "bitcoin",
        "name": "Bitcoin",
        "proxy": "BTC-USD close",
        "sourcePriority": ["BTC-USD close"],
        "annualReturnAssumption": 0.15,
        "fileName": "bitcoin.csv",
    },
    {
        "id": "custom",
        "name": "Custom",
        "proxy": "User-defined annual return",
        "sourcePriority": ["user input"],
        "annualReturnAssumption": 0.08,
        "fileName": None,
    },
]

HORIZON_MONTHS = {
    "3M": 3,
    "6M": 6,
    "1Y": 12,
    "3Y": 36,
    "5Y": 60,
    "10Y": 120,
}


@dataclass(frozen=True)
class PricePoint:
    trading_date: date
    adjusted_close: float


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Build preset_return_profiles.v1.json from local CSV files."
    )
    parser.add_argument(
        "--input-dir",
        type=Path,
        default=Path("market_data"),
        help="Directory containing one CSV per preset.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("assets/data/preset_return_profiles.v1.json"),
        help="Output JSON path.",
    )
    parser.add_argument(
        "--calibrated-through",
        default=None,
        help="Optional YYYY-MM-DD date to record. Defaults to latest source date.",
    )
    return parser.parse_args()


def parse_date(raw: str) -> date:
    return datetime.strptime(raw.strip(), "%Y-%m-%d").date()


def find_column(fieldnames: Iterable[str], candidates: Iterable[str]) -> str:
    normalized = {field.strip().lower(): field for field in fieldnames}
    for candidate in candidates:
        match = normalized.get(candidate.lower())
        if match is not None:
            return match
    raise ValueError(f"Missing required column. Expected one of: {', '.join(candidates)}")


def read_price_points(path: Path) -> list[PricePoint]:
    with path.open("r", encoding="utf-8-sig", newline="") as csv_file:
        reader = csv.DictReader(csv_file)
        if reader.fieldnames is None:
            raise ValueError(f"{path} has no header row")

        date_column = find_column(reader.fieldnames, ["date"])
        price_column = find_column(
            reader.fieldnames,
            ["adjusted_close", "adj_close", "adj close", "close"],
        )

        points: list[PricePoint] = []
        for row_number, row in enumerate(reader, start=2):
            raw_date = row.get(date_column, "").strip()
            raw_price = row.get(price_column, "").strip()
            if not raw_date or not raw_price:
                raise ValueError(f"{path}:{row_number} has blank date or price")

            adjusted_close = float(raw_price.replace(",", ""))
            if adjusted_close <= 0:
                raise ValueError(f"{path}:{row_number} price must be positive")

            points.append(
                PricePoint(
                    trading_date=parse_date(raw_date),
                    adjusted_close=adjusted_close,
                )
            )

    points.sort(key=lambda point: point.trading_date)
    if len(points) < 2:
        raise ValueError(f"{path} needs at least two price rows")
    return points


def cagr(start_value: float, end_value: float, years: float) -> float:
    if years <= 0:
        raise ValueError("CAGR period must be positive")
    return (end_value / start_value) ** (1 / years) - 1


def max_drawdown(points: list[PricePoint]) -> float:
    peak = points[0].adjusted_close
    worst = 0.0
    for point in points:
        peak = max(peak, point.adjusted_close)
        drawdown = point.adjusted_close / peak - 1
        worst = min(worst, drawdown)
    return worst


def subtract_months(value: date, months: int) -> date:
    year = value.year
    month = value.month - months
    while month <= 0:
        month += 12
        year -= 1

    day = min(value.day, calendar.monthrange(year, month)[1])
    return date(year, month, day)


def trailing_window(points: list[PricePoint], months: int) -> list[PricePoint] | None:
    target = subtract_months(points[-1].trading_date, months)
    start_index = None
    for index, point in enumerate(points):
        if point.trading_date <= target:
            start_index = index
        else:
            break

    if start_index is None:
        return None
    return points[start_index:]


def trailing_cagr(points: list[PricePoint], years: int) -> float | None:
    last = points[-1]
    earliest_allowed = date(last.trading_date.year - years, last.trading_date.month, last.trading_date.day)
    candidates = [point for point in points if point.trading_date <= earliest_allowed]
    if not candidates:
        return None
    start = candidates[-1]
    actual_years = (last.trading_date - start.trading_date).days / 365.25
    return cagr(start.adjusted_close, last.adjusted_close, actual_years)


def trailing_return(points: list[PricePoint], months: int) -> float | None:
    window = trailing_window(points, months)
    if window is None:
        return None
    start = window[0]
    last = window[-1]
    return last.adjusted_close / start.adjusted_close - 1


def annualized_return(points: list[PricePoint], months: int) -> float | None:
    window = trailing_window(points, months)
    if window is None:
        return None
    actual_years = (window[-1].trading_date - window[0].trading_date).days / 365.25
    return cagr(window[0].adjusted_close, window[-1].adjusted_close, actual_years)


def trailing_max_drawdown(points: list[PricePoint], months: int) -> float | None:
    window = trailing_window(points, months)
    if window is None:
        return None
    return max_drawdown(window)


def full_period_cagr(points: list[PricePoint]) -> float:
    first = points[0]
    last = points[-1]
    years = (last.trading_date - first.trading_date).days / 365.25
    return cagr(first.adjusted_close, last.adjusted_close, years)


def round_or_none(value: float | None) -> float | None:
    if value is None:
        return None
    return round(value, 6)


def build_profile(preset: dict[str, object], input_dir: Path) -> tuple[dict[str, object], date | None]:
    base_profile = {
        "id": preset["id"],
        "name": preset["name"],
        "proxy": preset["proxy"],
        "sourcePriority": preset["sourcePriority"],
        "annualReturnAssumption": preset["annualReturnAssumption"],
    }

    file_name = preset["fileName"]
    if file_name is None:
        status = "manual_assumption" if preset["id"] == "savings" else "user_defined"
        return {**base_profile, "calibrationStatus": status, "metrics": None}, None

    source_path = input_dir / str(file_name)
    if not source_path.exists():
        return {
            **base_profile,
            "calibrationStatus": "pending_source_data",
            "metrics": None,
        }, None

    points = read_price_points(source_path)
    metrics = {
        "sourceFile": source_path.as_posix(),
        "startDate": points[0].trading_date.isoformat(),
        "endDate": points[-1].trading_date.isoformat(),
        "observations": len(points),
        "fullPeriodCagr": round_or_none(full_period_cagr(points)),
        "cagr5y": round_or_none(trailing_cagr(points, 5)),
        "cagr10y": round_or_none(trailing_cagr(points, 10)),
        "cagr20y": round_or_none(trailing_cagr(points, 20)),
        "trailingReturns": {
            label: round_or_none(trailing_return(points, months))
            for label, months in HORIZON_MONTHS.items()
        },
        "annualizedReturns": {
            label: round_or_none(annualized_return(points, months))
            for label, months in HORIZON_MONTHS.items()
        },
        "maxDrawdowns": {
            label: round_or_none(trailing_max_drawdown(points, months))
            for label, months in HORIZON_MONTHS.items()
        },
        "maxDrawdown": round_or_none(max_drawdown(points)),
    }
    return {
        **base_profile,
        "calibrationStatus": "calibrated",
        "metrics": metrics,
    }, points[-1].trading_date


def main() -> None:
    args = parse_args()
    profiles = []
    latest_dates = []

    for preset in PRESETS:
        profile, latest_date = build_profile(preset, args.input_dir)
        profiles.append(profile)
        if latest_date is not None:
            latest_dates.append(latest_date)

    calibrated_through = args.calibrated_through
    if calibrated_through is None and latest_dates:
        calibrated_through = max(latest_dates).isoformat()

    package = {
        "schemaVersion": 1,
        "packageId": "preset_return_profiles",
        "generatedAt": date.today().isoformat(),
        "calibratedThrough": calibrated_through,
        "updateCadence": "quarterly",
        "methodology": {
            "returnBasis": "total_return_or_adjusted_close",
            "calculation": "CAGR and max drawdown are calculated from dividend/split-adjusted price series when source data is available.",
            "fallback": "The app must continue to use built-in annualReturnAssumption values when calibrated metrics are unavailable.",
            "productUse": "Long-term reflection estimates only. Not investment advice and not guaranteed returns.",
        },
        "profiles": profiles,
    }

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8", newline="\n") as output_file:
        json.dump(package, output_file, indent=2, ensure_ascii=False)
        output_file.write("\n")


if __name__ == "__main__":
    main()
