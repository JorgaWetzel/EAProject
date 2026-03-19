#!/usr/bin/env python3
"""Monitor StrategyTester artifacts for key Robi runs and keep summaries up to date."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable, Mapping, Optional

PROJECT_ROOT = Path(__file__).resolve().parents[1]
REPORTS_DIR = PROJECT_ROOT / "reports"
LOGS_DIR = PROJECT_ROOT / "logs"
STATE_PATH = LOGS_DIR / "backtest-report-watch.json"
PARSER_SCRIPT = PROJECT_ROOT / "scripts" / "Parse-MT4Report.ps1"
BASELINE_VARIANT = "XAUUSD_RobiTrendEA_baseline_2024"
BASELINE_DIAG = REPORTS_DIR / "XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md"
COMPARISON_VARIANTS = [
    "comparison-20240701-20250331",
    "comparison-20240701-20250331-rerun-20260319-1205",
]
DEFAULT_VARIANTS = [BASELINE_VARIANT, *COMPARISON_VARIANTS]
NUMBER_RE = re.compile(r"-?\d+(?:[.,]\d+)?")
FLAT_REPORT_NAMES = ("StrategyTester.htm", "StrategyTester.html", "StrategyTester.xml")


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Watch for specific Robi backtest StrategyTester artifacts and parse them automatically."
    )
    parser.add_argument(
        "--variants",
        nargs="+",
        default=DEFAULT_VARIANTS,
        help="Variant names whose report folders should be monitored (defaults to the baseline and comparison runs).",
    )
    parser.add_argument(
        "--state",
        type=Path,
        default=STATE_PATH,
        help="JSON state file that remembers which reports were already parsed.",
    )
    parser.add_argument(
        "--flat-target",
        help="Variant name that should claim a flat reports/StrategyTester.* export. Use this when MT4 ignores the variant-specific report path and writes to the workspace root.",
    )
    return parser.parse_args()


def load_state(path: Path) -> dict[str, dict[str, object]]:
    if not path.exists():
        return {}
    with path.open(encoding="utf-8") as fp:
        try:
            data = json.load(fp)
        except json.JSONDecodeError:
            return {}
    if not isinstance(data, dict):
        return {}
    return data


def save_state(state: dict[str, dict[str, object]], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as fp:
        json.dump(state, fp, indent=2, ensure_ascii=False)


def find_strategy_report(variant_dir: Path) -> Optional[Path]:
    if not variant_dir.exists():
        return None
    for name in ("StrategyTester.htm", "StrategyTester.html", "StrategyTester.xml"):
        candidate = variant_dir / name
        if candidate.exists():
            return candidate
    candidates = sorted(
        variant_dir.rglob("StrategyTester*.htm*"),
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    return candidates[0] if candidates else None

def find_flat_strategy_report(state: dict[str, dict[str, object]]) -> Optional[Path]:
    last_flat = state.get("_flat_reports", {})
    last_mtime = last_flat.get("last_mtime")
    best: Optional[Path] = None
    best_mtime = -1.0
    for name in FLAT_REPORT_NAMES:
        candidate = REPORTS_DIR / name
        if not candidate.exists():
            continue
        try:
            mtime = candidate.stat().st_mtime
        except OSError:
            continue
        if last_mtime is not None and mtime <= last_mtime:
            continue
        if mtime > best_mtime:
            best = candidate
            best_mtime = mtime
    return best

def import_flat_strategy_report(variant: str, state: dict[str, dict[str, object]]) -> Optional[Path]:
    flat = find_flat_strategy_report(state)
    if not flat:
        return None
    variant_dir = REPORTS_DIR / variant
    variant_dir.mkdir(parents=True, exist_ok=True)
    destination = variant_dir / flat.name
    try:
        shutil.copy2(flat, destination)
    except OSError as exc:
        print(f"Failed to copy flat report {flat} to {destination}: {exc}")
        return None
    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    archive_name = f"{flat.stem}.{variant}.{timestamp}{flat.suffix}"
    archive_path = REPORTS_DIR / archive_name
    try:
        flat.rename(archive_path)
    except OSError as exc:
        print(f"Could not archive {flat} to {archive_path}: {exc}")
        fallback = REPORTS_DIR / f"{flat.stem}.{timestamp}{flat.suffix}"
        try:
            flat.rename(fallback)
            archive_path = fallback
        except OSError as fallback_exc:
            print(f"Failed to archive flat report fallback: {fallback_exc}")
    flat_log = state.setdefault("_flat_reports", {})
    flat_log["last_mtime"] = destination.stat().st_mtime
    flat_log["last_variant"] = variant
    flat_log["last_parsed_destination"] = str(destination)
    flat_log["last_archived"] = str(archive_path)
    print(f"Imported flat report {flat.name} into {destination} and archived origin as {archive_path.name}")
    return destination


def run_powershell(script: Path, args: Iterable[str]) -> bool:
    if not script.exists():
        print(f"Parser script missing: {script}")
        return False
    cmd = ["powershell.exe", "-ExecutionPolicy", "Bypass", "-File", str(script), *args]
    try:
        result = subprocess.run(
            cmd,
            check=True,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
    except subprocess.CalledProcessError as exc:
        print(f"Parse script failed ({script.name}): exit {exc.returncode}")
        if exc.stdout:
            print(exc.stdout)
        if exc.stderr:
            print(exc.stderr, file=sys.stderr)
        return False
    stdout_text = result.stdout.strip()
    if stdout_text:
        print(stdout_text.encode("ascii", "replace").decode("ascii"))
    stderr_text = result.stderr.strip()
    if stderr_text:
        print(stderr_text.encode("ascii", "replace").decode("ascii"), file=sys.stderr)
    return True


def parse_summary_json(report_path: Path) -> Optional[Mapping[str, str]]:
    summary_path = report_path.with_suffix(report_path.suffix + ".summary.json")
    if not summary_path.exists():
        return None
    with summary_path.open(encoding="utf-8-sig") as fp:
        try:
            data = json.load(fp)
        except json.JSONDecodeError as exc:
            print(f"Summary JSON parse error: {exc}")
            return None
    if not isinstance(data, dict):
        return None
    return data


def parse_first_integer(value: str) -> int:
    if not value:
        return 0
    match = re.search(r"(\d+)", value)
    if not match:
        return 0
    try:
        return int(match.group(1))
    except ValueError:
        return 0


def parse_number(value: str) -> float:
    if not value:
        return 0.0
    match = NUMBER_RE.search(value)
    if not match:
        return 0.0
    fragment = match.group(0).replace(",", ".")
    try:
        return float(fragment)
    except ValueError:
        return 0.0


def format_avg(value: float, decimals: int = 2) -> str:
    return f"{value:.{decimals}f}"


def build_key_figures(summary: Mapping[str, str]) -> str:
    profit_trades = parse_first_integer(summary.get("profitTrades", ""))
    loss_trades = parse_first_integer(summary.get("lossTrades", ""))
    gross_profit = parse_number(summary.get("grossProfit", ""))
    gross_loss = parse_number(summary.get("grossLoss", ""))
    avg_profit = gross_profit / profit_trades if profit_trades else 0.0
    avg_loss = gross_loss / loss_trades if loss_trades else 0.0
    avg_loss_signed = -abs(avg_loss) if avg_loss else 0.0

    lines = [
        f"- **Total net profit**: {summary.get('totalNetProfit', 'N/A')}",
        f"- **Profit factor**: {summary.get('profitFactor', 'N/A')}, **expected payoff**: {summary.get('expectedPayoff', 'N/A')}",
        f"- **Profit trades**: {summary.get('profitTrades', '0')}, **loss trades**: {summary.get('lossTrades', '0')}",
        f"- **Short positions won**: {summary.get('shortPositionsWon', '0')}, **long positions won**: {summary.get('longPositionsWon', '0')}",
        f"- **Largest profit/loss**: {summary.get('largestProfitTrade', '0')} / {summary.get('largestLossTrade', '0')}",
    ]
    if profit_trades:
        lines.append(
            f"- **Average profit per win**: {summary.get('grossProfit', '0')} / {profit_trades} = **{format_avg(avg_profit)}**"
        )
    else:
        lines.append("- **Average profit per win**: not available (no profit trades yet)")
    if loss_trades:
        lines.append(
            f"- **Average loss per loss**: {abs(gross_loss):.2f} / {loss_trades} = **{format_avg(avg_loss_signed)}**"
        )
    else:
        lines.append("- **Average loss per loss**: not available (no loss trades yet)")
    lines.append(
        f"- **Consecutive wins/losses**: {summary.get('consecutiveWins', '0')} / {summary.get('consecutiveLosses', '0')}"
    )

    return "\n".join(lines)


def update_baseline_diagnostic(summary: Mapping[str, str]) -> None:
    if not BASELINE_DIAG.exists():
        print(f"Baseline diagnostic missing: {BASELINE_DIAG}")
        return
    content = BASELINE_DIAG.read_text(encoding="utf-8")
    marker = "## Observations & hypotheses"
    if marker not in content:
        print(f"Baseline diagnostic missing expected marker '{marker}'.")
        return
    _, tail = content.split(marker, maxsplit=1)
    period = summary.get("period", "unknown period")
    report_dir = f"reports/{BASELINE_VARIANT}"
    key_figures = build_key_figures(summary)
    source_block = (
        "## Source\n"
        f"- Latest usable `StrategyTester` data: `{report_dir}/StrategyTester.summary.json` ({period}).\n"
    )
    new_content = (
        "# Baseline run diagnostic: direction imbalance\n\n"
        f"{source_block}\n"
        "## Key figures\n"
        f"{key_figures}\n\n"
        f"{marker}{tail}"
    )
    BASELINE_DIAG.write_text(new_content, encoding="utf-8")
    print(f"Updated baseline diagnostic from {report_dir}/StrategyTester.summary.json")


def parse_metadata_timestamp(value: str) -> Optional[datetime]:
    if not value:
        return None
    try:
        return datetime.fromisoformat(value)
    except ValueError:
        return None


def latest_metadata_info(variant: str) -> Optional[tuple[Path, dict[str, object]]]:
    best_entry: Optional[tuple[Path, dict[str, object]]] = None
    best_time: Optional[datetime] = None
    for metadata_path in sorted(LOGS_DIR.glob("backtest-*-metadata.json")):
        try:
            raw = metadata_path.read_text(encoding="utf-8-sig")
        except (OSError, UnicodeDecodeError):
            continue
        try:
            data = json.loads(raw)
        except json.JSONDecodeError:
            continue
        if not isinstance(data, dict):
            continue
        report_name = data.get("reportName")
        report_path = data.get("reportPath", "")
        if report_name != variant and not str(report_path).endswith(variant):
            continue
        timestamp = parse_metadata_timestamp(data.get("timestamp", ""))
        if timestamp is None:
            try:
                timestamp = datetime.fromtimestamp(metadata_path.stat().st_mtime)
            except OSError:
                continue
        if best_time is None or timestamp > best_time:
            best_time = timestamp
            best_entry = (metadata_path, data)
    return best_entry


def handle_variant(
    variant: str,
    state: dict[str, dict[str, object]],
    flat_target: Optional[str] = None,
) -> Optional[Path]:
    variant_dir = REPORTS_DIR / variant
    report = find_strategy_report(variant_dir)
    if not report:
        print(f"No StrategyTester report found under {variant_dir}.")
        allow_flat_import = flat_target == variant
        if allow_flat_import:
            report = import_flat_strategy_report(variant, state)
        if not report:
            return None
    mtime = report.stat().st_mtime
    entry = state.get(variant)
    if entry and entry.get("path") == str(report) and entry.get("mtime") == mtime:
        print(f"{variant}: report already parsed at {report}.")
        return report
    print(f"New report detected for {variant}: {report}")
    if not run_powershell(PARSER_SCRIPT, ["-ReportPath", str(report)]):
        print(f"Failed to parse report for {variant}; skipping update.")
        return report
    summary = parse_summary_json(report)
    if variant == BASELINE_VARIANT and summary:
        update_baseline_diagnostic(summary)
    state[variant] = {"path": str(report), "mtime": mtime}
    return report


def log_metadata_status(variant: str, metadata_entry: Optional[tuple[Path, dict[str, object]]]) -> None:
    if not metadata_entry:
        print(f'{variant}: no metadata entries found under {LOGS_DIR}.')
        return
    path, metadata = metadata_entry
    status = metadata.get('status', 'unknown')
    timestamp = metadata.get('timestamp')
    if not timestamp:
        try:
            timestamp = datetime.fromtimestamp(path.stat().st_mtime).isoformat()
        except OSError:
            timestamp = 'unknown'
    report_path = metadata.get('reportPath', 'unknown')
    print(
        f'{variant}: latest metadata {path.name} status={status}, reportPath={report_path}, timestamp={timestamp}'
    )


def format_metadata_timestamp(entry: Optional[tuple[Path, dict[str, object]]]) -> Optional[str]:
    if not entry:
        return None
    path, metadata = entry
    raw = metadata.get('timestamp', '')
    parsed = parse_metadata_timestamp(raw) if raw else None
    if parsed:
        return parsed.isoformat()
    try:
        return datetime.fromtimestamp(path.stat().st_mtime).isoformat()
    except OSError:
        return None


def build_variant_snapshot(
    variant: str,
    report: Optional[Path],
    state_entry: Optional[dict[str, object]],
    metadata_entry: Optional[tuple[Path, dict[str, object]]],
) -> dict[str, object]:
    snapshot: dict[str, object] = {
        'variant': variant,
        'report_path': str(report) if report else None,
        'report_missing': report is None,
        'last_parsed_path': None,
        'last_parsed_time': None,
        'metadata_path': None,
        'metadata_status': 'missing',
        'metadata_timestamp': None,
    }
    if state_entry:
        snapshot['last_parsed_path'] = state_entry.get('path')
        mtime = state_entry.get('mtime')
        if isinstance(mtime, (int, float)):
            snapshot['last_parsed_time'] = datetime.fromtimestamp(mtime).isoformat()
    if metadata_entry:
        snapshot['metadata_path'] = metadata_entry[0].name
        snapshot['metadata_status'] = metadata_entry[1].get('status', 'unknown')
        snapshot['metadata_timestamp'] = format_metadata_timestamp(metadata_entry)
    return snapshot


def write_status_report(snapshots: list[dict[str, object]], path: Path = REPORTS_DIR / 'backtest-status-latest.md') -> None:
    timestamp = datetime.now(timezone.utc).isoformat(timespec='seconds')
    lines = [
        f"# Backtest status snapshot ({timestamp} UTC)",
        '',
        'Generated by scripts/watch_backtest_reports.py',
        '',
    ]
    for snapshot in snapshots:
        lines.append(f"## {snapshot['variant']}")
        report_path = snapshot.get('report_path')
        if report_path:
            parsed_note = (
                f"parsed at {snapshot.get('last_parsed_time')}"
                if snapshot.get('last_parsed_time') and snapshot.get('last_parsed_path') == report_path
                else 'not parsed yet'
            )
            lines.append(f"- **Report file**: `{report_path}` ({parsed_note})")
        else:
            lines.append('- **Report file**: missing (StrategyTester.* still pending).')
        metadata_path = snapshot.get('metadata_path')
        if metadata_path:
            lines.append(
                f"- **Metadata**: `{metadata_path}` status={snapshot.get('metadata_status')} (timestamp={snapshot.get('metadata_timestamp') or 'unknown'})"
            )
        else:
            lines.append('- **Metadata**: none available.')
        metadata_status = snapshot.get('metadata_status')
        if snapshot.get('report_missing') and metadata_status == 'started':
            lines.append(
                '  - **Action**: Run still `status="started"` without StrategyTester output; consider terminating/restarting the stuck MT4 session.'
            )
        elif metadata_status == 'started':
            lines.append(
                '  - **Note**: Run reports `status="started"`; keep monitoring until its StrategyTester artifact arrives.'
            )
        elif metadata_status in {'completed', 'ready'} and snapshot.get('report_missing'):
            lines.append(
                '  - **Warning**: metadata claims completion but no StrategyTester output exists.'
            )
        lines.append('')
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text('\n'.join(lines).rstrip() + '\n', encoding='utf-8')
    print(f'Wrote status snapshot to {path}')


def main() -> None:
    args = parse_arguments()
    state = load_state(args.state)
    print('Monitoring variants:', ', '.join(args.variants))
    if args.flat_target:
        print(f'Flat StrategyTester target: {args.flat_target}')
    snapshots: list[dict[str, object]] = []
    for variant in args.variants:
        report = handle_variant(variant, state, flat_target=args.flat_target)
        metadata_entry = latest_metadata_info(variant)
        log_metadata_status(variant, metadata_entry)
        snapshots.append(
            build_variant_snapshot(variant, report, state.get(variant), metadata_entry)
        )
    write_status_report(snapshots)
    save_state(state, args.state)

if __name__ == '__main__':
    main()
