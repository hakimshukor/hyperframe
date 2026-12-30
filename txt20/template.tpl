<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=1080, height=1920" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      @font-face {
        font-family: 'Archivo';
        src: url('fonts/Archivo.ttf') format('truetype');
        font-weight: 100 900;
        font-stretch: 62% 125%;
        font-display: block;
      }
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body { width: 1080px; height: 1920px; overflow: hidden; background: #0E0E0E; font-family: "Archivo", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; color: #F7F7F2; background: #0E0E0E; }
      #bg { position: absolute; inset: 0; z-index: 1;
        background: radial-gradient(1100px 700px at 50% 22%, rgba(215,255,0,0.10), rgba(215,255,0,0) 70%); }

      #hd { position: absolute; top: 46px; left: 36px; right: 36px; display: flex; justify-content: space-between; align-items: baseline; z-index: 12; font-weight: 900; }
      #hdL { font-size: 30px; letter-spacing: 0.02em; }
      #hdL b { color: #D7FF00; }
      #hdR { font-size: 22px; letter-spacing: 0.2em; color: rgba(247,247,242,0.6); }

      #win { position: absolute; left: 32px; top: 112px; width: 1016px; height: 880px; border: 2px solid rgba(215,255,0,0.38); border-radius: 26px; background: #141414; overflow: hidden; z-index: 10; opacity: 0; }
      #winTop { position: absolute; left: 0; right: 0; top: 0; height: 66px; display: flex; align-items: center; padding: 0 26px; z-index: 5; }
      .dot { width: 14px; height: 14px; border-radius: 50%; background: rgba(247,247,242,0.18); margin-right: 9px; }
      #pill { position: absolute; left: 50%; transform: translateX(-50%); font-size: 21px; font-weight: 900; letter-spacing: 0.14em; color: #111111; background: #D7FF00; padding: 7px 16px 8px; border-radius: 999px; white-space: nowrap; }
      #counter { position: absolute; right: 26px; font-size: 21px; font-weight: 800; letter-spacing: 0.08em; color: rgba(247,247,242,0.66); }
      #stage { position: absolute; left: 0; right: 0; top: 66px; bottom: 10px; z-index: 2; }
      #winBar { position: absolute; left: 0; right: 0; bottom: 0; height: 8px; background: rgba(215,255,0,0.12); z-index: 6; }
      #winBarFill { position: absolute; inset: 0; background: #D7FF00; transform-origin: left center; }

      /* effect base */
      .fx { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; opacity: 0; }
      .fxin { position: relative; display: flex; flex-direction: column; align-items: center; justify-content: center; width: 100%; padding: 0 40px; }
      .big { font-size: 112px; font-weight: 900; letter-spacing: -0.02em; line-height: 1.04; color: #F7F7F2; text-align: center; }
      .caps { letter-spacing: 0.16em; text-transform: uppercase; }
      .accent { color: #D7FF00; }
      .ch { display: inline-block; }
      .mono { font-variant-numeric: tabular-nums; font-feature-settings: "tnum"; }

      /* list */
      #list { position: absolute; left: 32px; top: 1024px; width: 1016px; height: 700px; z-index: 12;
        column-count: 2; column-gap: 22px; }
      .li { font-size: 26px; font-weight: 800; letter-spacing: 0.04em; line-height: 54px; color: rgba(247,247,242,0.42); display: flex; gap: 10px; white-space: nowrap; }
      .li .n { color: rgba(215,255,0,0.5); width: 40px; }
      .li.on { color: #D7FF00; }
      .li.on .n { color: #D7FF00; }

      /* title */
      #titleCard { position: absolute; inset: 0; z-index: 30; background: #0E0E0E; display: flex; flex-direction: column; align-items: center; justify-content: center; }
      #tNum { font-size: 420px; font-weight: 900; letter-spacing: -0.05em; line-height: 0.86; color: #D7FF00; }
      #tTxt { margin-top: 20px; font-size: 66px; font-weight: 900; letter-spacing: -0.01em; }
      #tSub { margin-top: 22px; font-size: 24px; font-weight: 800; letter-spacing: 0.24em; color: rgba(247,247,242,0.62); }

      /* recap */
      #recap { position: absolute; left: 32px; top: 112px; width: 1016px; height: 1740px; z-index: 20; display: none; }
      #recapGrid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
      .rc { background: #141414; border: 1.5px solid rgba(215,255,0,0.26); border-radius: 16px; height: 300px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 16px; padding: 10px; }
      .rc .w { font-size: 30px; font-weight: 900; letter-spacing: -0.01em; text-align: center; line-height: 1.05; }
      .rc .l { font-size: 15px; font-weight: 800; letter-spacing: 0.12em; color: rgba(215,255,0,0.8); text-transform: uppercase; }

      /* end card */
      #end { position: absolute; inset: 0; z-index: 28; background: #111111; opacity: 0; padding: 300px 72px 0; }
      #endCta { font-size: 96px; font-weight: 900; color: #D7FF00; letter-spacing: -0.03em; line-height: 1.0; }
      #endCaps { margin-top: 36px; font-size: 29px; font-weight: 900; letter-spacing: 0.2em; color: #FFFFFF; }
      #endRule { margin-top: 46px; width: 100%; height: 4px; background: #D7FF00; transform-origin: left center; }
      #endNote { margin-top: 32px; font-size: 27px; font-weight: 600; line-height: 1.4; color: rgba(255,255,255,0.8); }

      #foot { position: absolute; left: 36px; bottom: 56px; font-size: 20px; font-weight: 800; letter-spacing: 0.14em; color: rgba(247,247,242,0.34); z-index: 12; }
      #grain { position: absolute; inset: 0; z-index: 40; pointer-events: none; opacity: 0.05; mix-blend-mode: multiply;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
        background-size: 240px 240px; }
    </style>
  </head>
  <body>
    <div data-composition-id="main" data-start="0" data-duration="0.00" data-width="1080" data-height="1920" id="root">
      <div id="bg"></div>
      <div id="hd">
        <div id="hdL"><b>20</b> TEXT ANIMATIONS</div>
        <div id="hdR">TEKS ANIMASI</div>
      </div>

      <div id="win">
        <div id="winTop">
          <span class="dot"></span><span class="dot"></span><span class="dot"></span>
          <div id="pill">HAKIM STUDIO</div>
          <div id="counter">00 / 20</div>
        </div>
        <div id="stage"></div>
        <div id="winBar"><div id="winBarFill"></div></div>
      </div>

      <div id="list"></div>

      <div id="recap"><div id="recapGrid"></div></div>

      <div id="end">
        <div id="endCta">Jangan lupa<br>like, comment,<br>share dan follow.</div>
        <div id="endCaps">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endRule"></div>
        <div id="endNote">20 text animation — dibina dalam Hyperframes (GSAP). Warna: #D7FF00 · #F7F7F2 · #111111</div>
      </div>

      <div id="titleCard">
        <div id="tNum">20</div>
        <div id="tTxt">TEXT ANIMATIONS</div>
        <div id="tSub">TEKS ANIMASI · 30 DETIK</div>
      </div>

      <div id="foot">20 TEXT ANIMATIONS · HYPERFRAMES + GSAP · #D7FF00</div>
      <div id="grain"></div>
      <!--AUDIO-->
    </div>

    <script>
      (function () {
        const T = /*__TIMING__*/null;
        const q = (s) => document.querySelector(s);
        const el = (tag, cls, html) => { const n = document.createElement(tag); if (cls) n.className = cls; if (html !== undefined) n.innerHTML = html; return n; };
        const stage = q("#stage");
        const list = q("#list");
        const recapGrid = q("#recapGrid");
        const pill = q("#pill");
        const counter = q("#counter");

        const FX = [
          { label: "Typewriter", word: "Kira dulu." },
          { label: "Fade Up", word: "Tenang." },
          { label: "Blur In", word: "Fokus" },
          { label: "Tracking Expand", word: "SEDIKIT" },
          { label: "Marker Highlight", word: "Simpanan" },
          { label: "Word Stagger", word: "Mula awal." },
          { label: "Number Count-up", word: "9,821", sub: "PENGGUNA" },
          { label: "Scramble Decode", word: "JIMAT" },
          { label: "RGB Glitch", word: "GLITCH" },
          { label: "Letter Flip", word: "FLIP" },
          { label: "Sine Wave", word: "WAVE" },
          { label: "Split Reveal", word: "SPLIT" },
          { label: "3D Extrude", word: "DEPTH" },
          { label: "Liquid Fill", word: "FILL" },
          { label: "Decode Marker", word: "CODE" },
          { label: "Blur Bounce", word: "Bounce" },
          { label: "Zoom Shake", word: "BOOM" },
          { label: "Strike Rotate", word: "Launch" },
          { label: "Rise Squiggle", word: "Create" },
          { label: "Outline Extrude", word: "LEVEL UP" },
        ];
        const N = FX.length;

        // list rows
        FX.forEach((f, i) => {
          const row = el("div", "li", `<span class="n">${String(i + 1).padStart(2, "0")}</span><span>${f.label}</span>`);
          row.id = "li" + i;
          list.appendChild(row);
        });

        // recap tiles
        FX.forEach((f) => {
          const c = el("div", "rc", `<div class="w">${f.word}</div><div class="l">${f.label}</div>`);
          recapGrid.appendChild(c);
        });

        const tl = gsap.timeline({ paused: true });
        const t0s = (i) => T.title + i * T.fx;   // effect start
        const t1s = (i) => t0s(i) + T.fx;        // effect end

        // progress bar across whole film
        tl.fromTo("#winBarFill", { scaleX: 0 }, { scaleX: 1, duration: T.title + N * T.fx, ease: "none" }, 0);

        // ---------- title card ----------
        tl.fromTo("#tNum", { scale: 0.7, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.5, ease: "back.out(1.6)", immediateRender: false }, 0.05);
        tl.fromTo("#tTxt", { y: 30, opacity: 0 }, { y: 0, opacity: 1, duration: 0.4, ease: "power2.out", immediateRender: false }, 0.3);
        tl.fromTo("#tSub", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, 0.6);
        tl.set("#titleCard", { opacity: 0 }, T.title - 0.22);
        tl.to("#win", { opacity: 1, duration: 0.3 }, T.title - 0.18);
        tl.fromTo("#list", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, T.title - 0.14);

        // ---------- helpers ----------
        function mkFx() { const w = el("div", "fx"); stage.appendChild(w); return w; }
        function chars(text, parent) {
          const arr = [];
          [...text].forEach((c) => {
            const s = el("span", "ch", c === " " ? "&nbsp;" : c);
            parent.appendChild(s); arr.push(s);
          });
          return arr;
        }
        function setHead(i) {
          tl.set(pill, { textContent: FX[i].label }, t0s(i));
          tl.set(counter, { textContent: String(i + 1).padStart(2, "0") + " / 20" }, t0s(i));
          if (i > 0) tl.set("#li" + (i - 1), { className: "li" }, t0s(i));
          tl.set("#li" + i, { className: "li on" }, t0s(i));
        }

        let seed = 7;
        const rnd = () => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed / 0x7fffffff; };
        const GLYPHS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ#%&@$";

        FX.forEach((f, i) => {
          const t = t0s(i);
          const w = mkFx();
          const box = el("div", "fxin");
          w.appendChild(box);
          setHead(i);
          tl.set(w, { opacity: 1 }, t);
          tl.set(w, { opacity: 0 }, t1s(i) - 0.06);

          const addWord = (cls) => { const b = el("div", "big " + (cls || ""), f.word); box.appendChild(b); return b; };

          // 01 Typewriter
          if (f.label === "Typewriter") {
            const row = el("div"); row.style.display = "flex"; row.style.alignItems = "center"; row.style.gap = "10px"; box.appendChild(row);
            const wrap = el("div", "big"); row.appendChild(wrap);
            const cs = chars(f.word, wrap);
            cs.forEach((c) => gsap.set(c, { opacity: 0 }));
            tl.to(cs, { opacity: 1, duration: 0.01, stagger: 0.055 }, t + 0.08);
            const cur = el("div"); cur.style.cssText = "width:12px;height:118px;background:#D7FF00;border-radius:2px;"; row.appendChild(cur);
            tl.to(cur, { opacity: 0, duration: 0.16, yoyo: true, repeat: 5, ease: "steps(1)" }, t + 0.08);
          }
          // 02 Fade Up
          else if (f.label === "Fade Up") {
            const b = addWord("");
            tl.fromTo(b, { y: 70, opacity: 0 }, { y: 0, opacity: 1, duration: 0.45, ease: "power3.out", immediateRender: false }, t + 0.08);
            const line = el("div"); line.style.cssText = "margin-top:26px;width:420px;height:8px;background:#D7FF00;transform-origin:center;"; box.appendChild(line);
            tl.fromTo(line, { scaleX: 0 }, { scaleX: 1, duration: 0.4, ease: "power2.out", immediateRender: false }, t + 0.42);
          }
          // 03 Blur In
          else if (f.label === "Blur In") {
            const b = addWord("");
            tl.fromTo(b, { filter: "blur(26px)", opacity: 0, scale: 1.08 }, { filter: "blur(0px)", opacity: 1, scale: 1, duration: 0.55, ease: "power2.out", immediateRender: false }, t + 0.08);
            const br = el("div"); br.style.cssText = "position:absolute;inset:96px 56px;pointer-events:none;";
            br.innerHTML = '<div style="position:absolute;left:0;top:0;width:52px;height:52px;border-left:4px solid #D7FF00;border-top:4px solid #D7FF00"></div><div style="position:absolute;right:0;top:0;width:52px;height:52px;border-right:4px solid #D7FF00;border-top:4px solid #D7FF00"></div><div style="position:absolute;left:0;bottom:0;width:52px;height:52px;border-left:4px solid #D7FF00;border-bottom:4px solid #D7FF00"></div><div style="position:absolute;right:0;bottom:0;width:52px;height:52px;border-right:4px solid #D7FF00;border-bottom:4px solid #D7FF00"></div>';
            box.appendChild(br);
            tl.fromTo(br, { opacity: 0 }, { opacity: 1, duration: 0.25, immediateRender: false }, t + 0.5);
          }
          // 04 Tracking Expand (per-char x spread — never animate letterSpacing)
          else if (f.label === "Tracking Expand") {
            const wrap = el("div", "big caps"); wrap.style.display = "flex"; wrap.style.justifyContent = "center"; box.appendChild(wrap);
            const cs = chars(f.word, wrap);
            const mid = (cs.length - 1) / 2;
            cs.forEach((c, idx) => {
              tl.fromTo(c, { x: 0 }, { x: (idx - mid) * 32, duration: 0.55, ease: "power2.out", immediateRender: false }, t + 0.08);
            });
            tl.fromTo(wrap, { opacity: 0 }, { opacity: 1, duration: 0.2, immediateRender: false }, t + 0.06);
            const line = el("div"); line.style.cssText = "margin-top:22px;width:540px;height:8px;background:#D7FF00;"; box.appendChild(line);
            tl.fromTo(line, { scaleX: 0 }, { scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }, t + 0.42);
          }
          // 05 Marker Highlight
          else if (f.label === "Marker Highlight") {
            const holder = el("div"); holder.style.cssText = "position:relative;display:inline-block;"; box.appendChild(holder);
            const bar = el("div"); bar.style.cssText = "position:absolute;left:-26px;right:-26px;top:8%;bottom:8%;background:#D7FF00;transform-origin:left center;z-index:0;";
            holder.appendChild(bar);
            const b = el("div", "big"); b.style.cssText = "position:relative;z-index:1;color:#111111;"; b.textContent = f.word; holder.appendChild(b);
            tl.fromTo(b, { opacity: 0 }, { opacity: 1, duration: 0.18, immediateRender: false }, t + 0.05);
            tl.fromTo(bar, { scaleX: 0 }, { scaleX: 1, duration: 0.42, ease: "power2.inOut", immediateRender: false }, t + 0.28);
          }
          // 06 Word Stagger
          else if (f.label === "Word Stagger") {
            const row = el("div"); row.style.cssText = "display:flex;gap:26px;flex-wrap:nowrap;"; box.appendChild(row);
            const words = f.word.split(" ");
            const ws = words.map((wd, i) => {
              const s = el("span", "big" + (i === words.length - 1 ? " accent" : ""), wd + (i === words.length - 1 ? "" : ""));
              row.appendChild(s); return s;
            });
            tl.fromTo(ws, { y: 42, opacity: 0 }, { y: 0, opacity: 1, duration: 0.34, ease: "power2.out", stagger: 0.16, immediateRender: false }, t + 0.1);
          }
          // 07 Number Count-up
          else if (f.label === "Number Count-up") {
            const b = el("div", "big mono", "0"); box.appendChild(b);
            const sub = el("div", "caps"); sub.style.cssText = "margin-top:18px;font-size:34px;font-weight:900;letter-spacing:0.22em;color:rgba(247,247,242,0.62);";
            sub.textContent = f.sub; box.appendChild(sub);
            const obj = { v: 0 };
            tl.fromTo(b, { opacity: 0 }, { opacity: 1, duration: 0.15, immediateRender: false }, t + 0.05);
            tl.to(obj, { v: 9821, duration: 0.85, ease: "power2.out", onUpdate: function () { b.textContent = Math.round(obj.v).toLocaleString("en-US"); } }, t + 0.1);
            tl.fromTo(sub, { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.3, immediateRender: false }, t + 0.55);
          }
          // 08 Scramble Decode
          else if (f.label === "Scramble Decode") {
            const wrap = el("div", "big caps"); wrap.style.display = "flex"; box.appendChild(wrap);
            const cs = [...f.word].map((c) => { const s = el("span", "ch", c); s.style.width = "0.72em"; s.style.textAlign = "center"; wrap.appendChild(s); return s; });
            const obj = { p: 0 };
            const solve = () => {
              const p = obj.p;
              cs.forEach((s, idx) => {
                const th = (idx + 1) / cs.length;
                if (p >= th) s.textContent = f.word[idx];
                else s.textContent = GLYPHS[Math.floor(rnd() * GLYPHS.length)];
              });
            };
            tl.to(obj, { p: 1, duration: 0.85, ease: "none", onUpdate: solve }, t + 0.12);
            tl.set(wrap, { opacity: 1 }, t);
          }
          // 09 RGB Glitch
          else if (f.label === "RGB Glitch") {
            const holder = el("div"); holder.style.cssText = "position:relative;line-height:1;"; box.appendChild(holder);
            const base = el("div", "big caps"); base.style.position = "relative"; base.textContent = f.word; holder.appendChild(base);
            const red = el("div", "big caps", f.word); red.style.cssText += "position:absolute;left:0;top:0;color:#FF2E63;mix-blend-mode:screen;opacity:0.85;"; holder.appendChild(red);
            const cy = el("div", "big caps", f.word); cy.style.cssText += "position:absolute;left:0;top:0;color:#00E5FF;mix-blend-mode:screen;opacity:0.85;"; holder.appendChild(cy);
            tl.fromTo(base, { opacity: 0 }, { opacity: 1, duration: 0.12, immediateRender: false }, t + 0.05);
            tl.fromTo([red, cy], { opacity: 0 }, { opacity: 0.85, duration: 0.1, immediateRender: false }, t + 0.18);
            tl.to(red, { x: -18, duration: 0.05, repeat: 7, yoyo: true, ease: "steps(1)" }, t + 0.3);
            tl.to(cy, { x: 16, duration: 0.05, repeat: 7, yoyo: true, ease: "steps(1)" }, t + 0.3);
            tl.to(base, { clipPath: "inset(18% 0 42% 0)", duration: 0.06, repeat: 3, yoyo: true, ease: "steps(1)" }, t + 0.34);
            tl.to(holder, { skewX: 8, duration: 0.06, yoyo: true, repeat: 1, ease: "steps(1)" }, t + 0.62);
          }
          // 10 Letter Flip
          else if (f.label === "Letter Flip") {
            const wrap = el("div", "big caps"); wrap.style.display = "flex"; box.appendChild(wrap);
            const cs = chars(f.word, wrap);
            tl.fromTo(cs, { rotationY: 92, opacity: 0, transformPerspective: 700 }, { rotationY: 0, opacity: 1, duration: 0.4, stagger: 0.075, ease: "power2.out", immediateRender: false }, t + 0.1);
          }
          // 11 Sine Wave
          else if (f.label === "Sine Wave") {
            const wrap = el("div", "big caps"); wrap.style.display = "flex"; box.appendChild(wrap);
            const cs = chars(f.word, wrap);
            cs.forEach((c, idx) => gsap.set(c, { y: Math.sin(idx * 0.9) * 14 }));
            tl.to(cs, { y: "-=20", duration: 0.24, yoyo: true, repeat: 4, ease: "sine.inOut", stagger: 0.06 }, t + 0.12);
            tl.to(cs, { rotate: (i2) => (i2 % 2 ? 5 : -5), duration: 0.24, yoyo: true, repeat: 4, ease: "sine.inOut", stagger: 0.06 }, t + 0.12);
          }
          // 12 Split Reveal — A splits horizontally to reveal DIFFERENT word B
          else if (f.label === "Split Reveal") {
            const BWORD = "REVEAL";
            const holder = el("div"); holder.style.cssText = "position:relative;width:100%;height:170px;"; box.appendChild(holder);
            const layer = (txt, extra) => {
              const d = el("div", "big caps", txt);
              d.style.cssText = "position:absolute;inset:0;display:flex;align-items:center;justify-content:center;" + (extra || "");
              holder.appendChild(d); return d;
            };
            const under = layer(BWORD, "color:#D7FF00;");
            const top = layer(f.word, "clip-path:inset(0 0 50% 0);color:#F7F7F2;");
            const bot = layer(f.word, "clip-path:inset(50% 0 0 0);color:#F7F7F2;");
            tl.set(under, { opacity: 0 }, t);
            tl.set([top, bot], { opacity: 1 }, t + 0.04);
            tl.fromTo(under, { opacity: 0, scale: 0.94 }, { opacity: 1, scale: 1, duration: 0.3, ease: "power2.out", immediateRender: false }, t + 0.34);
            tl.to(top, { y: -50, duration: 0.42, ease: "power3.out" }, t + 0.3);
            tl.to(bot, { y: 50, duration: 0.42, ease: "power3.out" }, t + 0.3);
          }
          // 13 3D Extrude
          else if (f.label === "3D Extrude") {
            const holder = el("div"); holder.style.position = "relative"; box.appendChild(holder);
            const b = el("div", "big caps"); b.style.position = "relative"; b.textContent = f.word;
            let sh = []; for (let k = 1; k <= 18; k++) sh.push(`${k}px ${k}px 0 #4C5A00`);
            b.style.textShadow = sh.join(",");
            holder.appendChild(b);
            gsap.set(holder, { transformPerspective: 900, rotationX: 6, rotationY: -28 });
            tl.fromTo(holder, { opacity: 0, y: 30, rotationY: -30 }, { opacity: 1, y: 0, rotationY: -14, duration: 0.6, ease: "power2.out", immediateRender: false }, t + 0.08);
          }
          // 14 Liquid Fill
          else if (f.label === "Liquid Fill") {
            const holder = el("div"); holder.style.position = "relative"; box.appendChild(holder);
            const outl = el("div", "big caps"); outl.style.cssText = "-webkit-text-stroke:3px #D7FF00;color:transparent;"; outl.textContent = f.word; holder.appendChild(outl);
            const clip = el("div"); clip.style.cssText = "position:absolute;left:0;top:0;width:100%;height:100%;overflow:hidden;display:flex;align-items:center;justify-content:center;"; holder.appendChild(clip);
            const fill = el("div", "big caps"); fill.style.cssText = "color:#D7FF00;"; fill.textContent = f.word; clip.appendChild(fill);
            tl.set(clip, { clipPath: "inset(100% 0 0 0)" }, t);
            tl.to(clip, { clipPath: "inset(0% 0 0 0)", duration: 0.9, ease: "power1.inOut" }, t + 0.2);
          }
          // 15 Decode Marker
          else if (f.label === "Decode Marker") {
            const holder = el("div"); holder.style.position = "relative"; box.appendChild(holder);
            const wrap = el("div", "big caps"); wrap.style.display = "flex"; holder.appendChild(wrap);
            const cs = chars(f.word, wrap);
            cs.forEach((c) => gsap.set(c, { opacity: 0 }));
            const marker = el("div"); marker.style.cssText = "position:absolute;top:-8px;width:44px;height:136px;background:#D7FF00;opacity:0.92;";
            holder.appendChild(marker);
            tl.set(marker, { x: -50, opacity: 1 }, t + 0.05);
            tl.to(marker, { x: 420, duration: 0.95, ease: "none" }, t + 0.08);
            tl.to(cs, { opacity: 1, duration: 0.01, stagger: 0.095 }, t + 0.12);
            tl.to(marker, { opacity: 0, duration: 0.1 }, t + 1.06);
          }
          // 16 Blur Bounce
          else if (f.label === "Blur Bounce") {
            const b = addWord("");
            tl.fromTo(b, { scale: 0.55, filter: "blur(18px)", opacity: 0 }, { scale: 1, filter: "blur(0px)", opacity: 1, duration: 0.65, ease: "back.out(2.2)", immediateRender: false }, t + 0.08);
          }
          // 17 Zoom Shake
          else if (f.label === "Zoom Shake") {
            const b = addWord("caps");
            tl.fromTo(b, { scale: 1, opacity: 0 }, { opacity: 1, duration: 0.1, immediateRender: false }, t + 0.05);
            tl.to(b, { scale: 1.16, duration: 0.36, ease: "power3.out" }, t + 0.1);
            tl.to(b, { x: 10, duration: 0.04, repeat: 7, yoyo: true, ease: "steps(1)" }, t + 0.42);
            tl.to(b, { y: 8, duration: 0.05, repeat: 5, yoyo: true, ease: "steps(1)" }, t + 0.42);
          }
          // 18 Strike Rotate
          else if (f.label === "Strike Rotate") {
            const holder = el("div"); holder.style.position = "relative"; box.appendChild(holder);
            const b = el("div", "big", f.word); holder.appendChild(b);
            const bar = el("div"); bar.style.cssText = "position:absolute;left:-10px;right:-10px;top:54%;height:12px;background:#D7FF00;transform-origin:left center;";
            holder.appendChild(bar);
            tl.fromTo(holder, { rotation: -9, opacity: 0, y: 24 }, { rotation: -4, opacity: 1, y: 0, duration: 0.34, ease: "power2.out", immediateRender: false }, t + 0.08);
            tl.fromTo(bar, { scaleX: 0 }, { scaleX: 1, duration: 0.42, ease: "power2.out", immediateRender: false }, t + 0.42);
          }
          // 19 Rise Squiggle
          else if (f.label === "Rise Squiggle") {
            const b = addWord("");
            tl.fromTo(b, { y: 60, opacity: 0 }, { y: 0, opacity: 1, duration: 0.42, ease: "power3.out", immediateRender: false }, t + 0.08);
            const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
            svg.setAttribute("width", "440"); svg.setAttribute("height", "46"); svg.setAttribute("viewBox", "0 0 440 46");
            svg.style.cssText = "margin-top:18px;";
            const path = document.createElementNS("http://www.w3.org/2000/svg", "path");
            path.setAttribute("d", "M6 30 Q 40 4 80 24 T 160 22 T 240 22 T 320 22 T 420 18");
            path.setAttribute("fill", "none"); path.setAttribute("stroke", "#D7FF00"); path.setAttribute("stroke-width", "9"); path.setAttribute("stroke-linecap", "round");
            svg.appendChild(path); box.appendChild(svg);
            const L = path.getTotalLength();
            tl.set(path, { strokeDasharray: L, strokeDashoffset: L }, t);
            tl.to(path, { strokeDashoffset: 0, duration: 0.5, ease: "power2.inOut" }, t + 0.4);
          }
          // 20 Outline Extrude
          else if (f.label === "Outline Extrude") {
            const holder = el("div"); holder.style.cssText = "position:relative;height:140px;width:100%;display:flex;align-items:center;justify-content:center;"; box.appendChild(holder);
            for (let k = 4; k >= 1; k--) {
              const o = el("div", "big caps", f.word);
              o.style.cssText = `position:absolute;left:50%;top:50%;transform:translate(-50%,-50%) translate(${k * 9}px,${k * 9}px);color:transparent;-webkit-text-stroke:2px rgba(215,255,0,${0.55 - k * 0.08});white-space:nowrap;`;
              holder.appendChild(o);
            }
            const front = el("div", "big caps", f.word); front.style.cssText = "position:relative;color:#D7FF00;white-space:nowrap;"; holder.appendChild(front);
            tl.fromTo(holder, { opacity: 0, scale: 0.9 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.6)", immediateRender: false }, t + 0.08);
          }
        });

        // ---------- recap ----------
        const tRecap = T.title + N * T.fx;
        tl.set("#list", { opacity: 0 }, tRecap - 0.05);
        tl.set("#win", { opacity: 0 }, tRecap - 0.05);
        tl.set("#recap", { display: "block" }, tRecap);
        tl.fromTo("#recap", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, tRecap + 0.02);

        // ---------- end card ----------
        const tEnd = tRecap + T.recap;
        tl.set("#recap", { display: "none" }, tEnd);
        tl.set("#end", { opacity: 1 }, tEnd);
        tl.fromTo("#endCta", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.4, ease: "power2.out", immediateRender: false }, tEnd + 0.06);
        tl.fromTo("#endCaps", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, tEnd + 0.3);
        tl.fromTo("#endRule", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, tEnd + 0.26);
        tl.fromTo("#endNote", { opacity: 0 }, { opacity: 1, duration: 0.35, immediateRender: false }, tEnd + 0.42);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
