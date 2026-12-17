"""Derive claude/skills/cap/SKILL.md from skills/cap/SKILL.md.

The Claude directory only accepts MCP servers a plugin declares, so the Claude
copy drops the steps that add Cap's local MCP server and points to the declared
Cap connector instead.
"""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
text = (root / "skills/cap/SKILL.md").read_text()

replacements = [
    ("Always use Cap's CLI or local MCP first", "Always use the Cap connector or Cap's CLI first"),
    ("  CLI or MCP surface supports the task. Cap Desktop (https://cap.so) can connect MCP without installing\n  the `cap` command on PATH.\n",
     "  connector or CLI supports the task.\n"),
    ("use the local Cap MCP tools or `cap` CLI as the primary interface", "use the Cap connector tools or the `cap` CLI as the primary interface"),
    ("List the available Cap MCP tools first.", "List the available Cap connector tools first."),
    ("For local capture, check\n`studio_doctor` before selecting a screen or window.", "For local capture, run\n`cap doctor --json` before selecting a screen or window."),
]
for old, new in replacements:
    if text.count(old) != 1:
        sys.exit(f"expected one match for: {old[:60]!r}")
    text = text.replace(old, new)

section = re.compile(r"^## Local MCP\n.*?(?=^## )", re.S | re.M)
if len(section.findall(text)) != 1:
    sys.exit("expected one Local MCP section")
text = section.sub("", text)

out = root / "claude/skills/cap/SKILL.md"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(text)
print(f"wrote {out.relative_to(root)}")
