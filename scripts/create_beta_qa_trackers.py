#!/usr/bin/env python3
"""Batch create beta QA trackers from beta-proactive-inject-pack.json."""

from __future__ import annotations

import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
PACK_PATH = (
    PROJECT_ROOT
    / "test-docs/v2.7.1/tracker-tab-catchup-push/beta-proactive-inject-pack.json"
)
OUTPUT_PATH = (
    PROJECT_ROOT
    / "test-docs/v2.7.1/tracker-tab-catchup-push/beta-tracker-ids.json"
)


def load_pack() -> dict:
    with PACK_PATH.open(encoding="utf-8") as f:
        return json.load(f)


def normalize_token(raw: str) -> str:
    """Match browser curl: authorization: Bearer <jwt>."""
    raw = raw.strip()
    if raw.lower().startswith("bearer "):
        return raw
    return f"Bearer {raw}"


def build_headers(
    token: str,
    app_id: str,
    chain_id: str,
    origin: str,
    device_id: str,
    device_type: str,
) -> dict[str, str]:
    return {
        "accept": "*/*",
        "Content-Type": "application/json",
        "authorization": normalize_token(token),
        "os-app-id": app_id,
        "os-chain-id": chain_id,
        "os-device-id": device_id,
        "os-device-type": device_type,
        "origin": origin,
        "referer": f"{origin.rstrip('/')}/",
    }


def post_tracker(url: str, headers: dict[str, str], body: dict) -> dict:
    data = json.dumps(body).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST", headers=headers)
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> int:
    token = os.environ.get("BETA_TOKEN", "").strip()
    if not token:
        print("ERROR: 请设置环境变量 BETA_TOKEN", file=sys.stderr)
        print("  export BETA_TOKEN='eyJ...'", file=sys.stderr)
        return 1

    pack = load_pack()
    meta = pack["meta"]
    api_base = os.environ.get("BETA_API_BASE", meta["api_base"]).rstrip("/")
    url = f"{api_base}{meta['api_path']}"
    headers = build_headers(
        token=token,
        app_id=os.environ.get("BETA_APP_ID", meta.get("os_app_id", "100")),
        chain_id=os.environ.get("BETA_CHAIN_ID", meta.get("os_chain_id", "84532")),
        origin=os.environ.get("BETA_ORIGIN", meta.get("origin", "https://edgen.beta.edgen.tech")),
        device_id=os.environ.get("BETA_DEVICE_ID", meta.get("os_device_id", "31290347567620710")),
        device_type=os.environ.get("BETA_DEVICE_TYPE", meta.get("os_device_type", "PC")),
    )

    results = {
        "created_at_ms": int(time.time() * 1000),
        "owner_id": meta["owner_id"],
        "api_url": url,
        "trackers": [],
        "summary": {"success": 0, "failed": 0},
    }

    print(f"POST {url}")
    print(f"owner_id={meta['owner_id']}, count={len(pack['trackers'])}\n")

    for item in pack["trackers"]:
        entry = {
            "pack_id": item["id"],
            "event_type": item["event_type"],
            "title": item["body"]["title"],
            "bind": item.get("bind"),
            "status": "pending",
        }
        try:
            resp = post_tracker(url, headers, item["body"])
            entry["response"] = resp
            code = resp.get("code")
            data = resp.get("data") or {}
            tracker_id = data.get("tracker_id")
            if code == 0 and tracker_id:
                entry["status"] = "success"
                entry["tracker_id"] = tracker_id
                results["summary"]["success"] += 1
                print(f"OK  {item['id']:30} tracker_id={tracker_id}")
            else:
                entry["status"] = "failed"
                results["summary"]["failed"] += 1
                print(f"FAIL {item['id']:30} code={code} resp={resp}")
        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", errors="replace")
            entry["status"] = "failed"
            entry["http_status"] = e.code
            entry["error_body"] = body
            results["summary"]["failed"] += 1
            print(f"HTTP {e.code} {item['id']:30} {body[:200]}")
        except Exception as e:  # noqa: BLE001
            entry["status"] = "failed"
            entry["error"] = str(e)
            results["summary"]["failed"] += 1
            print(f"ERR {item['id']:30} {e}")

        results["trackers"].append(entry)
        time.sleep(0.2)

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT_PATH.open("w", encoding="utf-8") as f:
        json.dump(results, f, ensure_ascii=False, indent=2)

    print(f"\nWrote {OUTPUT_PATH}")
    print(
        f"Done: success={results['summary']['success']} "
        f"failed={results['summary']['failed']}"
    )
    return 0 if results["summary"]["failed"] == 0 else 2


if __name__ == "__main__":
    raise SystemExit(main())
