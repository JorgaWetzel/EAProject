from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
import math
import re
import statistics
import argparse

LOG_DEFAULT = Path(r"C:/EAProject/tester/logs/20260319.log")
REPORT_DIR_DEFAULT = Path(r"C:/EAProject/reports")
PATTERN = re.compile(r"ADX filter blocked trade.*?ADX=(\d+\.\d+)", re.DOTALL)


def percentile(sorted_values, percent):
    if not sorted_values:
        return None
    k = (len(sorted_values) - 1) * percent / 100
    lower = int(math.floor(k))
    upper = min(lower + 1, len(sorted_values) - 1)
    if upper == lower:
        return sorted_values[lower]
    weight = k - lower
    return sorted_values[lower] * (1 - weight) + sorted_values[upper] * weight


def parse_thresholds(threshold_arg: str):
    parts = [part.strip() for part in threshold_arg.split(",") if part.strip()]
    if not parts:
        raise ValueError("Threshold list cannot be empty")
    thresholds = sorted({float(part) for part in parts})
    return thresholds


def slugify(text: str) -> str:
    cleaned = re.sub(r"[^a-zA-Z0-9_.-]", "-", text.strip().lower())
    cleaned = re.sub(r"-+", "-", cleaned).strip("-")
    return cleaned or "run"


def main():
    parser = argparse.ArgumentParser(
        description="Summarize ADX filter block entries so the short-arm variant thresholds can be evaluated"
    )
    parser.add_argument(
        "--log",
        "-l",
        default=str(LOG_DEFAULT),
        help="Path to the tester log containing 'ADX filter blocked trade' entries",
    )
    parser.add_argument(
        "--variant",
        "-v",
        default="short-arm-variant-20260319-v7",
        help="Friendly name for the variant/run being analyzed",
    )
    parser.add_argument(
        "--report-dir",
        "-r",
        default=str(REPORT_DIR_DEFAULT),
        help="Directory where the markdown summary should be written",
    )
    parser.add_argument(
        "--thresholds",
        "-t",
        default="13,14,15,16,17,18",
        help="Comma-separated list of ADX thresholds for coverage reporting (e.g. 15,16,17)",
    )

    args = parser.parse_args()
    log_path = Path(args.log)
    report_dir = Path(args.report_dir)
    variant = args.variant.strip()
    thresholds = parse_thresholds(args.thresholds)

    if not log_path.exists():
        print(f"Log not found: {log_path}")
        raise SystemExit(1)

    report_dir.mkdir(parents=True, exist_ok=True)

    log_contents = log_path.read_text(encoding="utf-8", errors="ignore")
    matches = PATTERN.findall(log_contents)
    if not matches:
        print("No ADX filter block entries found. Ensure the log path is correct.")
        raise SystemExit(1)

    values = [float(match) for match in matches]
    counts = Counter(int(math.floor(value)) for value in values)
    sorted_values = sorted(values)

    stats = {
        "min": min(sorted_values),
        "max": max(sorted_values),
        "mean": statistics.mean(sorted_values),
        "median": statistics.median(sorted_values),
        "90th": percentile(sorted_values, 90),
        "95th": percentile(sorted_values, 95),
    }

    threshold_stats = {}
    for threshold in thresholds:
        count = sum(1 for value in values if value <= threshold)
        threshold_stats[threshold] = count

    total = len(values)

    now_utc = datetime.now(timezone.utc)
    timestamp = now_utc.strftime("%Y-%m-%dT%H%M%SZ")
    filename_ts = now_utc.strftime("%Y%m%dT%H%M%SZ")
    variant_slug = slugify(variant)

    summary_lines = [
        f"# ADX block summary for {variant}",
        "",
        f"- generated: {timestamp} UTC",
        f"- log: {log_path}",
        f"- total ADX block rows: {total}",
        "",
        "## Overview",
        f"- min ADX: {stats['min']:.2f}",
        f"- max ADX: {stats['max']:.2f}",
        f"- mean ADX: {stats['mean']:.2f}",
        f"- median ADX: {stats['median']:.2f}",
        f"- 90th percentile ADX: {stats['90th']:.2f}",
        f"- 95th percentile ADX: {stats['95th']:.2f}",
        "",
        "## Bucket counts (floor values)",
    ]
    for bucket in sorted(counts):
        summary_lines.append(f"- {bucket}: {counts[bucket]}")

    summary_lines.extend([
        "",
        "## Top 5 buckets",
    ])
    for bucket, count in counts.most_common(5):
        summary_lines.append(f"- {bucket}: {count}")

    summary_lines.extend([
        "",
        "## Threshold coverage",
    ])
    for threshold in thresholds:
        count = threshold_stats[threshold]
        percent = (count / total) * 100
        summary_lines.append(
            f"- <= {threshold:.2f}: {count} entries ({percent:.1f}%)"
        )

    report_path = report_dir / f"{variant_slug}-adx-block-summary-{filename_ts}.md"
    report_path.write_text("\n".join(summary_lines), encoding="utf-8")

    print(f"Total ADX filter block rows: {total}")
    print(f"Min/Max ADX: {stats['min']:.2f}/{stats['max']:.2f}")
    print(f"Mean ADX: {stats['mean']:.2f}, Median ADX: {stats['median']:.2f}")
    print(f"90th/95th percentiles: {stats['90th']:.2f}/{stats['95th']:.2f}")
    print("Bucket counts (floor values):")
    for bucket in sorted(counts):
        print(f"  {bucket}: {counts[bucket]}")
    print("Top 5 buckets:")
    for bucket, count in counts.most_common(5):
        print(f"  {bucket} -> {count}")
    print("Threshold coverage:")
    for threshold in thresholds:
        count = threshold_stats[threshold]
        percent = (count / total) * 100
        print(f"  <= {threshold:.2f}: {count} entries ({percent:.1f}%)")
    print(f"Summary written to {report_path}")


if __name__ == "__main__":
    main()
