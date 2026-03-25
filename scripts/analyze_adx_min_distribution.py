from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path
import argparse
import re

LOG_DEFAULT = Path("tester/logs/20260319.log")
REPORT_DIR_DEFAULT = Path("reports")
PATTERN = re.compile(r"ADX=([0-9]+(?:\.[0-9]+)?),.*?min=([0-9]+(?:\.[0-9]+)?)")


def slugify(text: str) -> str:
    cleaned = re.sub(r"[^a-zA-Z0-9_.-]", "-", text.strip().lower())
    cleaned = re.sub(r"-+", "-", cleaned).strip("-")
    return cleaned or "run"


def parse_arguments():
    parser = argparse.ArgumentParser(
        description="Summarize ADX filter block lines by the min threshold that blocked the short-arm variant",
    )
    parser.add_argument(
        "--log",
        "-l",
        default=str(LOG_DEFAULT),
        help="Path to the tester log to inspect for 'ADX filter blocked trade' entries",
    )
    parser.add_argument(
        "--variant",
        "-v",
        default="short-arm-variant-20260319-v9",
        help="Friendly label for the variant/run that produced the log",
    )
    parser.add_argument(
        "--report-dir",
        "-r",
        default=str(REPORT_DIR_DEFAULT),
        help="Directory where the markdown snapshot should be written",
    )
    parser.add_argument(
        "--output",
        "-o",
        help="Explicit output path (overrides report dir + variant slug)",
    )
    return parser.parse_args()


def load_counts(log_path: Path):
    if not log_path.exists():
        raise SystemExit(f"Log not found: {log_path}")

    counts = Counter()
    totals = defaultdict(float)
    first_line = None

    for line in log_path.read_text(errors="ignore").splitlines():
        if "ADX filter blocked trade" not in line:
            continue
        match = PATTERN.search(line)
        if not match:
            continue
        adx = float(match.group(1))
        minv = float(match.group(2))
        counts[minv] += 1
        totals[minv] += adx
        if first_line is None:
            first_line = line.strip()

    if not counts:
        raise SystemExit("No ADX filter hits found in log. Check the log path or the variant name.")

    return counts, totals, first_line


def build_summary_lines(variant: str, log_path: Path, counts: Counter, totals: dict, first_line: str):
    total = sum(counts.values())
    now = datetime.now(timezone.utc)
    generated_ts = now.strftime("%Y-%m-%dT%H:%M:%SZ")

    lines = [
        f"# ADX min distribution snapshot for {variant}",
        "",
        f"- generated: {generated_ts} UTC",
        f"- log: {log_path}",
        f"- total ADX block rows: {total}",
        "",
        "## Distribution by min threshold (sorted)",
    ]

    for minv in sorted(counts):
        count = counts[minv]
        pct = (count / total) * 100
        avg_adx = totals[minv] / count
        lines.append(
            f"- min={minv:.2f}: {count} blocked trades ({pct:.1f}% of total), avg ADX={avg_adx:.2f}"
        )

    lines.extend([
        "",
        "## Observations",
    ])
    if first_line:
        lines.append(f"- first matching log line: {first_line}")
    lines.append("- majority of blocks still reference legacy min thresholds; watch for new min values once the variant relaxes the gate.")

    return lines, now


def main():
    args = parse_arguments()
    log_path = Path(args.log)
    variant = args.variant.strip() or "variant"
    report_dir = Path(args.report_dir)

    counts, totals, first_line = load_counts(log_path)
    summary_lines, timestamp = build_summary_lines(variant, log_path, counts, totals, first_line)

    report_dir.mkdir(parents=True, exist_ok=True)

    if args.output:
        report_path = Path(args.output)
        report_path.parent.mkdir(parents=True, exist_ok=True)
    else:
        slug = slugify(variant)
        filename_ts = timestamp.strftime("%Y%m%dT%H%M%SZ")
        report_path = report_dir / f"{slug}-adx-min-dist-{filename_ts}.md"

    report_path.write_text("\n".join(summary_lines) + "\n", encoding="utf-8")

    print(f"Wrote summary for {variant} with {sum(counts.values())} entries to {report_path}")
    print("Min thresholds captured:")
    for minv in sorted(counts):
        print(f"  min={minv:.2f} -> {counts[minv]} lines")


if __name__ == "__main__":
    main()
