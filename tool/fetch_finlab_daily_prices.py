"""Fetch adjusted daily market data from FinLab for offline calibration.

This script is intentionally a development/offline tool. It writes CSV files
under market_data so the Flutter app can keep using bundled, reviewed assets
instead of calling FinLab at runtime.

Outputs:
  market_data/finlab_daily/tw_etf_adj_close.csv
  market_data/finlab_daily/us_etf_adj_close.csv
  market_data/finlab_daily/world_index_adj_close.csv
  market_data/finlab_daily/manifest.json

It also writes preset-compatible single-symbol CSVs:
  market_data/sp500.csv         <- SPY
  market_data/nasdaq.csv        <- QQQ
  market_data/vt.csv            <- VT
  market_data/tw0050.csv        <- 0050
  market_data/high_dividend.csv <- 0056
"""

from __future__ import annotations

import argparse
import json
from dataclasses import dataclass
from datetime import date, datetime
from pathlib import Path
from typing import Iterable

import pandas as pd
from finlab import data


TW_ETFS = {
    "0050": "Yuanta Taiwan 50",
    "006208": "Fubon Taiwan 50",
    "0056": "Yuanta Taiwan Dividend Plus",
    "00878": "Cathay Taiwan ESG High Dividend",
    "00713": "Yuanta Taiwan High Dividend Low Volatility",
    "00919": "Capital TIP Customized Taiwan Select High Dividend",
    "00692": "Fubon TWSE Corporate Governance 100",
}

US_ETFS = {
    "SPY": "SPDR S&P 500 ETF Trust",
    "VOO": "Vanguard S&P 500 ETF",
    "IVV": "iShares Core S&P 500 ETF",
    "QQQ": "Invesco QQQ Trust",
    "VTI": "Vanguard Total Stock Market ETF",
    "VT": "Vanguard Total World Stock ETF",
    "ACWI": "iShares MSCI ACWI ETF",
    "DIA": "SPDR Dow Jones Industrial Average ETF Trust",
    "IWM": "iShares Russell 2000 ETF",
    "EFA": "iShares MSCI EAFE ETF",
    "EEM": "iShares MSCI Emerging Markets ETF",
}

PRESET_ALIASES = {
    "sp500.csv": ("us_etf", "SPY"),
    "nasdaq.csv": ("us_etf", "QQQ"),
    "vt.csv": ("us_etf", "VT"),
    "tw0050.csv": ("tw_etf", "0050"),
    "high_dividend.csv": ("tw_etf", "0056"),
}


@dataclass(frozen=True)
class ExportSummary:
    name: str
    path: str
    rows: int
    columns: list[str]
    start_date: str | None
    end_date: str | None
    missing_symbols: list[str]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Fetch adjusted daily ETF/index data from FinLab."
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("market_data/finlab_daily"),
        help="Directory for wide CSV and manifest outputs.",
    )
    parser.add_argument(
        "--preset-dir",
        type=Path,
        default=Path("market_data"),
        help="Directory for preset-compatible single-symbol CSV files.",
    )
    parser.add_argument(
        "--start-date",
        default=None,
        help="Optional YYYY-MM-DD lower bound. Defaults to all available history.",
    )
    parser.add_argument(
        "--end-date",
        default=None,
        help="Optional YYYY-MM-DD upper bound. Defaults to latest available history.",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Fail when any configured ETF symbol is missing.",
    )
    return parser.parse_args()


def parse_date(raw: str | None) -> pd.Timestamp | None:
    if raw is None:
        return None
    return pd.Timestamp(datetime.strptime(raw, "%Y-%m-%d").date())


def normalize_daily_frame(
    frame: pd.DataFrame,
    start_date: pd.Timestamp | None,
    end_date: pd.Timestamp | None,
) -> pd.DataFrame:
    result = pd.DataFrame(frame).copy()
    result.index = pd.to_datetime(result.index)
    result = result.sort_index()

    if start_date is not None:
        result = result.loc[result.index >= start_date]
    if end_date is not None:
        result = result.loc[result.index <= end_date]

    result = result.dropna(axis=0, how="all")
    result = result.apply(pd.to_numeric, errors="coerce")
    return result


def select_columns(
    frame: pd.DataFrame,
    symbols: Iterable[str],
    *,
    strict: bool,
    label: str,
) -> tuple[pd.DataFrame, list[str]]:
    requested = list(symbols)
    present = [symbol for symbol in requested if symbol in frame.columns]
    missing = [symbol for symbol in requested if symbol not in frame.columns]

    if strict and missing:
        raise KeyError(f"{label} missing symbols: {', '.join(missing)}")

    return frame.loc[:, present].dropna(axis=0, how="all"), missing


def write_wide_csv(path: Path, frame: pd.DataFrame) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    output = frame.copy()
    output.index = output.index.strftime("%Y-%m-%d")
    output.index.name = "date"
    output.to_csv(path, encoding="utf-8", lineterminator="\n")


def write_symbol_csv(path: Path, series: pd.Series) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    output = series.dropna().to_frame(name="adjusted_close")
    output.index = output.index.strftime("%Y-%m-%d")
    output.index.name = "date"
    output.to_csv(path, encoding="utf-8", lineterminator="\n")


def summarize(
    name: str,
    path: Path,
    frame: pd.DataFrame,
    missing_symbols: list[str],
) -> ExportSummary:
    if frame.empty:
        start = None
        end = None
    else:
        start = frame.index.min().date().isoformat()
        end = frame.index.max().date().isoformat()

    return ExportSummary(
        name=name,
        path=path.as_posix(),
        rows=len(frame),
        columns=[str(column) for column in frame.columns],
        start_date=start,
        end_date=end,
        missing_symbols=missing_symbols,
    )


def fetch_tw_etfs(
    start_date: pd.Timestamp | None,
    end_date: pd.Timestamp | None,
    strict: bool,
) -> tuple[pd.DataFrame, list[str]]:
    data.set_market("tw")
    adjusted_close = normalize_daily_frame(data.get("etl:adj_close"), start_date, end_date)
    return select_columns(adjusted_close, TW_ETFS.keys(), strict=strict, label="TW ETF")


def fetch_us_etfs(
    start_date: pd.Timestamp | None,
    end_date: pd.Timestamp | None,
    strict: bool,
) -> tuple[pd.DataFrame, list[str]]:
    data.set_market("us_fund")
    adjusted_close = normalize_daily_frame(
        data.get("us_fund_price:adj_close"),
        start_date,
        end_date,
    )
    return select_columns(adjusted_close, US_ETFS.keys(), strict=strict, label="US ETF")


def fetch_world_indices(start_date: pd.Timestamp | None, end_date: pd.Timestamp | None) -> pd.DataFrame:
    indices = normalize_daily_frame(data.get("world_index:adj_close"), start_date, end_date)
    return indices.dropna(axis=1, how="all")


def main() -> None:
    args = parse_args()
    start_date = parse_date(args.start_date)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    args.preset_dir.mkdir(parents=True, exist_ok=True)
    end_date = parse_date(args.end_date)

    tw_etfs, missing_tw = fetch_tw_etfs(start_date, end_date, args.strict)
    us_etfs, missing_us = fetch_us_etfs(start_date, end_date, args.strict)
    world_indices = fetch_world_indices(start_date, end_date)

    exports: list[ExportSummary] = []

    tw_path = args.output_dir / "tw_etf_adj_close.csv"
    write_wide_csv(tw_path, tw_etfs)
    exports.append(summarize("tw_etf_adj_close", tw_path, tw_etfs, missing_tw))

    us_path = args.output_dir / "us_etf_adj_close.csv"
    write_wide_csv(us_path, us_etfs)
    exports.append(summarize("us_etf_adj_close", us_path, us_etfs, missing_us))

    world_path = args.output_dir / "world_index_adj_close.csv"
    write_wide_csv(world_path, world_indices)
    exports.append(summarize("world_index_adj_close", world_path, world_indices, []))

    frames = {"tw_etf": tw_etfs, "us_etf": us_etfs}
    preset_exports = []
    for file_name, (frame_key, symbol) in PRESET_ALIASES.items():
        frame = frames[frame_key]
        if symbol not in frame.columns:
            continue
        path = args.preset_dir / file_name
        write_symbol_csv(path, frame[symbol])
        preset_exports.append(
            {
                "file": path.as_posix(),
                "sourceGroup": frame_key,
                "symbol": symbol,
                "rows": int(frame[symbol].dropna().shape[0]),
            }
        )

    manifest = {
        "schemaVersion": 1,
        "packageId": "finlab_daily_adjusted_prices",
        "generatedAt": date.today().isoformat(),
        "source": "FinLab adjusted close tables",
        "methodology": {
            "returnBasis": "adjusted_close",
            "currency": "native",
            "fxTreatment": "none",
            "dividendTreatment": "Use FinLab adjusted close / restored price series as source-provided total-return proxy.",
            "appRuntime": "Do not call FinLab from the Flutter app. Review and bundle derived assets only.",
        },
        "configuredSymbols": {
            "twEtfs": TW_ETFS,
            "usEtfs": US_ETFS,
        },
        "exports": [summary.__dict__ for summary in exports],
        "presetExports": preset_exports,
    }

    manifest_path = args.output_dir / "manifest.json"
    with manifest_path.open("w", encoding="utf-8", newline="\n") as output_file:
        json.dump(manifest, output_file, indent=2, ensure_ascii=False)
        output_file.write("\n")

    print(json.dumps(manifest, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
