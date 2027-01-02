#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""txt2html.py — pcrn 语法库（带标记 txt）→ 单文件 help.html

标记:
    :::chapter 一、 变量定义     章标题
    :::section 变量定义          小节标题
    :::code ... :::              代码块（内容原样）
    行内 :new:                   → <span class="new">NEW</span>

用法:
    python txt2html.py 语法库.txt help.html
"""
import sys
from version import (PCRN_VERSION, PCRN_EXPANSION,
                     PCRN_PRONUNCIATION)
import re
import html

# ---------- 标记正则 ----------
CHAPTER_RE = re.compile(r'^:::\s*chapter\s+(.+?)\s*$')
SECTION_RE = re.compile(r'^:::\s*section\s+(.+?)\s*$')
CODE_OPEN_RE = re.compile(r'^:::\s*code\s*$')
BLOCK_CLOSE_RE = re.compile(r'^:::\s*$')
SEP_RE = re.compile(r'^={10,}\s*$')
ITEM_RE = re.compile(r'^\s*(?:[-*]\s+|\d+\.\s+)(.+)$')
NEW_INLINE_RE = re.compile(r':new:')


def esc(s: str) -> str:
    return html.escape(s, quote=False)


def mark_new(text: str) -> str:
    """把 :new: 转成 NEW 标签，其余转义。"""
    parts = NEW_INLINE_RE.split(text)
    return '<span class="new">NEW</span>'.join(esc(p) for p in parts)


def parse(txt: str):
    lines = txt.splitlines()
    n = len(lines)
    i = 0
    blocks = []

    # ---- banner: 第一个 :::chapter 之前 ----
    banner = []
    while i < n and not CHAPTER_RE.match(lines[i].strip()):
        banner.append(lines[i])
        i += 1
    blocks.append(('banner', '\n'.join(banner).strip()))

    # ---- 主体：状态机 ----
    while i < n:
        raw = lines[i]
        s = raw.strip()

        if s == '' or SEP_RE.match(s):
            i += 1
            continue

        m = CHAPTER_RE.match(s)
        if m:
            blocks.append(('chapter', m.group(1).strip()))
            i += 1
            continue

        m = SECTION_RE.match(s)
        if m:
            blocks.append(('section', m.group(1).strip()))
            i += 1
            continue

        if CODE_OPEN_RE.match(s):
            code = []
            i += 1
            while i < n and not BLOCK_CLOSE_RE.match(lines[i].strip()):
                code.append(lines[i].rstrip())
                i += 1
            if i < n:          # 吃掉关闭 :::
                i += 1
            blocks.append(('code', '\n'.join(code)))
            continue

        # 列表项：连续的列表行合并成一个 list 块
        if ITEM_RE.match(raw):
            items = []
            while i < n:
                cur = lines[i]
                mm = ITEM_RE.match(cur)
                if not mm:
                    break
                # 计算缩进层级（每 4 空格一级，或 tab=4）
                lead = cur[:len(cur) - len(cur.lstrip())]
                level = len(lead.expandtabs(4)) // 4
                items.append((level, mm.group(1).strip()))
                i += 1
            blocks.append(('list', items))
            continue

        # 普通段落：连续非空、非标记行合并
        para = []
        while i < n:
            cur = lines[i]
            cs = cur.strip()
            if cs == '' or SEP_RE.match(cs):
                break
            if (CHAPTER_RE.match(cs) or SECTION_RE.match(cs)
                    or CODE_OPEN_RE.match(cs) or BLOCK_CLOSE_RE.match(cs)):
                break
            if ITEM_RE.match(cur):
                break
            para.append(cs)
            i += 1
        if para:
            blocks.append(('para', ' '.join(para)))

    return blocks


def render(blocks, version=PCRN_VERSION):
    # 收集章标题做侧边栏
    chapters = [t for typ, t in blocks if typ == 'chapter']

    body = []
    ch_idx = 0
    for typ, payload in blocks:
        if typ == 'banner':
            body.append(
                '<header class="hero">'
                f'<h1>PCRN {version}</h1>'
                f'<p class="tagline">PCRN — {PCRN_EXPANSION}</p>'
                f'<p class="sub">读音 {PCRN_PRONUNCIATION} · 完整语法库</p>'
                '</header>'
            )
        elif typ == 'chapter':
            ch_idx += 1
            body.append(f'<h2 id="ch{ch_idx}">{esc(payload)}</h2>')
        elif typ == 'section':
            body.append(f'<h3>{mark_new(payload)}</h3>')
        elif typ == 'code':
            body.append(f'<pre><code>{esc(payload)}</code></pre>')
        elif typ == 'list':
            body.append('<ul class="list">')
            for level, text in payload:
                pad = level * 18
                body.append(
                    f'<li style="margin-left:{pad}px">{mark_new(text)}</li>'
                )
            body.append('</ul>')
        elif typ == 'para':
            body.append(f'<p>{mark_new(payload)}</p>')

    nav = '\n'.join(
        f'<a href="#ch{i+1}">{esc(t)}</a>'
        for i, t in enumerate(chapters)
    )

    return f'''<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PCRN {version} 语法库</title>
<style>
:root {{
  --bg:#fff; --fg:#1a1a1a; --muted:#6b7280; --border:#e5e7eb;
  --accent:#2563eb; --code-bg:#f6f8fa; --new-bg:#fef3c7; --new-fg:#92400e;
}}
* {{ box-sizing:border-box; }}
body {{
  margin:0; font-family:-apple-system,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif;
  color:var(--fg); background:var(--bg); line-height:1.65; font-size:15px;
}}
.hero {{
  padding:36px 32px 24px; border-bottom:1px solid var(--border);
  background:linear-gradient(135deg,#f8fafc,#eef2ff);
}}
.hero h1 {{ margin:0; font-size:28px; }}
.hero .tagline {{ margin:6px 0 0; color:var(--muted); }}
.hero .sub {{ margin:2px 0 0; font-size:13px; color:var(--muted); }}
.layout {{ display:flex; max-width:1400px; margin:0 auto; }}
nav.sidebar {{
  width:240px; flex:none; padding:18px 10px; position:sticky; top:0;
  align-self:flex-start; max-height:100vh; overflow-y:auto;
  border-right:1px solid var(--border);
}}
nav.sidebar a {{
  display:block; padding:4px 8px; color:var(--fg); text-decoration:none;
  font-size:13px; border-radius:4px; white-space:nowrap;
  overflow:hidden; text-overflow:ellipsis;
}}
nav.sidebar a:hover {{ background:var(--code-bg); color:var(--accent); }}
main {{ flex:1; padding:20px 32px 80px; min-width:0; }}
.topbar {{
  position:sticky; top:0; background:rgba(255,255,255,.92);
  backdrop-filter:blur(6px); padding:10px 0; z-index:10;
  border-bottom:1px solid var(--border); margin-bottom:14px;
}}
#search {{
  width:100%; padding:8px 12px; font-size:14px; border:1px solid var(--border);
  border-radius:6px; outline:none;
}}
#search:focus {{ border-color:var(--accent); }}
h2 {{
  margin:36px 0 10px; padding-top:14px; border-top:2px solid var(--border);
  font-size:21px; scroll-margin-top:60px;
}}
h2:first-of-type {{ border-top:none; margin-top:8px; }}
h3 {{ margin:20px 0 8px; font-size:16px; color:#111827; }}
pre {{
  background:var(--code-bg); border:1px solid var(--border); border-radius:6px;
  padding:12px 14px; overflow-x:auto; font-size:13px; line-height:1.55;
  font-family:"Cascadia Code","Consolas","SFMono-Regular",monospace;
}}
p {{ margin:8px 0; }}
ul.list {{ margin:6px 0; padding-left:20px; }}
ul.list li {{ margin:2px 0; font-size:14px; }}
.new {{
  background:var(--new-bg); color:var(--new-fg); font-size:11px; font-weight:600;
  padding:1px 6px; border-radius:4px; margin-left:4px; vertical-align:middle;
}}
.hidden {{ display:none !important; }}
footer {{
  margin-top:60px; padding-top:16px; border-top:1px solid var(--border);
  color:var(--muted); font-size:12px;
}}
@media (max-width:860px) {{
  nav.sidebar {{ display:none; }}
  main {{ padding:16px; }}
}}
</style>
</head>
<body>
<div class="layout">
<nav class="sidebar">
{nav}
</nav>
<main>
<div class="topbar">
  <input id="search" type="search" placeholder="搜索章节 / 小节 / 关键字…">
</div>
{''.join(body)}
<footer>PCRN {version} · 完整语法库 · 由 语法库.txt 自动生成</footer>
</main>
</div>
<script>
(function () {{
  var input = document.getElementById('search');
  var main = document.querySelector('main');
  input.addEventListener('input', function () {{
    var q = this.value.trim().toLowerCase();
    var nodes = main.querySelectorAll('h2, h3, pre, ul.list, p');
    if (!q) {{
      nodes.forEach(function (n) {{ n.classList.remove('hidden'); }});
      return;
    }}
    nodes.forEach(function (n) {{
      n.classList.toggle('hidden', n.textContent.toLowerCase().indexOf(q) === -1);
    }});
  }});
}})();
</script>
</body>
</html>'''


def main():
    if len(sys.argv) < 3:
        print('用法: python txt2html.py 语法库.txt help.html')
        sys.exit(1)
    src, dst = sys.argv[1], sys.argv[2]
    with open(src, 'r', encoding='utf-8') as f:
        txt = f.read()
    blocks = parse(txt)
    out = render(blocks)
    with open(dst, 'w', encoding='utf-8') as f:
        f.write(out)
    n_ch = sum(1 for t, _ in blocks if t == 'chapter')
    n_sec = sum(1 for t, _ in blocks if t == 'section')
    n_code = sum(1 for t, _ in blocks if t == 'code')
    print(f'已生成 {dst}：{n_ch} 章 / {n_sec} 节 / {n_code} 代码块')


if __name__ == '__main__':
    main()
