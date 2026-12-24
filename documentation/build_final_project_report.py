"""Build the submission report while preserving the supplied navy academic layout."""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

from build_report import convert_blocks

DOCS = Path(__file__).resolve().parent
SOURCE = DOCS / "CampusFix_Final_Project_Report.md"
HTML_OUT = DOCS / "CampusFix_Final_Project_Report.html"
PDF_OUT = DOCS / "CampusFix_Final_Project_Report.pdf"
EDGE_CANDIDATES = [
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
]


def main() -> None:
    lines = SOURCE.read_text(encoding="utf-8").splitlines()
    declaration = next((i for i, line in enumerate(lines) if line.strip() == "## Declaration"), None)
    toc = next((i for i, line in enumerate(lines) if line.strip() == "## Table of Contents"), None)
    if declaration is None or toc is None or declaration >= toc:
        raise SystemExit("Report source must have a title section, Declaration and Table of Contents.")
    cover = convert_blocks(lines[:declaration])
    body = convert_blocks(lines[declaration:])
    document = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>CampusFix — Database Systems II Final Semester Project Report</title><style>
@page {{ size: A4; margin: 19mm 19mm 20mm; @bottom-left {{ content: "CampusFix — Database Systems II Project"; color: #66758a; font: 8pt Arial, sans-serif; }} @bottom-right {{ content: "Page " counter(page); color: #66758a; font: 8pt Arial, sans-serif; }} }}
* {{ box-sizing: border-box; }} body {{ margin: 0; color: #222; font: 10pt/1.48 Cambria, Georgia, serif; }}
h1, h2, h3 {{ color: #17365d; font-family: Arial, sans-serif; page-break-after: avoid; }} h1 {{ font-size: 20pt; text-align: center; margin: 11mm 0 4mm; }} h2 {{ font-size: 15pt; margin: 8mm 0 3mm; }} h3 {{ color: #2f75a5; font-size: 11.5pt; margin: 5mm 0 2mm; }}
p {{ text-align: justify; margin: 2mm 0 3mm; }} ul, ol {{ padding-left: 7mm; }} li {{ margin: 1.2mm 0; }}
table {{ width: 100%; border-collapse: collapse; margin: 4mm 0 6mm; font-size: 9pt; page-break-inside: auto; }} tr {{ page-break-inside: avoid; }} th {{ color: #fff; background: #17365d; text-align: left; font-family: Arial, sans-serif; }} th, td {{ border: 1px solid #aab9ca; padding: 2mm 2.5mm; vertical-align: top; }} tbody tr:nth-child(even) {{ background: #f2f5f8; }}
code {{ font: 8.5pt Consolas, monospace; color: #123e63; background: #f1f4f7; padding: .2mm .7mm; }} pre {{ white-space: pre-wrap; page-break-inside: avoid; border-left: 3px solid #2f75a5; padding: 3mm 4mm; background: #f3f6f9; font: 8pt/1.4 Consolas, monospace; }}
.cover {{ min-height: 255mm; display: flex; flex-direction: column; justify-content: center; page-break-after: always; color: #17365d; font-family: Arial, sans-serif; }} .cover h1 {{ font-size: 21pt; margin: 2mm 0; }} .cover h2 {{ font-size: 17pt; text-align: center; margin: 2mm 0; }} .cover h3 {{ color: #17365d; text-align: center; font-size: 12pt; margin: 2mm 0; }} .cover p {{ text-align: center; }} .cover table {{ margin-top: 10mm; color: #222; font-family: Cambria, Georgia, serif; }} .cover table th {{ width: 30%; }}
.evidence-placeholder {{ min-height: 34mm; margin: 4mm 0 6mm; border: 1px dashed #6e8ba9; background: #f7f9fb; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; padding: 4mm 6mm; page-break-inside: avoid; color: #17365d; font: 9pt Arial, sans-serif; }} .evidence-placeholder span {{ display: block; margin-top: 2mm; max-width: 150mm; color: #4f5d6e; font: 8.5pt/1.35 Cambria, Georgia, serif; }}
blockquote {{ margin: 4mm 0; padding: 3mm 5mm; background: #f2f5f8; border-left: 3px solid #2f75a5; }}
@media screen {{ body {{ max-width: 900px; margin: 24px auto; padding: 0 28px; }} .cover {{ min-height: 1050px; }} }}
</style></head><body><section class="cover">{cover}</section><main>{body}</main></body></html>"""
    HTML_OUT.write_text(document, encoding="utf-8")
    edge = next((candidate for candidate in EDGE_CANDIDATES if candidate.exists()), None)
    if edge is None:
        raise SystemExit(f"HTML created at {HTML_OUT}; Edge was not found, PDF was not created.")
    with tempfile.TemporaryDirectory(prefix="campusfix-final-report-") as profile:
        subprocess.run([
            str(edge), "--headless=new", "--disable-gpu", "--no-first-run",
            "--no-default-browser-check", f"--user-data-dir={profile}",
            "--no-pdf-header-footer", f"--print-to-pdf={PDF_OUT}", HTML_OUT.as_uri(),
        ], check=True, timeout=180, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not PDF_OUT.exists() or PDF_OUT.stat().st_size < 50_000:
        raise SystemExit("Edge did not produce a complete-looking project report PDF.")
    print(f"HTML report: {HTML_OUT}")
    print(f"PDF report: {PDF_OUT} ({PDF_OUT.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
