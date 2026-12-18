#!/usr/bin/env python3
"""Derive work-time calculator intervals from Claude Code transcript JSONL files.

Usage:
  derive_session_intervals.py SESSION.jsonl [MORE.jsonl ...] --end 2026-10-08T04:22:22Z
  derive_session_intervals.py SESSION.jsonl --start 2026-10-08T03:00:00Z --end 2026-10-08T04:22:22Z

The first user prompt is used as the session start. Turns that contain tool
calls count as work; other turns count as conversation. Gaps under 20
minutes count as conversation, and longer gaps count as excluded user waits.
Output is the JSON format accepted by calculate_time.py.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any


TERMINAL_TASK_EVENTS = {"task_complete"}
ABSENCE_THRESHOLD_MINUTES = 20


class InputError(ValueError):
    pass


def parse_timestamp(value: Any, label: str) -> datetime:
    if not isinstance(value, str):
        raise InputError(f"{label} must be an ISO 8601 timestamp string")
    normalized = value.strip()
    if normalized.endswith(" UTC"):
        normalized = normalized[:-4] + "+00:00"
    elif normalized.endswith(" JST"):
        normalized = normalized[:-4] + "+09:00"
    try:
        parsed = datetime.fromisoformat(normalized.replace("Z", "+00:00"))
    except ValueError as exc:
        raise InputError(f"{label} is not a valid ISO 8601 timestamp: {value}") from exc
    if parsed.tzinfo is None or parsed.utcoffset() is None:
        raise InputError(f"{label} must include a timezone offset")
    return parsed.astimezone(timezone.utc)


def content_blocks(record: dict[str, Any]) -> list[dict[str, Any]]:
    message = record.get("message")
    if not isinstance(message, dict):
        return []
    content = message.get("content")
    if isinstance(content, str):
        return [{"type": "text", "text": content}]
    if isinstance(content, list):
        return [block for block in content if isinstance(block, dict)]
    return []


def is_user_prompt(record: dict[str, Any]) -> bool:
    if record.get("type") != "user" or record.get("isMeta"):
        return False
    blocks = content_blocks(record)
    return bool(blocks) and not all(block.get("type") == "tool_result" for block in blocks)


def read_transcripts(paths: list[Path]) -> tuple[list[tuple[datetime, str]], list[datetime]]:
    """Read Claude Code transcripts and turn them into task start/complete events.

    A turn starts at a user prompt and ends at the last assistant message or
    tool result before the next prompt. Sidechain (subagent) records are ignored.
    """
    records: dict[str, tuple[datetime, dict[str, Any]]] = {}
    for path in paths:
        try:
            with path.open(encoding="utf-8") as source:
                for line_number, line in enumerate(source, 1):
                    try:
                        record = json.loads(line)
                    except json.JSONDecodeError as exc:
                        raise InputError(f"{path}: invalid JSON on line {line_number}: {exc}") from exc
                    if record.get("type") not in {"user", "assistant"} or record.get("isSidechain"):
                        continue
                    try:
                        when = parse_timestamp(record.get("timestamp"), f"{path}:{line_number} timestamp")
                    except InputError:
                        continue
                    key = record.get("uuid") or f"{path}:{line_number}"
                    records[key] = (when, record)
        except OSError as exc:
            raise InputError(f"cannot read session log: {exc}") from exc

    events: list[tuple[datetime, str]] = []
    tool_calls: list[datetime] = []
    last_activity: datetime | None = None
    for when, record in sorted(records.values(), key=lambda item: item[0]):
        if is_user_prompt(record):
            if last_activity is not None:
                events.append((last_activity, "task_complete"))
            events.append((when, "task_started"))
        elif record.get("type") == "assistant" and any(
            block.get("type") == "tool_use" for block in content_blocks(record)
        ):
            tool_calls.append(when)
        last_activity = when
    if last_activity is not None and events:
        events.append((last_activity, "task_complete"))
    return events, tool_calls


def derive_intervals(
    events: list[tuple[datetime, str]],
    tool_calls: list[datetime],
    requested_start: datetime | None,
    end: datetime,
) -> dict[str, Any]:
    tasks: list[tuple[datetime, datetime, bool]] = []
    active_start: datetime | None = None

    for when, event_type in events:
        if event_type == "task_started":
            if active_start is not None:
                if when > active_start:
                    tasks.append((active_start, when, any(active_start <= call <= when for call in tool_calls)))
            active_start = when
        elif event_type in TERMINAL_TASK_EVENTS and active_start is not None:
            if when > active_start:
                tasks.append((active_start, when, any(active_start <= call <= when for call in tool_calls)))
            active_start = None

    if active_start is not None and active_start < end:
        tasks.append((active_start, end, any(active_start <= call <= end for call in tool_calls)))

    if not tasks:
        raise InputError("no complete task interval found in the session log")

    session_start = requested_start or tasks[0][0]
    if end <= session_start:
        raise InputError("end must be later than the session start")

    if session_start < tasks[0][0] or session_start >= end:
        raise InputError("start must fall within the recorded session and before end")

    intervals: list[dict[str, str]] = []
    cursor = session_start
    threshold = timedelta(minutes=ABSENCE_THRESHOLD_MINUTES)

    for task_start, task_end, has_tools in tasks:
        if task_end <= session_start or task_start >= end:
            continue
        task_start = max(task_start, session_start)
        task_end = min(task_end, end)
        if task_start > cursor:
            gap_kind = "conversation" if task_start - cursor < threshold else "user_wait"
            intervals.append({"start": cursor.isoformat(), "end": task_start.isoformat(), "kind": gap_kind})
        if task_end > cursor:
            intervals.append({
                "start": max(cursor, task_start).isoformat(),
                "end": task_end.isoformat(),
                "kind": "work" if has_tools else "conversation",
            })
        cursor = task_end

    if cursor < end:
        trailing_kind = "conversation" if end - cursor < threshold else "user_wait"
        intervals.append({"start": cursor.isoformat(), "end": end.isoformat(), "kind": trailing_kind})

    return {
        "start": session_start.isoformat(),
        "end": end.isoformat(),
        "absence_threshold_minutes": ABSENCE_THRESHOLD_MINUTES,
        "intervals": intervals,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("session_jsonl", type=Path, nargs="+", help="Claude Code transcript JSONL file(s) for the current conversation")
    parser.add_argument("--start", help="Optional task start time; defaults to the first task in the session")
    parser.add_argument("--end", required=True, help="Session end time in ISO 8601 format with timezone")
    args = parser.parse_args()

    try:
        end = parse_timestamp(args.end, "--end")
        start = parse_timestamp(args.start, "--start") if args.start else None
        events, tool_calls = read_transcripts(args.session_jsonl)
        result = derive_intervals(events, tool_calls, start, end)
    except InputError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    json.dump(result, sys.stdout, ensure_ascii=False, indent=2)
    sys.stdout.write("\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
