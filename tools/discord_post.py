"""Post a release's changelog to a Discord channel through a webhook.

Run by the release workflow after the GitHub release is published:

    python tools/discord_post.py <version>

Reads the "Changelog v<version>:" block of MCC_changelog.txt and posts it as an embed with
links to the Steam Workshop page and the GitHub release.

Environment:
    DISCORD_WEBHOOK    webhook URL (a GitHub Actions secret). Missing: nothing is posted.
    DISCORD_PING_ROLE  optional: a role ID to ping, or "everyone" / "here". Missing: no ping.
"""
import json
import os
import pathlib
import re
import sys
import urllib.request

CHANGELOG = pathlib.Path(__file__).resolve().parent.parent / "MCC_changelog.txt"
STEAM_URL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3840123393"
GITHUB_RELEASE_URL = "https://github.com/haganahzion/Arma3-MCC5/releases/tag/ARMA3-MCC5-v{version}"
TITLE = "MCC Sandbox 5 v{version} is out"
USERNAME = "MCC Sandbox 5"
# Discord blocks requests without a normal User-Agent
USER_AGENT = "MCC5-release-notes (github.com/haganahzion/Arma3-MCC5)"
EMBED_COLOR = 0x4A7A3A
# Discord limits: embed description 4096 characters
DESCRIPTION_MAX = 4096
TIMEOUT = 20
WEBHOOK_PREFIXES = ("https://discord.com/api/webhooks/", "https://discordapp.com/api/webhooks/")
SPECIAL_PINGS = ("everyone", "here")


def changelog_notes(text, version):
    """Bullet lines of the "Changelog v<version>:" block, without their dash."""
    notes = []
    inside = False
    for line in text.splitlines():
        if re.match(r"^Changelog\b.*:\s*$", line.strip()):
            if inside:
                break
            inside = line.strip() == f"Changelog v{version}:"
            continue
        if inside:
            item = line.strip()
            if item.startswith("-"):
                notes.append(item[1:].strip())
            elif item:
                notes.append(item)
    return notes


def ping_text(role):
    """Message content and allowed mentions for the optional ping."""
    role = (role or "").strip().lstrip("@")
    if not role:
        return "", {"parse": []}
    if role in SPECIAL_PINGS:
        return f"@{role}", {"parse": ["everyone"]}
    if role.isdigit():
        return f"<@&{role}>", {"parse": [], "roles": [role]}
    raise ValueError(f"DISCORD_PING_ROLE must be a role ID, 'everyone' or 'here', not {role!r}")


def build_payload(version, notes, role=""):
    if not notes:
        raise ValueError(f"no changelog entries for v{version}")
    description = "\n".join(f"- {n}" for n in notes)
    links = f"\n\n[Steam Workshop]({STEAM_URL})  |  [GitHub release]({GITHUB_RELEASE_URL.format(version=version)})"
    if len(description) + len(links) > DESCRIPTION_MAX:
        description = description[: DESCRIPTION_MAX - len(links) - 3].rstrip() + "..."
    content, mentions = ping_text(role)
    return {
        "username": USERNAME,
        "content": content,
        "allowed_mentions": mentions,
        "embeds": [{
            "title": TITLE.format(version=version),
            "url": STEAM_URL,
            "description": description + links,
            "color": EMBED_COLOR,
        }],
    }


def post(webhook, payload):
    if not webhook.startswith(WEBHOOK_PREFIXES):
        raise ValueError("DISCORD_WEBHOOK is not a Discord webhook URL")
    req = urllib.request.Request(
        webhook,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "User-Agent": USER_AGENT},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
        return resp.status


def main(argv):
    if len(argv) != 2:
        print("usage: discord_post.py <version>")
        return 2
    version = argv[1].strip()
    # A secret pasted or piped in may carry a byte order mark, quotes or line breaks
    webhook = os.environ.get("DISCORD_WEBHOOK", "").strip().strip("﻿\"' \r\n\t")
    if not webhook:
        print("DISCORD_WEBHOOK not set, nothing posted")
        return 0
    notes = changelog_notes(CHANGELOG.read_text(encoding="utf-8"), version)
    payload = build_payload(version, notes, os.environ.get("DISCORD_PING_ROLE", ""))
    status = post(webhook, payload)
    print(f"posted v{version} to Discord ({len(notes)} entries, HTTP {status})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
