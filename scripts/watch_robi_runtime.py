#!/usr/bin/env python3
"""Watch the Robi log artifacts and keep ADX snapshots/telemetry ready for the short-arm variant runs."""

from __future__ import annotations

import argparse
import json
import re
import shlex
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable, Optional, Tuple

DEFAULT_VARIANT = "short-arm-variant-20260319-v9"
TODAY_DATE = datetime.now(timezone.utc).strftime("%Y%m%d")
DEFAULT_TESTER_LOG = Path("tester/logs") / f"{TODAY_DATE}.log"
DEFAULT_MQL4_LOG = Path("mql4-logs") / f"{TODAY_DATE}.log"
DEFAULT_TERMINAL_LOG = Path("terminal-journal") / f"{TODAY_DATE}.log"
DEFAULT_STATE_FILE = Path("logs/robitrend-watch.json")
DEFAULT_REPORT_DIR = Path("reports")
PROJECT_ROOT = Path(__file__).resolve().parents[1]
EA_SOURCE_PATH = PROJECT_ROOT / "experts" / "XAUUSD_RobiTrendEA.mq4"
DEFAULT_BUILD_TAG = "2026-03-18_1502-live-verify"
BUILD_TAG_REGEX = re.compile(r'#define\s+EA_BUILD_TAG\s+"([^"]+)"')


def load_build_tag(source_path: Path) -> Optional[str]:
    if not source_path.exists():
        return None
    with source_path.open(encoding="utf-8", errors="ignore") as fp:
        for raw_line in fp:
            match = BUILD_TAG_REGEX.search(raw_line)
            if match:
                return match.group(1)
    return None


BUILD_TAG = load_build_tag(EA_SOURCE_PATH) or DEFAULT_BUILD_TAG
ADB_PATTERN = "ADX filter blocked trade"
RUNTIME_PATTERN = re.compile(rf"\[RobiTrendEA\]|build={re.escape(BUILD_TAG)}")
SL_ERROR_PATTERNS = ["Invalid S/L or T/P", "Entry SL too tight"]


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Monitor Robi log files, rerun the ADX min distribution snapshot when new blocks land, and record runtime hits."
    )
    parser.add_argument("-l", "--log", default=str(DEFAULT_TESTER_LOG), help="Tester log to inspect for ADX block lines")
    parser.add_argument("-v", "--variant", default=DEFAULT_VARIANT, help="Variant label for the current run")
    parser.add_argument("-r", "--report-dir", default=str(DEFAULT_REPORT_DIR), help="Directory where ADX snapshots are written")
    parser.add_argument("-s", "--state", default=str(DEFAULT_STATE_FILE), help="JSON state file that remembers the last processed line")
    parser.add_argument("--mql4-log", default=str(DEFAULT_MQL4_LOG), help="Daily MQL4 log to scan for runtime fingerprint lines")
    parser.add_argument("--terminal-log", default=str(DEFAULT_TERMINAL_LOG), help="Daily terminal journal log to scan for runtime fingerprint lines")
    parser.add_argument(
        "--force",
        action="store_true",
        help="Force rerun of the ADX snapshot even if no new block lines were detected",
    )
    parser.add_argument(
        "--status-report",
        default=None,
        help="Write a markdown runtime snapshot to this path template (supports {variant} and {timestamp} tokens; default reports/{variant}-runtime-status-{timestamp}.md).",
    )
    parser.add_argument(
        "--reload-note",
        default=None,
        help="Document the planned chart reload/terminal restart (timestamp + steps) that will happen before the next rerun.",
    )
    return parser.parse_args()


def load_state(state_path: Path) -> dict:
    if not state_path.exists():
        return {
            "last_block_line": 0,
            "last_snapshot": None,
            "last_report_parsed": {"path": None, "mtime": None, "parsed_at": None},
            "runtime_hits": {"mql4": {"count": 0, "line": None}, "terminal": {"count": 0, "line": None}},
            "sl_issues": {"mql4": {"count": 0, "line": None}, "terminal": {"count": 0, "line": None}},
            "log_mtimes": {"mql4": None, "terminal": None},
            "last_checked": None,
        }
    with state_path.open(encoding="utf-8") as fp:
        return json.load(fp)


def save_state(state: dict, state_path: Path) -> None:
    state_path.parent.mkdir(parents=True, exist_ok=True)
    with state_path.open("w", encoding="utf-8") as fp:
        json.dump(state, fp, indent=2, ensure_ascii=False)


def scan_adx_blocks(log_path: Path) -> list[Tuple[int, str]]:
    if not log_path.exists():
        print(f"Log not found: {log_path}")
        return []
    matches: list[Tuple[int, str]] = []
    with log_path.open(encoding="utf-8", errors="ignore") as fp:
        for idx, raw_line in enumerate(fp, start=1):
            if ADB_PATTERN not in raw_line:
                continue
            matches.append((idx, raw_line.rstrip("\n")))
    return matches


def scan_runtime_log(log_path: Path) -> Tuple[int, Optional[str]]:
    if not log_path.exists():
        return 0, None
    last_line: Optional[str] = None
    count = 0
    with log_path.open(encoding="utf-8", errors="ignore") as fp:
        for raw_line in fp:
            if RUNTIME_PATTERN.search(raw_line):
                count += 1
                last_line = raw_line.strip()
    return count, last_line


def scan_sl_issues(log_path: Path) -> Tuple[int, Optional[str]]:
    if not log_path.exists():
        return 0, None
    last_line: Optional[str] = None
    count = 0
    with log_path.open(encoding="utf-8", errors="ignore") as fp:
        for raw_line in fp:
            if any(pattern in raw_line for pattern in SL_ERROR_PATTERNS):
                count += 1
                last_line = raw_line.strip()
    return count, last_line


def run_analyze_snapshot(
    variant: str, log_path: Path, report_dir: Path
) -> Optional[str]:
    analyzer = Path(__file__).parent / "analyze_adx_min_distribution.py"
    if not analyzer.exists():
        print(f"Analyzer missing: {analyzer}")
        return None
    cmd = [sys.executable, str(analyzer), "--variant", variant, "--log", str(log_path), "--report-dir", str(report_dir)]
    try:
        result = subprocess.run(cmd, check=True, capture_output=True, text=True)
    except subprocess.CalledProcessError as exc:
        print("Failed to run ADX analyzer:")
        print(exc.stderr)
        raise
    report_path = None
    for line in result.stdout.splitlines():
        if "Wrote summary for" in line and "to" in line:
            report_path = line.split("to", 1)[1].strip()
            break
    print(result.stdout.strip())
    return report_path



def run_powershell_script(script: Path, args: Iterable[str] = ()) -> bool:
    if not script.exists():
        print(f"Script missing: {script}")
        return False
    cmd = ["powershell.exe", "-ExecutionPolicy", "Bypass", "-File", str(script), *args]
    try:
        result = subprocess.run(cmd, check=True, capture_output=True, text=True)
    except subprocess.CalledProcessError as exc:
        print(f"Script failed: {script.name} (exit {exc.returncode})")
        if exc.stdout:
            print(exc.stdout.strip())
        if exc.stderr:
            print(exc.stderr.strip(), file=sys.stderr)
        return False
    stdout = result.stdout.strip()
    stderr = result.stderr.strip()
    if stdout:
        print(stdout)
    if stderr:
        print(stderr, file=sys.stderr)
    return True

def find_variant_metadata(logs_root: Path, variant: str) -> Optional[dict]:
    metadata_files = sorted(
        logs_root.glob('backtest-*-metadata.json'),
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    for metadata_path in metadata_files:
        try:
            with metadata_path.open(encoding='utf-8-sig') as fp:
                data = json.load(fp)
        except json.JSONDecodeError as exc:
            print(f"Failed to parse metadata {metadata_path}: {exc}")
            continue
        if data.get('reportName') == variant:
            return {"path": metadata_path, "data": data}
    return None

def find_strategy_report(report_dir: Path) -> Optional[Path]:
    if not report_dir.exists():
        return None
    direct_names = ["StrategyTester.htm", "StrategyTester.html"]
    for name in direct_names:
        candidate = report_dir / name
        if candidate.exists():
            return candidate
    matches = sorted(report_dir.rglob('StrategyTester*.htm*'), key=lambda p: p.stat().st_mtime, reverse=True)
    return matches[0] if matches else None


def format_timestamp_with_zone(dt: datetime) -> str:
    tz_name = dt.tzname() or ""
    iso = dt.isoformat()
    if tz_name:
        return f"{iso} ({tz_name})"
    return iso


def format_mtime(value: Optional[float]) -> str:
    if value is None:
        return "missing"
    return format_timestamp_with_zone(datetime.fromtimestamp(value, timezone.utc).astimezone())


def build_status_report_path(template: Optional[str], variant: str, timestamp: datetime) -> Optional[Path]:
    token = timestamp.strftime("%Y%m%dT%H%M%SZ")
    if template is None:
        template = "reports/{variant}-runtime-status-{timestamp}.md"
    try:
        return Path(template.format(variant=variant, timestamp=token))
    except Exception as exc:
        print(f"Invalid status report template '{template}': {exc}")
        return None


def build_command_line() -> str:
    script = Path(sys.argv[0]).as_posix()
    args = " ".join(shlex.quote(arg) for arg in sys.argv[1:])
    return f"python {script} {args}".strip()


def describe_adx_summary(
    need_snapshot: bool,
    new_block_count: int,
    last_line: int,
    current_snapshot: Optional[str],
) -> str:
    snapshot_ref = current_snapshot or "not yet created"
    if need_snapshot:
        if new_block_count:
            return (
                f"Detected {new_block_count} new ADX block lines since line {last_line}; "
                f"snapshot rerun refreshed {snapshot_ref}."
            )
        return (
            f"Forced snapshot rerun (--force) despite no new block lines; latest snapshot stays at {snapshot_ref}."
        )
    return (
        f"No new ADX block lines since line {last_line}; snapshot remains pinned to {snapshot_ref}."
    )


def describe_runtime_summary(runtime_info: dict) -> str:
    def summarize(entry: dict, label: str) -> str:
        line = entry.get("line") or "none"
        return f"`{label}`: {entry['count']} hits (Δ{entry['delta']:+d}, last: {line})"

    mql4_desc = summarize(runtime_info["mql4"], runtime_info["mql4"].get("label", "mql4"))
    terminal_desc = summarize(runtime_info["terminal"], runtime_info["terminal"].get("label", "terminal"))
    sentence = "; ".join([mql4_desc, terminal_desc])
    if not (runtime_info["mql4"]["count"] or runtime_info["terminal"]["count"]):
        sentence += "; instrumentation still waits for the first runtime fingerprint."
    return sentence


def describe_sl_summary(sl_info: dict) -> str:
    def summarize(entry: dict, label: str) -> str:
        line = entry.get("line") or "none"
        return f"`{label}`: {entry['count']} hits (Δ{entry['delta']:+d}, last: {line})"

    mql4_desc = summarize(sl_info["mql4"], sl_info["mql4"].get("label", "mql4"))
    terminal_desc = summarize(sl_info["terminal"], sl_info["terminal"].get("label", "terminal"))
    sentence = "; ".join([mql4_desc, terminal_desc])
    if not (sl_info["mql4"]["count"] or sl_info["terminal"]["count"]):
        sentence += "; stop-distance guard still quiet."
    return sentence


def describe_log_freshness(entry: dict) -> str:
    label = entry["label"]
    path = entry["path"]
    timestamp = entry.get("timestamp")
    delta = entry.get("delta")
    time_desc = format_mtime(timestamp)
    if delta is None:
        delta_desc = "first observation"
    else:
        delta_desc = f"Δ {delta:+.0f}s"
    return f"- {label} (`{path}`) last modified: {time_desc} ({delta_desc})"


def write_runtime_status_report(
    path: Path,
    variant: str,
    timestamp: datetime,
    command_line: str,
    adx_summary: str,
    runtime_info: dict,
    sl_info: dict,
    next_actions: list[str],
    log_freshness: list[dict],
    reload_note: Optional[str],
) -> None:
    lines = [
        f"# Runtime status snapshot — {variant}",
        "",
        f"- timestamp: {format_timestamp_with_zone(timestamp)}",
        f"- source: `{command_line}`",
        "",
        "## Findings",
        f"1. {adx_summary}",
        f"2. {describe_runtime_summary(runtime_info)}",
        f"3. {describe_sl_summary(sl_info)}",
        "",
        "## Log freshness",
    ]
    for entry in log_freshness:
        lines.append(describe_log_freshness(entry))
    if reload_note:
        lines.extend(["", "## Planned reload/restart", f"- {format_timestamp_with_zone(timestamp)}: {reload_note}"])
    lines.extend(["", "## Next action"])
    for action in next_actions:
        lines.append(f"- {action}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Status snapshot written to: {path}")


def get_file_mtime(path: Path) -> Optional[float]:
    try:
        return path.stat().st_mtime
    except FileNotFoundError:
        return None


def main() -> None:
    args = parse_arguments()
    tester_log = Path(args.log)
    report_dir = Path(args.report_dir)
    state_path = Path(args.state)
    mql4_log_path = Path(args.mql4_log)
    terminal_log_path = Path(args.terminal_log)

    state = load_state(state_path)
    previous_last_block_line = state.get("last_block_line", 0)
    adx_lines = scan_adx_blocks(tester_log)
    new_blocks = [(line_no, text) for line_no, text in adx_lines if line_no > previous_last_block_line]

    need_snapshot = args.force or bool(new_blocks)
    latest_line = adx_lines[-1][0] if adx_lines else previous_last_block_line

    report_path = None
    if need_snapshot:
        print(
            f"Detected {len(new_blocks)} new ADX block lines since line {previous_last_block_line}. Re-running ADX snapshot for {args.variant}."
        )
        report_path = run_analyze_snapshot(args.variant, tester_log, report_dir)
        state["last_block_line"] = latest_line
    else:
        print(
            f"No new ADX block lines since line {previous_last_block_line}. Snapshot already up to date at {latest_line}."
        )

    runtime_history = state.get("runtime_hits", {})
    prev_mql4_count = runtime_history.get("mql4", {}).get("count", 0)
    prev_terminal_count = runtime_history.get("terminal", {}).get("count", 0)

    mql4_count, mql4_line = scan_runtime_log(mql4_log_path)
    terminal_count, terminal_line = scan_runtime_log(terminal_log_path)

    delta_mql4 = mql4_count - prev_mql4_count
    delta_terminal = terminal_count - prev_terminal_count

    state["runtime_hits"] = {
        "mql4": {"count": mql4_count, "line": mql4_line},
        "terminal": {"count": terminal_count, "line": terminal_line},
    }

    sl_history = state.get("sl_issues", {})
    prev_mql4_sl = sl_history.get("mql4", {}).get("count", 0)
    prev_terminal_sl = sl_history.get("terminal", {}).get("count", 0)

    mql4_sl_count, mql4_sl_line = scan_sl_issues(mql4_log_path)
    terminal_sl_count, terminal_sl_line = scan_sl_issues(terminal_log_path)

    delta_mql4_sl = mql4_sl_count - prev_mql4_sl
    delta_terminal_sl = terminal_sl_count - prev_terminal_sl

    state["sl_issues"] = {
        "mql4": {"count": mql4_sl_count, "line": mql4_sl_line},
        "terminal": {"count": terminal_sl_count, "line": terminal_sl_line},
    }
    state["last_snapshot"] = report_path or state.get("last_snapshot")

    prev_mtime = state.get("log_mtimes", {})
    prev_mql4_mtime = prev_mtime.get("mql4")
    prev_terminal_mtime = prev_mtime.get("terminal")
    mql4_mtime = get_file_mtime(mql4_log_path)
    terminal_mtime = get_file_mtime(terminal_log_path)
    delta_mql4_mtime = None if prev_mql4_mtime is None or mql4_mtime is None else mql4_mtime - prev_mql4_mtime
    delta_terminal_mtime = None if prev_terminal_mtime is None or terminal_mtime is None else terminal_mtime - prev_terminal_mtime
    state["log_mtimes"] = {"mql4": mql4_mtime, "terminal": terminal_mtime}

    run_timestamp_local = datetime.now().astimezone()
    state["last_checked"] = run_timestamp_local.astimezone(timezone.utc).isoformat()

    runtime_delta = max(delta_mql4, 0) + max(delta_terminal, 0)
    if runtime_delta > 0:
        print(f"Detected {runtime_delta} new runtime fingerprint hits; running diagnostics.")
        inspect_script = PROJECT_ROOT / "scripts" / "Inspect-MT4ProfileEA.ps1"
        run_powershell_script(inspect_script)

        metadata_info = find_variant_metadata(PROJECT_ROOT / "logs", args.variant)
        if metadata_info:
            report_path_value = metadata_info["data"].get("reportPath")
            if report_path_value:
                variant_report_dir = Path(report_path_value)
                strategy_report = find_strategy_report(variant_report_dir)
                if strategy_report:
                    last_report_state = state.get("last_report_parsed", {})
                    last_report_path = last_report_state.get("path")
                    last_report_mtime = last_report_state.get("mtime")
                    report_mtime = strategy_report.stat().st_mtime
                    if last_report_path == str(strategy_report) and last_report_mtime == report_mtime:
                        print(f"Report {strategy_report} already parsed; skipping.")
                    else:
                        parse_script = PROJECT_ROOT / "scripts" / "Parse-MT4Report.ps1"
                        if run_powershell_script(parse_script, ["-ReportPath", str(strategy_report)]):
                            state["last_report_parsed"] = {
                                "path": str(strategy_report),
                                "mtime": report_mtime,
                                "parsed_at": run_timestamp_local.astimezone(timezone.utc).isoformat(),
                            }
                            print(f"Parsed telemetry report at {strategy_report}.")
                        else:
                            print(f"Parsing {strategy_report} failed; will retry when runtime hits change.")
                else:
                    print(f"StrategyTester report not found under {variant_report_dir}; waiting for the report to appear.")
            else:
                print(f"Metadata for variant {args.variant} lacks reportPath; please rerun Parse-MT4Report.ps1 once the HTML report exists.")
        else:
            print(f"No metadata file for variant {args.variant} yet; unable to locate report automatically.")

    save_state(state, state_path)

    print("Runtime hit summary:")
    last_mql4_line = mql4_line or "none"
    last_terminal_line = terminal_line or "none"
    print(f"  mql4 log hits: {mql4_count} (delta {delta_mql4:+d}, last: {last_mql4_line})")
    print(f"  terminal log hits: {terminal_count} (delta {delta_terminal:+d}, last: {last_terminal_line})")
    if not mql4_count and not terminal_count:
        print("  No runtime fingerprint entries yet; instrumentation still pending.")
    print("SL issue summary:")
    last_mql4_sl = mql4_sl_line or "none"
    last_terminal_sl = terminal_sl_line or "none"
    print(f"  mql4 log SL hits: {mql4_sl_count} (delta {delta_mql4_sl:+d}, last: {last_mql4_sl})")
    print(f"  terminal log SL hits: {terminal_sl_count} (delta {delta_terminal_sl:+d}, last: {last_terminal_sl})")
    if not mql4_sl_count and not terminal_sl_count:
        print("  No SL warning lines yet; stop-distance guard still quiet.")
    if need_snapshot and report_path:
        print(f"Snapshot saved to: {report_path}")
    elif need_snapshot:
        print("Snapshot rerun triggered but analyzer did not report an output path.")

    runtime_info = {
        "mql4": {
            "path": str(mql4_log_path),
            "label": f"mql4-logs/{mql4_log_path.name}",
            "count": mql4_count,
            "delta": delta_mql4,
            "line": mql4_line,
        },
        "terminal": {
            "path": str(terminal_log_path),
            "label": f"terminal-journal/{terminal_log_path.name}",
            "count": terminal_count,
            "delta": delta_terminal,
            "line": terminal_line,
        },
    }
    sl_info = {
        "mql4": {
            "path": str(mql4_log_path),
            "label": f"mql4-logs/{mql4_log_path.name}",
            "count": mql4_sl_count,
            "delta": delta_mql4_sl,
            "line": mql4_sl_line,
        },
        "terminal": {
            "path": str(terminal_log_path),
            "label": f"terminal-journal/{terminal_log_path.name}",
            "count": terminal_sl_count,
            "delta": delta_terminal_sl,
            "line": terminal_sl_line,
        },
    }
    adx_summary = describe_adx_summary(
        need_snapshot,
        len(new_blocks),
        previous_last_block_line,
        state.get("last_snapshot"),
    )
    status_report_path = build_status_report_path(args.status_report, args.variant, run_timestamp_local)
    if status_report_path:
        command_line = build_command_line()
        next_actions = [
            "Document the next chart reload or terminal restart, rerun this watcher (`scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`), and let the generated runtime snapshot file capture the updated counts until `[RobiTrendEA]` finally appears.",
            f"If `[RobiTrendEA]` or `build={BUILD_TAG}` lines appear in either log, the watcher now auto-runs `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1`; verify the generated telemetry summary and align it with the ADX-block statistics.",
            "Continue tracking `Entry SL too tight` / `Invalid S/L or T/P` warnings and make sure this snapshot mentions them so the stop-distance guard stays documented while the instrumentation waits for runtime fingerprints.",
        ]
        log_freshness = [
            {
                "label": runtime_info["mql4"]["label"],
                "path": str(mql4_log_path),
                "timestamp": mql4_mtime,
                "delta": delta_mql4_mtime,
            },
            {
                "label": runtime_info["terminal"]["label"],
                "path": str(terminal_log_path),
                "timestamp": terminal_mtime,
                "delta": delta_terminal_mtime,
            },
        ]
        write_runtime_status_report(
            status_report_path,
            args.variant,
            run_timestamp_local,
            command_line,
            adx_summary,
            runtime_info,
            sl_info,
            next_actions,
            log_freshness,
            args.reload_note,
        )


if __name__ == "__main__":
    main()
