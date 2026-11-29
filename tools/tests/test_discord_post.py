import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import discord_post as dp  # noqa: E402

LOG = (
    "Changelog v5.2.3:\r\n"
    "\t- First fix\r\n"
    "\t- Second fix\r\n"
    "\r\n"
    "Changelog v5.2.2:\r\n"
    "\t- Older fix\r\n"
)


def test_notes_of_one_version_only():
    assert dp.changelog_notes(LOG, "5.2.3") == ["First fix", "Second fix"]
    assert dp.changelog_notes(LOG, "5.2.2") == ["Older fix"]


def test_payload_has_notes_links_and_no_ping():
    p = dp.build_payload("5.2.3", ["First fix"])
    embed = p["embeds"][0]
    assert embed["title"] == "MCC Sandbox 5 v5.2.3 is out"
    assert "- First fix" in embed["description"]
    assert dp.STEAM_URL in embed["description"]
    assert "ARMA3-MCC5-v5.2.3" in embed["description"]
    assert p["content"] == ""
    assert p["allowed_mentions"] == {"parse": []}


def test_role_ping_only_allows_that_role():
    p = dp.build_payload("1.0", ["x"], "123456789")
    assert p["content"] == "<@&123456789>"
    assert p["allowed_mentions"] == {"parse": [], "roles": ["123456789"]}


@pytest.mark.parametrize("role", ["everyone", "@everyone", "here", " @here "])
def test_everyone_and_here(role):
    content, mentions = dp.ping_text(role)
    assert content in ("@everyone", "@here")
    assert mentions == {"parse": ["everyone"]}


# Chaos

def test_unknown_version_has_no_notes():
    assert dp.changelog_notes(LOG, "9.9.9") == []
    with pytest.raises(ValueError):
        dp.build_payload("9.9.9", [])


def test_empty_and_garbage_changelog():
    assert dp.changelog_notes("", "5.2.3") == []
    assert dp.changelog_notes("\x00\r\n\t-\r\nChangelog v5.2.3:", "5.2.3") == []


@pytest.mark.parametrize("role", ["<@&1>", "admins", "12ab", "everyone here"])
def test_bad_ping_is_refused(role):
    with pytest.raises(ValueError):
        dp.ping_text(role)


def test_huge_changelog_fits_discord_limit():
    notes = ["x" * 500] * 50
    desc = dp.build_payload("1.0", notes)["embeds"][0]["description"]
    assert len(desc) <= dp.DESCRIPTION_MAX
    assert dp.STEAM_URL in desc


def test_non_discord_webhook_is_refused():
    with pytest.raises(ValueError):
        dp.post("https://example.com/hook", {})


def test_no_webhook_posts_nothing(monkeypatch, capsys):
    monkeypatch.delenv("DISCORD_WEBHOOK", raising=False)
    assert dp.main(["discord_post.py", "5.2.3"]) == 0
    assert "nothing posted" in capsys.readouterr().out


def test_bad_arguments():
    assert dp.main(["discord_post.py"]) == 2


def test_webhook_with_bom_quotes_and_newline_is_cleaned(monkeypatch):
    sent = {}
    monkeypatch.setenv("DISCORD_WEBHOOK", '﻿"https://discord.com/api/webhooks/1/abc"\r\n')
    monkeypatch.delenv("DISCORD_PING_ROLE", raising=False)
    monkeypatch.setattr(dp, "post", lambda url, payload: sent.setdefault("url", url) and 204)
    assert dp.main(["discord_post.py", "5.2.3"]) == 0
    assert sent["url"] == "https://discord.com/api/webhooks/1/abc"
