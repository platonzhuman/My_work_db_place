#!/usr/bin/env python3
"""Проверить, что все боты Orca сидят на deepseek-v4.1-flash / high.

Только читает. Ничего не меняет.
Exit 0 — всё хорошо, exit 1 — есть FAIL.
"""

from __future__ import annotations

import json
import os
import sqlite3
import sys

PROFILE_DB = os.path.expanduser(
    "~/.config/orca/profiles/local-default/profile-state.db"
)
SESSION_DB = os.path.expanduser("~/.config/orca/agent-session-domain.db")

WANT_MODEL = "opencode-go/deepseek-v4.1-flash"
WANT_EFFORT = "high"


def load_bots() -> list[dict]:
    con = sqlite3.connect(PROFILE_DB)
    row = con.execute(
        "select payload from profile_state_documents where domain='botsNewerAgents'"
    ).fetchone()
    con.close()
    if not row:
        raise SystemExit("botsNewerAgents not found")
    return json.loads(row[0])


def load_session_options(session_id: str) -> dict | None:
    con = sqlite3.connect(SESSION_DB)
    row = con.execute(
        "select record_json from agent_session_records where session_id=?",
        (session_id,),
    ).fetchone()
    con.close()
    if not row:
        return None
    record = json.loads(row[0])
    return record.get("options")


def main() -> int:
    bots = load_bots()
    failures = 0
    print(f"{'BOT':22} {'LAUNCH':38} {'CHAT':38} RESULT")
    print("-" * 110)
    for bot in bots:
        name = bot.get("name", "?")
        launch = bot.get("launch") or {}
        launch_model = launch.get("model")
        launch_effort = (launch.get("options") or {}).get("effort")
        chat = bot.get("chatSessionId")
        chat_options = load_session_options(chat) if chat else None
        chat_model = (chat_options or {}).get("model")
        chat_effort = (chat_options or {}).get("effort")

        ok = (
            launch_model == WANT_MODEL
            and launch_effort == WANT_EFFORT
            and chat_model == WANT_MODEL
            and chat_effort == WANT_EFFORT
        )
        if not ok:
            failures += 1

        print(
            f"{name:22} "
            f"{(launch_model or '-'):38} "
            f"{(chat_model or '-'):38} "
            f"{'OK' if ok else 'FAIL'}"
        )
        if not ok:
            print(
                f"  launch effort={launch_effort!r}, "
                f"chat effort={chat_effort!r}, chat={chat or '-'}"
            )

    print("-" * 110)
    print(f"bots={len(bots)} failures={failures}")
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
