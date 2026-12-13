#!/usr/bin/env python3
"""Build a self-contained HTML showcase and multi-page PDF from Flutter golden PNGs.

Usage:
    python3 tool/build_ui_gallery.py \
        --input test/screenshots/goldens \
        --output build/ui_gallery
"""

from __future__ import annotations

import argparse
import base64
import datetime as dt
import html
import json
import os
from pathlib import Path
from typing import Dict, List, Tuple

GROUPS: List[Tuple[str, str, str]] = [
    ("auth_", "auth", "المصادقة (Auth)"),
    ("student_", "student", "الطالب (Student)"),
    ("university_", "university", "الجامعة (University)"),
    ("training_", "training", "مركز التدريب (Training Center)"),
    ("admin_", "admin", "لوحة الإدارة (Admin)"),
]

ARABIC_TITLES: Dict[str, str] = {
    "auth_login": "تسجيل الدخول",
    "auth_register": "إنشاء حساب جديد",
    "auth_forget_password": "استعادة كلمة المرور",
    "auth_terms": "الشروط والأحكام",
    "student_home_4of6": "رئيسية الطالب (التقييم 4 من 6)",
    "student_home_completed": "رئيسية الطالب (اكتمل التقييم)",
    "student_assessment": "التقييم الذكي للميول",
    "student_recommendations": "توصيات التخصصات",
    "student_major_detail": "تفاصيل التخصص",
    "student_chat": "المستشار الذكي (المحادثة)",
    "student_profile": "ملف الطالب",
    "student_notifications": "إشعارات الطالب",
    "student_settings": "إعدادات الطالب",
    "student_help_center": "مركز المساعدة",
    "student_contact_us": "تواصل معنا",
    "student_rate_app": "تقييم التطبيق",
    "student_share_app": "مشاركة التطبيق",
    "university_home": "رئيسية الجامعة",
    "university_programs": "تخصصات الجامعة",
    "university_analytics": "تحليلات الجامعة",
    "university_students": "الطلاب المهتمون",
    "university_profile": "ملف الجامعة",
    "university_settings": "إعدادات الجامعة",
    "university_notifications": "إشعارات الجامعة",
    "university_faculties": "إدارة الكليات",
    "university_add_program": "إضافة / تعديل تخصص",
    "training_home": "رئيسية مركز التدريب",
    "training_programs": "البرامج التدريبية",
    "training_instructors": "المدربون",
    "training_requests": "طلبات التسجيل",
    "training_students": "الطلاب المتدربون",
    "training_center_profile": "ملف مركز التدريب",
    "training_notifications": "إشعارات المركز",
    "training_settings": "إعدادات المركز",
    "training_help": "المساعدة والدعم",
    "training_verification": "توثيق المركز",
    "admin_dashboard": "لوحة تحكم الإدارة",
    "admin_users": "إدارة المستخدمين",
    "admin_universities": "إدارة الجامعات",
    "admin_programs": "إدارة التخصصات",
    "admin_reports": "التقارير والإحصائيات",
    "admin_llm_usage": "استخدام الذكاء الاصطناعي",
    "admin_notifications": "إشعارات الإدارة",
    "admin_profile": "ملف المدير",
    "admin_settings": "إعدادات المنصة",
    "admin_add_user": "إضافة مستخدم جديد",
}


def classify_png(path: Path) -> dict:
    stem = path.stem
    if stem.endswith("_dark"):
        theme = "dark"
        base = stem[: -len("_dark")]
    elif stem.endswith("_light"):
        theme = "light"
        base = stem[: -len("_light")]
    else:
        theme = "light"
        base = stem

    group_key = "other"
    group_label = "شاشات أخرى"
    group_order = len(GROUPS)
    for idx, (prefix, key, label) in enumerate(GROUPS):
        if base.startswith(prefix):
            group_key = key
            group_label = label
            group_order = idx
            break

    title_ar = ARABIC_TITLES.get(base, base.replace("_", " ").title())
    return {
        "path": path,
        "filename": path.name,
        "base": base,
        "theme": theme,
        "theme_ar": "داكن" if theme == "dark" else "فاتح",
        "group_key": group_key,
        "group_label": group_label,
        "group_order": group_order,
        "title_ar": title_ar,
        "size_bytes": path.stat().st_size,
    }


def build_html(
    items: List[dict],
    output_html: Path,
    branch: str,
    commit_sha: str,
    generated_at: str,
) -> None:
    cards_html = []
    manifest = []

    for idx, item in enumerate(items):
        raw = item["path"].read_bytes()
        b64 = base64.b64encode(raw).decode("ascii")
        data_uri = f"data:image/png;base64,{b64}"
        size_kb = item["size_bytes"] / 1024.0

        manifest.append(
            {
                "index": idx,
                "title": item["title_ar"],
                "base": item["base"],
                "theme": item["theme"],
                "themeAr": item["theme_ar"],
                "group": item["group_key"],
                "groupLabel": item["group_label"],
                "filename": item["filename"],
            }
        )

        theme_badge_cls = "badge-dark" if item["theme"] == "dark" else "badge-light"
        cards_html.append(
            f"""
            <article class="card"
                     data-group="{html.escape(item['group_key'])}"
                     data-theme="{html.escape(item['theme'])}"
                     data-search="{html.escape((item['title_ar'] + ' ' + item['base'] + ' ' + item['group_label']).lower())}"
                     data-idx="{idx}">
              <div class="card-head">
                <div class="card-titles">
                  <h3>{html.escape(item['title_ar'])}</h3>
                  <span class="sub">{html.escape(item['group_label'])} · <code>{html.escape(item['base'])}</code></span>
                </div>
                <span class="badge {theme_badge_cls}">{html.escape(item['theme_ar'])}</span>
              </div>
              <button class="shot-btn" type="button" onclick="openLightbox({idx})" aria-label="عرض بحجم كامل">
                <img src="{data_uri}" alt="{html.escape(item['title_ar'])} ({html.escape(item['theme_ar'])})" loading="lazy" />
              </button>
              <div class="card-foot">
                <span>{html.escape(item['filename'])}</span>
                <span>{size_kb:.0f} KB</span>
              </div>
            </article>
            """
        )

    light_count = sum(1 for i in items if i["theme"] == "light")
    dark_count = sum(1 for i in items if i["theme"] == "dark")
    unique_screens = len({i["base"] for i in items})

    group_counts: Dict[str, int] = {}
    for item in items:
        group_counts[item["group_key"]] = group_counts.get(item["group_key"], 0) + 1

    group_buttons = [
        f'<button class="pill active" data-filter-group="all" onclick="setGroup(\'all\')">الكل ({len(items)})</button>'
    ]
    for _, g_key, g_label in GROUPS:
        if g_key in group_counts:
            group_buttons.append(
                f'<button class="pill" data-filter-group="{g_key}" onclick="setGroup(\'{g_key}\')">{html.escape(g_label)} ({group_counts[g_key]})</button>'
            )

    doc = f"""<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>NextStep AI — معرض واجهات Glass UI</title>
<style>
  :root {{
    --canvas: #EDF1F9;
    --navy: #1E3A8A;
    --navy-dark: #172554;
    --teal: #0F766E;
    --ink: #0F172A;
    --muted: #475569;
    --glass: rgba(255,255,255,0.74);
    --glass-border: rgba(255,255,255,0.92);
    --shadow: 0 16px 40px rgba(23,37,84,0.12);
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0;
    font-family: 'Cairo', system-ui, -apple-system, 'Segoe UI', Tahoma, sans-serif;
    background:
      radial-gradient(600px 600px at 95% -5%, rgba(30,58,138,0.22), transparent 60%),
      radial-gradient(420px 420px at 5% 30%, rgba(45,212,191,0.22), transparent 60%),
      radial-gradient(420px 420px at 92% 75%, rgba(129,140,248,0.20), transparent 60%),
      var(--canvas);
    color: var(--ink);
    min-height: 100vh;
  }}
  .wrap {{ max-width: 1440px; margin: 0 auto; padding: 28px 20px 64px; }}
  .hero {{
    background: linear-gradient(135deg, #1E3A8A, #172554);
    color: #fff;
    border-radius: 28px;
    padding: 28px 28px 24px;
    box-shadow: 0 20px 48px rgba(23,37,84,0.22);
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 20px;
  }}
  .hero h1 {{ margin: 0 0 6px; font-size: 28px; font-weight: 800; }}
  .hero p {{ margin: 0; color: #DBE4FF; font-size: 14px; }}
  .hero-meta {{ display: flex; flex-wrap: wrap; gap: 10px; margin-top: 14px; }}
  .meta-chip {{
    background: rgba(255,255,255,0.14);
    border: 1px solid rgba(255,255,255,0.28);
    border-radius: 999px;
    padding: 5px 12px;
    font-size: 12px;
    color: #fff;
  }}
  .print-btn {{
    background: #fff;
    color: var(--navy);
    border: 0;
    border-radius: 14px;
    padding: 12px 18px;
    font-family: inherit;
    font-size: 14px;
    font-weight: 700;
    cursor: pointer;
    box-shadow: 0 8px 20px rgba(0,0,0,0.15);
  }}
  .print-btn:hover {{ opacity: 0.94; }}
  .toolbar {{
    margin-top: 20px;
    background: var(--glass);
    backdrop-filter: blur(24px);
    -webkit-backdrop-filter: blur(24px);
    border: 1px solid var(--glass-border);
    border-radius: 24px;
    padding: 16px;
    box-shadow: var(--shadow);
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}
  .toolbar-row {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
    justify-content: space-between;
  }}
  .pills {{ display: flex; flex-wrap: wrap; gap: 8px; }}
  .pill {{
    border: 1px solid rgba(30,58,138,0.14);
    background: rgba(255,255,255,0.75);
    color: var(--muted);
    padding: 8px 14px;
    border-radius: 999px;
    font-family: inherit;
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    transition: all .18s ease;
  }}
  .pill.active {{
    background: var(--navy);
    color: #fff;
    border-color: var(--navy);
  }}
  .search-input {{
    min-width: 240px;
    flex: 1;
    max-width: 340px;
    height: 42px;
    padding: 0 14px;
    border-radius: 14px;
    border: 1px solid rgba(30,58,138,0.16);
    background: rgba(255,255,255,0.88);
    font-family: inherit;
    font-size: 14px;
    color: var(--ink);
  }}
  .grid {{
    margin-top: 22px;
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(290px, 1fr));
    gap: 20px;
  }}
  .card {{
    background: var(--glass);
    backdrop-filter: blur(24px);
    -webkit-backdrop-filter: blur(24px);
    border: 1px solid var(--glass-border);
    border-radius: 26px;
    padding: 14px;
    box-shadow: var(--shadow);
    display: flex;
    flex-direction: column;
    gap: 10px;
    break-inside: avoid;
  }}
  .card.hidden {{ display: none; }}
  .card-head {{
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 10px;
  }}
  .card-titles h3 {{ margin: 0; font-size: 15px; font-weight: 800; color: var(--ink); }}
  .card-titles .sub {{ font-size: 11.5px; color: var(--muted); }}
  .card-titles code {{ font-family: ui-monospace, monospace; font-size: 11px; }}
  .badge {{
    padding: 4px 10px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 700;
    white-space: nowrap;
  }}
  .badge-light {{ background: #E8EEFB; color: #1E3A8A; }}
  .badge-dark {{ background: #1E293B; color: #F8FAFC; }}
  .shot-btn {{
    all: unset;
    cursor: zoom-in;
    display: block;
    border-radius: 20px;
    overflow: hidden;
    border: 1px solid rgba(15,23,42,0.08);
    background: #0F172A;
  }}
  .shot-btn img {{
    display: block;
    width: 100%;
    height: auto;
    transition: transform .2s ease;
  }}
  .shot-btn:hover img {{ transform: scale(1.015); }}
  .card-foot {{
    display: flex;
    justify-content: space-between;
    font-size: 11px;
    color: var(--muted);
    padding: 0 4px;
  }}
  .lightbox {{
    position: fixed;
    inset: 0;
    background: rgba(15,23,42,0.88);
    backdrop-filter: blur(8px);
    display: none;
    align-items: center;
    justify-content: center;
    flex-direction: column;
    gap: 12px;
    padding: 20px;
    z-index: 999;
  }}
  .lightbox.open {{ display: flex; }}
  .lightbox img {{
    max-height: 82vh;
    max-width: 92vw;
    border-radius: 24px;
    box-shadow: 0 24px 60px rgba(0,0,0,0.45);
  }}
  .lb-bar {{
    color: #fff;
    display: flex;
    align-items: center;
    gap: 14px;
    font-size: 14px;
    font-weight: 700;
  }}
  .lb-btn {{
    background: rgba(255,255,255,0.16);
    border: 1px solid rgba(255,255,255,0.3);
    color: #fff;
    border-radius: 12px;
    padding: 8px 14px;
    font-family: inherit;
    font-weight: 700;
    cursor: pointer;
  }}
  @media print {{
    body {{ background: #fff; }}
    .toolbar, .print-btn, .lightbox {{ display: none !important; }}
    .grid {{ grid-template-columns: repeat(3, 1fr); gap: 14px; }}
    .card {{ box-shadow: none; border: 1px solid #cbd5e1; page-break-inside: avoid; }}
  }}
</style>
</head>
<body>
  <div class="wrap">
    <header class="hero">
      <div>
        <h1>NextStep AI — معرض واجهات Glass UI</h1>
        <p>لقطات شاشة محدثة تلقائياً عبر GitHub Actions لجميع شاشات التطبيق</p>
        <div class="hero-meta">
          <span class="meta-chip">إجمالي اللقطات: {len(items)}</span>
          <span class="meta-chip">عدد الشاشات: {unique_screens}</span>
          <span class="meta-chip">فاتح: {light_count} · داكن: {dark_count}</span>
          <span class="meta-chip">الفرع: {html.escape(branch)}</span>
          <span class="meta-chip">الالتزام: {html.escape(commit_sha)}</span>
          <span class="meta-chip">التوليد: {html.escape(generated_at)}</span>
        </div>
      </div>
      <button class="print-btn" type="button" onclick="window.print()">طباعة / حفظ كـ PDF</button>
    </header>

    <section class="toolbar">
      <div class="toolbar-row">
        <div class="pills">{''.join(group_buttons)}</div>
      </div>
      <div class="toolbar-row">
        <div class="pills">
          <button class="pill active" data-filter-theme="all" onclick="setTheme('all')">الوضعان ({len(items)})</button>
          <button class="pill" data-filter-theme="light" onclick="setTheme('light')">فاتح ({light_count})</button>
          <button class="pill" data-filter-theme="dark" onclick="setTheme('dark')">داكن ({dark_count})</button>
        </div>
        <input id="search" class="search-input" type="search" placeholder="ابحث باسم الشاشة..." oninput="applyFilters()" />
      </div>
    </section>

    <main id="grid" class="grid">
      {''.join(cards_html)}
    </main>
  </div>

  <div id="lightbox" class="lightbox" onclick="if (event.target === this) closeLightbox()">
    <div class="lb-bar">
      <button class="lb-btn" type="button" onclick="stepLightbox(-1)">السابق</button>
      <span id="lb-caption"></span>
      <button class="lb-btn" type="button" onclick="stepLightbox(1)">التالي</button>
      <button class="lb-btn" type="button" onclick="closeLightbox()">إغلاق</button>
    </div>
    <img id="lb-img" alt="" />
  </div>

<script>
  const MANIFEST = {json.dumps(manifest, ensure_ascii=False)};
  let activeGroup = 'all';
  let activeTheme = 'all';
  let currentIdx = -1;

  function setGroup(group) {{
    activeGroup = group;
    document.querySelectorAll('[data-filter-group]').forEach(b => {{
      b.classList.toggle('active', b.dataset.filterGroup === group);
    }});
    applyFilters();
  }}

  function setTheme(theme) {{
    activeTheme = theme;
    document.querySelectorAll('[data-filter-theme]').forEach(b => {{
      b.classList.toggle('active', b.dataset.filterTheme === theme);
    }});
    applyFilters();
  }}

  function applyFilters() {{
    const q = (document.getElementById('search').value || '').trim().toLowerCase();
    document.querySelectorAll('.card').forEach(card => {{
      const gOk = activeGroup === 'all' || card.dataset.group === activeGroup;
      const tOk = activeTheme === 'all' || card.dataset.theme === activeTheme;
      const qOk = !q || card.dataset.search.includes(q);
      card.classList.toggle('hidden', !(gOk && tOk && qOk));
    }});
  }}

  function visibleIndices() {{
    return Array.from(document.querySelectorAll('.card:not(.hidden)')).map(el => Number(el.dataset.idx));
  }}

  function openLightbox(idx) {{
    currentIdx = idx;
    const card = document.querySelector(`.card[data-idx="${{idx}}"]`);
    if (!card) return;
    const img = card.querySelector('img');
    const meta = MANIFEST[idx];
    document.getElementById('lb-img').src = img.src;
    document.getElementById('lb-caption').textContent = `${{meta.title}} — ${{meta.themeAr}} (${{meta.groupLabel}})`;
    document.getElementById('lightbox').classList.add('open');
  }}

  function closeLightbox() {{
    document.getElementById('lightbox').classList.remove('open');
  }}

  function stepLightbox(delta) {{
    const vis = visibleIndices();
    if (!vis.length) return;
    const pos = vis.indexOf(currentIdx);
    const next = vis[(pos + delta + vis.length) % vis.length];
    openLightbox(next);
  }}

  document.addEventListener('keydown', e => {{
    if (!document.getElementById('lightbox').classList.contains('open')) return;
    if (e.key === 'Escape') closeLightbox();
    if (e.key === 'ArrowRight') stepLightbox(-1);
    if (e.key === 'ArrowLeft') stepLightbox(1);
  }});
</script>
</body>
</html>
"""
    output_html.write_text(doc, encoding="utf-8")


def build_pdf(items: List[dict], output_pdf: Path) -> bool:
    """Create a multi-page PDF showcase using Pillow (2 screens per page)."""
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError:
        return False

    page_w, page_h = 1654, 2339  # A4 at 200 DPI
    margin = 70
    header_h = 100
    gap_x = 56
    gap_y = 64
    cols, rows = 2, 2
    per_page = cols * rows

    cell_w = (page_w - margin * 2 - gap_x * (cols - 1)) // cols
    cell_h = (page_h - margin * 2 - header_h - gap_y * (rows - 1)) // rows
    label_h = 54
    img_max_h = cell_h - label_h

    font_path_candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ]
    font_path = next((p for p in font_path_candidates if Path(p).exists()), None)
    title_font = ImageFont.truetype(font_path, 34) if font_path else ImageFont.load_default()
    label_font = ImageFont.truetype(font_path, 22) if font_path else ImageFont.load_default()

    pages: List[Image.Image] = []
    total_pages = (len(items) + per_page - 1) // per_page

    for page_idx in range(total_pages):
        page = Image.new("RGB", (page_w, page_h), (237, 241, 249))
        draw = ImageDraw.Draw(page)
        draw.rectangle([0, 0, page_w, header_h], fill=(30, 58, 138))
        draw.text(
            (margin, 30),
            f"NextStep AI — Glass UI Screenshots (Page {page_idx + 1}/{total_pages})",
            fill=(255, 255, 255),
            font=title_font,
        )

        chunk = items[page_idx * per_page : (page_idx + 1) * per_page]
        for slot, item in enumerate(chunk):
            r = slot // cols
            c = slot % cols
            x0 = margin + c * (cell_w + gap_x)
            y0 = header_h + margin // 2 + r * (cell_h + gap_y)

            label = f"{item['base']} [{item['theme']}]"
            draw.text((x0 + 8, y0 + 10), label, fill=(15, 23, 42), font=label_font)

            with Image.open(item["path"]) as shot:
                shot_rgb = shot.convert("RGB")
                shot_rgb.thumbnail((cell_w - 16, img_max_h - 12), Image.Resampling.LANCZOS)
                paste_x = x0 + (cell_w - shot_rgb.width) // 2
                paste_y = y0 + label_h
                draw.rounded_rectangle(
                    [
                        paste_x - 4,
                        paste_y - 4,
                        paste_x + shot_rgb.width + 4,
                        paste_y + shot_rgb.height + 4,
                    ],
                    radius=18,
                    fill=(255, 255, 255),
                    outline=(203, 213, 225),
                    width=2,
                )
                page.paste(shot_rgb, (paste_x, paste_y))

        pages.append(page)

    if pages:
        pages[0].save(
            output_pdf,
            "PDF",
            resolution=200.0,
            save_all=True,
            append_images=pages[1:],
        )
        return True
    return False


def build_summary_md(items: List[dict], output_md: Path, pdf_built: bool) -> None:
    lines = [
        "## Generated Glass UI Screenshots",
        "",
        f"- **Total screenshots:** `{len(items)}`",
        f"- **Interactive HTML gallery:** `ui-gallery.html` (single self-contained file)",
    ]
    if pdf_built:
        lines.append("- **Multi-page PDF bundle:** `ui-screenshots.pdf`")
    lines.append("")

    by_group: Dict[str, List[dict]] = {}
    for item in items:
        by_group.setdefault(item["group_label"], []).append(item)

    for group_label, group_items in by_group.items():
        lines.append(f"### {group_label} ({len(group_items)})")
        lines.append("")
        lines.append("| Screen | Theme | File | Size |")
        lines.append("| --- | --- | --- | ---: |")
        for item in group_items:
            kb = item["size_bytes"] / 1024.0
            lines.append(
                f"| {item['title_ar']} | {item['theme_ar']} | `{item['filename']}` | {kb:.0f} KB |"
            )
        lines.append("")

    output_md.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", default="test/screenshots/goldens")
    parser.add_argument("--output", default="build/ui_gallery")
    args = parser.parse_args()

    in_dir = Path(args.input)
    out_dir = Path(args.output)
    out_dir.mkdir(parents=True, exist_ok=True)

    pngs = sorted(in_dir.glob("*.png"))
    if not pngs:
        raise SystemExit(f"No PNG screenshots found in {in_dir}")

    items = [classify_png(p) for p in pngs]
    items.sort(key=lambda x: (x["group_order"], x["base"], 0 if x["theme"] == "light" else 1))

    branch = os.environ.get("GITHUB_REF_NAME", "local")
    commit_sha = os.environ.get("GITHUB_SHA", "local")[:7]
    generated_at = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")

    html_path = out_dir / "ui-gallery.html"
    pdf_path = out_dir / "ui-screenshots.pdf"
    md_path = out_dir / "SUMMARY.md"

    build_html(items, html_path, branch, commit_sha, generated_at)
    pdf_built = build_pdf(items, pdf_path)
    build_summary_md(items, md_path, pdf_built)

    print(f"Generated {html_path} ({html_path.stat().st_size / 1024:.0f} KB)")
    if pdf_built:
        print(f"Generated {pdf_path} ({pdf_path.stat().st_size / 1024:.0f} KB)")
    else:
        print("Pillow not installed; skipped PDF generation.")
    print(f"Generated {md_path} ({len(items)} screenshots)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
