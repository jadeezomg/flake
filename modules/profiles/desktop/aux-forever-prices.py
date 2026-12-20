#!/usr/bin/env python3
"""Fetch auxForever hourly AH prices and write the auxForever_AppData addon.

The upstream companion is a Windows tray app; this Linux service fetches the
same JSON from the repository's data branch and writes prices.lua directly into
the Lightforge Proton prefix.
"""

from __future__ import annotations

import json
import os
import re
import sys
import urllib.request
from pathlib import Path

REGION = "eu"
MARKETS = ("pvp-horde",)  # EU-PvP, Horde
BASE_URL = "https://raw.githubusercontent.com/TylerHampton/aux-forever-companion/data"
MAX_BYTES = 16 * 1024 * 1024
ITEM_ID = re.compile(r"^[1-9][0-9]*$")


def is_int(value: object) -> bool:
    return type(value) is int


def fetch(
    region: str, market: str
) -> tuple[dict, list[tuple[int, int, int, int, int, int]]]:
    request = urllib.request.Request(
        f"{BASE_URL}/{region}/{market}.json",
        headers={"User-Agent": "aux-forever-prices-linux/1"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        raw = response.read(MAX_BYTES + 1)
    if len(raw) > MAX_BYTES:
        raise ValueError(f"{region}/{market}: response exceeds {MAX_BYTES} bytes")
    data = json.loads(raw)
    if data.get("v") != 1 or data.get("r") != region or data.get("m") != market:
        raise ValueError(f"{region}/{market}: unexpected snapshot schema")
    if not all(is_int(data.get(key)) for key in ("u", "h", "n")):
        raise ValueError(f"{region}/{market}: non-integer metadata")
    if data["u"] <= 0 or data["h"] <= 0 or data["n"] < 0:
        raise ValueError(f"{region}/{market}: invalid metadata")
    items = data.get("i")
    if not isinstance(items, dict):
        raise TypeError(f"{region}/{market}: invalid item map")
    rows = []
    for item_id, record in items.items():
        if not ITEM_ID.match(item_id):
            raise ValueError(f"{region}/{market}: invalid item id {item_id!r}")
        if (
            not isinstance(record, list)
            or len(record) != 5
            or not all(is_int(x) for x in record)
        ):
            raise ValueError(f"{region}/{market}: invalid record for {item_id}")
        market_price, lowest, usual, units, days = record
        if (
            market_price <= 0
            or lowest <= 0
            or usual <= 0
            or units < 0
            or not 1 <= days <= 365
        ):
            raise ValueError(f"{region}/{market}: out-of-range record for {item_id}")
        rows.append((int(item_id), market_price, lowest, usual, units, days))
    if len(rows) != data["n"]:
        raise ValueError(f"{region}/{market}: item count mismatch")
    rows.sort()
    return data, rows


def main() -> int:
    raw_dir = os.environ.get("WOW_DIR")
    if not raw_dir:
        print("aux-forever-prices: WOW_DIR is not set", file=sys.stderr)
        return 2
    wow_dir = Path(raw_dir)
    if not wow_dir.is_dir():
        print(
            f"aux-forever-prices: WoW directory not found: {wow_dir}", file=sys.stderr
        )
        return 1

    snapshots = [(market, *fetch(REGION, market)) for market in MARKETS]
    first = snapshots[0][1]
    lines = [
        "-- Generated locally by aux-forever-prices (plain numeric data only)",
        "AUX_COMPANION_DATA = {",
        f'  version = 1, region = "{REGION}", updated = {first["u"]},',
        "  markets = {",
    ]
    for market, data, rows in snapshots:
        lines.append(
            f'    ["{market}"] = {{ house = {data["h"]}, updated = {data["u"]}, '
            f"count = {data['n']}, items = {{"
        )
        lines.extend(
            f"      [{item_id}] = {{ {market_price}, {lowest}, {usual}, {units}, {days} }},"
            for item_id, market_price, lowest, usual, units, days in rows
        )
        lines.append("    } },")
    lines += ["  },", "}", ""]

    toc = (
        "## Interface: 16001\n"
        "## Title: auxForever AppData\n"
        "## Notes: Local hourly price table.\n"
        "## Version: 1.0.0\n"
        "\n"
        "prices.lua\n"
    )

    out_dir = wow_dir / "Interface" / "AddOns" / "auxForever_AppData"
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, content in (
        ("auxForever_AppData.toc", toc),
        ("prices.lua", "\n".join(lines)),
    ):
        tmp = out_dir / f".{name}.tmp"
        tmp.write_text(content, encoding="utf-8")
        os.replace(tmp, out_dir / name)

    total = sum(len(rows) for _, _, rows in snapshots)
    print(f"updated {total} items for {REGION}/{','.join(MARKETS)} -> {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
