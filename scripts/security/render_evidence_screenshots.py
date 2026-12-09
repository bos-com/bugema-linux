#!/usr/bin/env python3
"""Render clean terminal screenshots (PNG) from verbatim Bugema Linux evidence logs."""

from pathlib import Path
import textwrap
from PIL import Image, ImageDraw, ImageFont

FONT_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONT_MONO_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
FONT_UI_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

BG_OUTER = (24, 29, 39)
BG_TERM = (17, 21, 29)
BG_TITLEBAR = (34, 41, 55)
BORDER = (58, 69, 92)

FG_TEXT = (226, 232, 240)
FG_DIM = (148, 163, 184)
FG_CMD = (74, 222, 128)
FG_HEADER = (96, 165, 250)
FG_PASS = (74, 222, 128)
FG_WARN = (251, 191, 36)
FG_FAIL = (248, 113, 113)

MAX_COLS = 114
MAX_LINES = 68


def wrap_lines(raw_lines: list[str], rel_src: str) -> list[str]:
    wrapped: list[str] = []
    for raw in raw_lines:
        line = raw.rstrip("\r\n").expandtabs(4)
        if not line:
            wrapped.append("")
            continue
        if len(line) <= MAX_COLS:
            wrapped.append(line)
        else:
            wrapped.extend(textwrap.wrap(line, width=MAX_COLS, subsequent_indent="  "))
    if len(wrapped) > MAX_LINES:
        kept = wrapped[: MAX_LINES - 2]
        kept.append("")
        kept.append(f"[... truncated for display; full verbatim output in {rel_src} ...]")
        return kept
    return wrapped


def line_color(line: str) -> tuple[tuple[int, int, int], bool]:
    if line.startswith("$ "):
        return FG_CMD, True
    if line.startswith("--- [") or line.startswith("SECTION:") or line.startswith("==="):
        return FG_HEADER, True
    if "[PASS]" in line or "Status: active" in line or "upgrade result: True" in line:
        return FG_PASS, True
    if "[WARN]" in line or "enabled" in line and "N" == line.strip():
        return FG_WARN, True
    if "[FAIL]" in line or "Failed to start" in line or "apparmor filesystem is not mounted" in line:
        return FG_FAIL, True
    if line.startswith("TIMESTAMP:") or line.startswith("[..."):
        return FG_DIM, False
    return FG_TEXT, False


def render_terminal_png(title: str, src_path: Path, out_path: Path, repo_root: Path) -> None:
    rel_src = src_path.relative_to(repo_root).as_posix()
    raw_lines = src_path.read_text(encoding="utf-8", errors="replace").splitlines()
    lines = wrap_lines(raw_lines, rel_src)

    font_reg = ImageFont.truetype(FONT_MONO, 15)
    font_bold = ImageFont.truetype(FONT_MONO_BOLD, 15)
    font_title = ImageFont.truetype(FONT_UI_BOLD, 14)

    char_w = int(font_reg.getlength("M"))
    line_h = 22
    pad_x = 24
    pad_y = 18
    titlebar_h = 40
    outer_pad = 16

    term_w = MAX_COLS * char_w + pad_x * 2
    term_h = titlebar_h + len(lines) * line_h + pad_y * 2
    img_w = term_w + outer_pad * 2
    img_h = term_h + outer_pad * 2

    img = Image.new("RGB", (img_w, img_h), BG_OUTER)
    draw = ImageDraw.Draw(img)

    # Terminal window frame
    x0, y0 = outer_pad, outer_pad
    x1, y1 = x0 + term_w, y0 + term_h
    draw.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=BG_TERM, outline=BORDER, width=2)
    draw.rounded_rectangle([x0, y0, x1, y0 + titlebar_h], radius=10, fill=BG_TITLEBAR)
    draw.rectangle([x0, y0 + titlebar_h - 10, x1, y0 + titlebar_h], fill=BG_TITLEBAR)
    draw.line([x0, y0 + titlebar_h, x1, y0 + titlebar_h], fill=BORDER, width=1)

    # Window control dots
    dot_y = y0 + titlebar_h // 2
    for idx, color in enumerate([(239, 68, 68), (245, 158, 11), (34, 197, 94)]):
        cx = x0 + 22 + idx * 20
        draw.ellipse([cx - 6, dot_y - 6, cx + 6, dot_y + 6], fill=color)

    draw.text((x0 + 90, y0 + 11), f"kali@LAB3-4-6: ~ — {title}", font=font_title, fill=FG_TEXT)

    # Terminal text lines
    cur_y = y0 + titlebar_h + pad_y
    for line in lines:
        color, is_bold = line_color(line)
        font = font_bold if is_bold else font_reg
        draw.text((x0 + pad_x, cur_y), line, font=font, fill=color)
        cur_y += line_h

    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, format="PNG", optimize=True)


def main() -> None:
    repo_root = Path(__file__).resolve().parents[2]
    sec_ev = repo_root / "docs" / "security" / "evidence"
    sec_shot = repo_root / "docs" / "security" / "screenshots"
    qa_ev = repo_root / "docs" / "testing" / "evidence"
    qa_shot = repo_root / "docs" / "testing" / "screenshots"

    targets = [
        ("System Identity & Kernel Baseline", sec_ev / "01-system-identity.txt", sec_shot / "01-system-identity.png"),
        ("UFW Firewall Configuration & Status", sec_ev / "02-ufw-firewall.txt", sec_shot / "02-ufw-firewall.png"),
        ("User Accounts, Groups & Sudoers", sec_ev / "03-users-and-privileges.txt", sec_shot / "03-users-and-privileges.png"),
        ("Automatic Security Updates (unattended-upgrades)", sec_ev / "04-automatic-updates.txt", sec_shot / "04-automatic-updates.png"),
        ("AppArmor Status & Profiles", sec_ev / "05-apparmor-status.txt", sec_shot / "05-apparmor-status.png"),
        ("System Logs & Failed Units Audit", sec_ev / "06-system-logs-audit.txt", sec_shot / "06-system-logs-audit.png"),
        ("Network Ports & OpenSSH Configuration", sec_ev / "07-network-ports-ssh.txt", sec_shot / "07-network-ports-ssh.png"),
        ("Workstation Functional QA Test Run (FT-01..FT-06)", qa_ev / "qa-test-run.txt", qa_shot / "01-qa-test-run.png"),
    ]

    for title, src, dst in targets:
        render_terminal_png(title, src, dst, repo_root)
        print(f"Rendered {dst.relative_to(repo_root)}")


if __name__ == "__main__":
    main()
