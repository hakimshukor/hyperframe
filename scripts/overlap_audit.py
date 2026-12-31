#!/usr/bin/env python3
"""Headless overlap audit: seek the GSAP timeline in small steps and report
pairs of visible text elements whose boxes overlap.

Usage: python3 scripts/overlap_audit.py <project_dir> [step]
Reads <project_dir>/index.html, writes <project_dir>/_audit.html, runs Chrome
headless --dump-dom, prints MARKER lines back.
"""
import html
import os
import re
import subprocess
import sys

proj = os.path.abspath(sys.argv[1])
step = float(sys.argv[2]) if len(sys.argv) > 2 else 0.1
src = open(os.path.join(proj, "index.html"), encoding="utf-8").read()

inject = """
<script>
(function () {
  const tl = window.__timelines["main"];
  const total = window.__TIMING_TOTAL__ || (function(){ try { return JSON.parse(document.getElementById("root").getAttribute("data-duration")); } catch(e){ return 0; } })();
  const dur = parseFloat(document.getElementById("root").getAttribute("data-duration")) || 0;
  const TEXT = ".tw, .chip, .lab, .hl, .tag, #word5, #sub5, #decide, #hdrL, #hdrR, #endCta span, #endCaps, #endDis, #endSrc, #caption .w";
  const out = [];
  const op = (el) => { let o = 1, n = el; while (n && n.nodeType === 1) { const cs = getComputedStyle(n); o *= parseFloat(cs.opacity || "1"); if (cs.visibility === "hidden" || cs.display === "none") return 0; n = n.parentElement; } return o; };
  const name = (el) => el.id ? "#" + el.id : (el.className ? "." + String(el.className).trim().split(/\\s+/)[0] : el.tagName.toLowerCase());
  const hit = (a, b) => {
    const x = Math.max(0, Math.min(a.right, b.right) - Math.max(a.left, b.left));
    const y = Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top));
    if (x <= 0 || y <= 0) return 0;
    const amin = Math.min((a.right - a.left) * (a.bottom - a.top), (b.right - b.left) * (b.bottom - b.top));
    return amin > 0 ? (x * y) / amin : 0;
  };
  for (let t = 0; t <= dur + 0.001; t += STEP) {
    tl.seek(t);
    const els = [...document.querySelectorAll(TEXT)].filter(e => op(e) > 0.2);
    const rects = els.map(e => ({ e, r: e.getBoundingClientRect() })).filter(o => o.r.width > 2 && o.r.height > 2);
    for (let i = 0; i < rects.length; i++) {
      for (let j = i + 1; j < rects.length; j++) {
        if (rects[i].e.contains(rects[j].e) || rects[j].e.contains(rects[i].e)) continue;
        const f = hit(rects[i].r, rects[j].r);
        if (f > 0.18) out.push("OVL " + t.toFixed(2) + "s " + name(rects[i].e) + " x " + name(rects[j].e) + " " + f.toFixed(2));
      }
    }
  }
  const pre = document.createElement("pre");
  pre.id = "AUDIT";
  pre.textContent = "MARKER_START\\n" + out.join("\\n") + "\\nMARKER_END";
  document.body.appendChild(pre);
})();
</script>
""".replace("STEP", repr(step))

doc = src.replace("</body>", inject + "</body>")
audit_path = os.path.join(proj, "_audit.html")
open(audit_path, "w", encoding="utf-8").write(doc)

chrome = os.environ.get("CHROME_PATH", "/usr/bin/google-chrome")
res = subprocess.run([chrome, "--headless=new", "--disable-gpu", "--no-sandbox", "--allow-file-access-from-files",
                      "--virtual-time-budget=60000", "--dump-dom", "file://" + audit_path],
                     capture_output=True, text=True, timeout=300)
dom = res.stdout
m = re.search(r'<pre id="AUDIT">(.*?)</pre>', dom, re.S)
if not m:
    print("no marker; stderr tail:", res.stderr[-800:])
    sys.exit(1)
lines = [html.unescape(l).strip() for l in m.group(1).splitlines() if l.strip().startswith("OVL")]
# collapse consecutive identical pairs
seen, outp = {}, []
for l in lines:
    parts = l.split()
    if len(parts) < 5:
        continue
    key = " ".join(parts[2:])
    seen.setdefault(key, []).append(parts[1])
for key, times in seen.items():
    outp.append(f"{key}  @ {times[0]}..{times[-1]} ({len(times)})")
print("\n".join(outp) if outp else "NO OVERLAPS")
