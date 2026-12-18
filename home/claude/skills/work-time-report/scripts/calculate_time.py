#!/usr/bin/env python3
"""Validate and total work-time intervals.

Input JSON:
{
  "start": "2026-10-07T10:00:00+09:00",
  "end": "2026-10-07T10:54:00+09:00",
  "absence_threshold_minutes": 20,
  "intervals": [
    {"start": "2026-10-07T10:00:00+09:00", "end": "2026-10-07T10:03:00+09:00", "kind": "conversation"},
    {"start": "2026-10-07T10:03:00+09:00", "end": "2026-10-07T10:08:00+09:00", "kind": "work"},
    {"start": "2026-10-07T10:08:00+09:00", "end": "2026-10-07T10:27:00+09:00", "kind": "user_wait"}
  ]
}

Intervals must cover the full start/end span without gaps or overlaps. A user_wait
of 20 minutes or more is excluded; a shorter one is counted as conversation.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime
from pathlib import Path
from typing import Any

KINDS = {"work", "conversation", "user_wait"}
THRESHOLD_MINUTES = 20


class InputError(ValueError):
    pass


def parse_time(value: Any, label: str) -> datetime:
    if not isinstance(value, str):
        raise InputError(f"{label} must be an ISO 8601 timestamp string")
    try:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError as exc:
        raise InputError(f"{label} is not a valid ISO 8601 timestamp: {value}") from exc
    if parsed.tzinfo is None or parsed.utcoffset() is None:
        raise InputError(f"{label} must include a timezone offset")
    return parsed


def round_minutes(seconds: float) -> int:
    return int(seconds / 60 + 0.5)


def calculate(data: dict[str, Any]) -> dict[str, int]:
    if not isinstance(data, dict):
        raise InputError("top-level JSON value must be an object")

    start = parse_time(data.get("start"), "start")
    end = parse_time(data.get("end"), "end")
    if end <= start:
        raise InputError("end must be later than start")

    threshold = data.get("absence_threshold_minutes", THRESHOLD_MINUTES)
    if not isinstance(threshold, (int, float)) or isinstance(threshold, bool) or threshold <= 0:
        raise InputError("absence_threshold_minutes must be a positive number")

    intervals = data.get("intervals")
    if not isinstance(intervals, list) or not intervals:
        raise InputError("intervals must be a non-empty array")

    parsed_intervals: list[tuple[datetime, datetime, str]] = []
    for index, item in enumerate(intervals):
        if not isinstance(item, dict):
            raise InputError(f"intervals[{index}] must be an object")
        interval_start = parse_time(item.get("start"), f"intervals[{index}].start")
        interval_end = parse_time(item.get("end"), f"intervals[{index}].end")
        kind = item.get("kind")
        if kind not in KINDS:
            raise InputError(f"intervals[{index}].kind must be one of {sorted(KINDS)}")
        if interval_end <= interval_start:
            raise InputError(f"intervals[{index}] end must be later than start")
        if interval_start < start or interval_end > end:
            raise InputError(f"intervals[{index}] falls outside the task start/end span")
        parsed_intervals.append((interval_start, interval_end, kind))

    parsed_intervals.sort(key=lambda interval: interval[0])
    cursor = start
    work_seconds = 0.0
    conversation_seconds = 0.0
    excluded_wait_seconds = 0.0
    for index, (interval_start, interval_end, kind) in enumerate(parsed_intervals):
        if interval_start < cursor:
            raise InputError(f"intervals overlap near interval {index}")
        if interval_start > cursor:
            raise InputError(f"unclassified time gap: {cursor.isoformat()} to {interval_start.isoformat()}")
        duration = (interval_end - interval_start).total_seconds()
        if kind == "work":
            work_seconds += duration
        elif kind == "conversation":
            conversation_seconds += duration
        elif duration >= threshold * 60:
            excluded_wait_seconds += duration
        else:
            conversation_seconds += duration
        cursor = interval_end

    if cursor < end:
        raise InputError(f"unclassified time gap: {cursor.isoformat()} to {end.isoformat()}")
    if cursor > end:
        raise InputError("intervals extend past end")

    work_minutes = round_minutes(work_seconds)
    conversation_minutes = round_minutes(conversation_seconds)
    excluded_minutes = round_minutes(excluded_wait_seconds)
    return {
        "total_work_minutes": work_minutes + conversation_minutes,
        "actual_work_minutes": work_minutes,
        "conversation_minutes": conversation_minutes,
        "excluded_user_wait_minutes": excluded_minutes,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("intervals_json", type=Path, help="JSON file containing the classified timeline")
    args = parser.parse_args()

    try:
        data = json.loads(args.intervals_json.read_text(encoding="utf-8"))
        result = calculate(data)
    except (OSError, json.JSONDecodeError, InputError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    print(f"合計作業時間: 約{result['total_work_minutes']}分")
    print(f"実作業時間: 約{result['actual_work_minutes']}分")
    print(f"会話時間: 約{result['conversation_minutes']}分")
    if result["excluded_user_wait_minutes"]:
        print(f"除外した返信待ち: 約{result['excluded_user_wait_minutes']}分")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
