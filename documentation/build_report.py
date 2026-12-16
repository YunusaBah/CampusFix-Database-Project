"""Render CampusFix_Final_Report.md to a paginated HTML and PDF using Edge."""

from __future__ import annotations

import html
import re
import subprocess
import tempfile
from pathlib import Path

DOCS = Path(__file__).resolve().parent
SOURCE = DOCS / "CampusFix_Final_Report.md"
HTML_OUT = DOCS / "CampusFix_Final_Report.html"
PDF_OUT = DOCS / "CampusFix_Final_Report.pdf"
EDGE_CANDIDATES = [
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
]


def slug(text: str) -> str:
    text = re.sub(r"<[^>]+>", "", text)
    text = re.sub(r"[^a-zA-Z0-9 -]", "", text).strip().lower()
    return re.sub(r"[ -]+", "-", text)


def inline(text: str) -> str:
    """Convert the small inline Markdown subset used by the report."""
    tokens: list[str] = []

    def hold(value: str) -> str:
        tokens.append(value)
        return f"\x00{len(tokens) - 1}\x00"

    text = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", lambda m: hold(
        f'<img src="{html.escape(m.group(2), quote=True)}" alt="{html.escape(m.group(1), quote=True)}">'), text)
    text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", lambda m: hold(
        f'<a href="{html.escape(m.group(2), quote=True)}">{html.escape(m.group(1))}</a>'), text)
    text = html.escape(text)
    text = re.sub(r"`([^`]+)`", lambda m: hold(f"<code>{m.group(1)}</code>"), text)
    text = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"<em>\1</em>", text)
    for index, value in enumerate(tokens):
        text = text.replace(f"\x00{index}\x00", value)
    return text


def convert_blocks(lines: list[str]) -> str:
    out: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        if not stripped:
            i += 1
            continue
        if stripped.startswith("```"):
            language = stripped[3:].strip()
            code: list[str] = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith("```"):
                code.append(lines[i])
                i += 1
            cls = f' class="language-{html.escape(language)}"' if language else ""
            out.append(f"<pre><code{cls}>{html.escape(chr(10).join(code))}</code></pre>")
            i += 1
            continue
        if re.match(r"^#{1,6}\s", stripped):
            match = re.match(r"^(#{1,6})\s+(.*)$", stripped)
            level, title = len(match.group(1)), match.group(2)
            out.append(f'<h{level} id="{slug(title)}">{inline(title)}</h{level}>')
            i += 1
            continue
        if stripped.startswith("|") and i + 1 < len(lines) and re.match(r"^\s*\|?\s*:?-{3,}", lines[i + 1]):
            headers = [cell.strip() for cell in stripped.strip("|").split("|")]
            i += 2
            rows: list[list[str]] = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append([cell.strip() for cell in lines[i].strip().strip("|").split("|")])
                i += 1
            out.append("<div class=\"table-wrap\"><table><thead><tr>" + "".join(f"<th>{inline(cell)}</th>" for cell in headers) + "</tr></thead><tbody>")
            for row in rows:
                out.append("<tr>" + "".join(f"<td>{inline(cell)}</td>" for cell in row) + "</tr>")
            out.append("</tbody></table></div>")
            continue
        if stripped in {"---", "***", "___"}:
            out.append("<hr>")
            i += 1
            continue
        if stripped.startswith("> "):
            quote: list[str] = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                quote.append(lines[i].strip()[1:].strip())
                i += 1
            out.append(f'<blockquote><p>{inline(" ".join(quote))}</p></blockquote>')
            continue
        if re.match(r"^[-*+]\s+", stripped) or re.match(r"^\d+\.\s+", stripped):
            ordered = bool(re.match(r"^\d+\.\s+", stripped))
            tag = "ol" if ordered else "ul"
            out.append(f"<{tag}>")
            while i < len(lines):
                item = lines[i].strip()
                m = re.match(r"^(?:[-*+]\s+|\d+\.\s+)(.*)$", item)
                if not m:
                    break
                out.append(f"<li>{inline(m.group(1))}</li>")
                i += 1
            out.append(f"</{tag}>")
            continue
        if stripped.startswith("<"):
            out.append(stripped)
            i += 1
            continue
        paragraph = [stripped]
        i += 1
        while i < len(lines):
            nxt = lines[i].strip()
            if not nxt or nxt.startswith(("#", "|", "```", "> ", "---")) or re.match(r"^(?:[-*+]\s+|\d+\.\s+)", nxt):
                break
            paragraph.append(nxt)
            i += 1
        out.append(f"<p>{inline(' '.join(paragraph))}</p>")
    return "\n".join(out)


def main() -> None:
    markdown = SOURCE.read_text(encoding="utf-8").splitlines()
    toc_index = next((i for i, line in enumerate(markdown) if line.strip() == "## Table of Contents"), None)
    if toc_index is None:
        raise SystemExit("Report source has no Table of Contents section.")
    cover_html = convert_blocks(markdown[:toc_index])
    body_html = convert_blocks(markdown[toc_index:])
    document = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>CampusFix Final Report</title><style>
@page {{ size: A4; margin: 20mm 18mm 21mm; @bottom-right {{ content: "CampusFix  ·  " counter(page); color: #64736b; font: 8pt 'Segoe UI', sans-serif; }} }}
* {{ box-sizing: border-box; }} body {{ color: #1b2822; font: 10pt/1.52 'Segoe UI', Arial, sans-serif; }}
a {{ color: #175944; text-decoration: none; }} .cover {{ min-height: 245mm; display:flex; flex-direction:column; justify-content:center; page-break-after:always; border-left: 9px solid #dca64d; padding: 18mm 15mm; background:linear-gradient(135deg,#f4f7f2 0%,#fff 75%); }}
.cover h1 {{ color:#123d32; font: 600 42pt/1.02 Georgia,serif; margin:0 0 10mm; }} .cover h2 {{ color:#39745d; font:500 21pt/1.18 Georgia,serif; margin:0 0 5mm; }} .cover h3 {{ color:#4f5e56; font-size:12pt; letter-spacing:.08em; text-transform:uppercase; margin:0 0 18mm; }} .cover p {{ margin:2.5mm 0; }} .cover blockquote {{ margin-top:15mm; border-top:1px solid #d9e2da; padding-top:5mm; color:#786749; font-size:9pt; }}
h1 {{ color:#123d32; font:600 25pt Georgia,serif; }} h2 {{ color:#174a3b; font:600 17pt Georgia,serif; margin:10mm 0 3mm; page-break-after:avoid; }} h3 {{ color:#254d3e; font-size:12pt; margin:7mm 0 2mm; page-break-after:avoid; }} p {{ margin:2.3mm 0 3.5mm; }} ul,ol {{ padding-left:7mm; }} li {{ margin:1.1mm 0; }}
.table-wrap {{ overflow:visible; margin:4mm 0 6mm; }} table {{ width:100%; border-collapse:collapse; font-size:8.5pt; page-break-inside:auto; }} thead {{ display:table-header-group; }} tr {{ page-break-inside:avoid; }} th {{ color:#fff; background:#174a3b; text-align:left; }} th,td {{ border:1px solid #dce4dd; padding:2.2mm 2.5mm; vertical-align:top; }} tbody tr:nth-child(even) {{ background:#f4f7f3; }}
blockquote {{ margin:4mm 0; padding:3mm 5mm; border-left:3px solid #dba449; color:#627068; background:#f7f8f5; }} code {{ font:8.5pt Consolas,monospace; color:#164d3b; background:#f0f4ef; padding:.3mm 1mm; }} pre {{ padding:4mm; background:#f1f4f1; border:1px solid #dce4dd; white-space:pre-wrap; font:8pt/1.4 Consolas,monospace; page-break-inside:avoid; }} img {{ display:block; max-width:100%; max-height:220mm; object-fit:contain; margin:5mm auto; }} hr {{ border:0; border-top:1px solid #dce4dd; margin:7mm 0; }}
#table-of-contents + ol {{ columns:1; }} #table-of-contents ~ ol {{ padding:5mm 6mm; border:1px solid #e0e7e0; background:#f7f9f6; }} #table-of-contents ~ ol li {{ margin:2mm 0; }}
@media screen {{ body {{ max-width:900px; margin:24px auto; padding:0 28px; }} .cover {{ min-height:800px; }} }}
</style></head><body><section class="cover">{cover_html}</section><main>{body_html}</main></body></html>"""
    HTML_OUT.write_text(document, encoding="utf-8")
    edge = next((candidate for candidate in EDGE_CANDIDATES if candidate.exists()), None)
    if edge is None:
        print(f"HTML report created at {HTML_OUT}; Microsoft Edge was not found, so PDF was not generated.")
        return
    with tempfile.TemporaryDirectory(prefix="campusfix-report-edge-") as profile:
        command = [
            str(edge), "--headless=new", "--disable-gpu", "--no-first-run",
            "--no-default-browser-check", f"--user-data-dir={profile}",
            "--no-pdf-header-footer", f"--print-to-pdf={PDF_OUT}", HTML_OUT.as_uri(),
        ]
        subprocess.run(command, check=True, timeout=120, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not PDF_OUT.exists() or PDF_OUT.stat().st_size < 20_000:
        raise SystemExit("Edge did not produce a complete-looking PDF file.")
    print(f"HTML report: {HTML_OUT}")
    print(f"PDF report: {PDF_OUT} ({PDF_OUT.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
