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
      html, body { width: 1080px; height: 1920px; overflow: hidden; background: #F7F7F2; font-family: "Archivo", "Helvetica Neue", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; color: #111111; background: #F7F7F2; }
      #gridBg { position: absolute; inset: 0; z-index: 1; opacity: 0.07;
        background-image: linear-gradient(#111111 2px, transparent 2px), linear-gradient(90deg, #111111 2px, transparent 2px);
        background-size: 135px 135px; }

      #hdrL, #hdrR { position: absolute; top: 54px; font-size: 21px; font-weight: 900; letter-spacing: 0.2em; z-index: 22; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }

      /* staircase — one continuous motif */
      #ladder { position: absolute; left: 72px; top: 140px; width: 936px; height: 410px; z-index: 6; opacity: 0; transform-origin: center bottom; }
      .rung { position: absolute; left: 0; height: 46px; background: rgba(17,17,17,0.13); border-left: 7px solid #111111; }
      #block { position: absolute; left: 0; top: 140px; width: 46px; height: 46px; background: #111111; z-index: 8; opacity: 0; border: 5px solid #D7FF00; }

      /* rung cards */
      #card { position: absolute; left: 72px; top: 610px; width: 936px; height: 640px; z-index: 12; }
      .rc { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      .gaji { font-size: 56px; font-weight: 900; letter-spacing: -0.02em; line-height: 1.0; opacity: 0; }
      .rate { display: inline-block; margin-top: 12px; font-size: 23px; font-weight: 900; letter-spacing: 0.08em; border: 4px solid #111111; padding: 6px 13px 7px; opacity: 0; }
      .lines { margin-top: 14px; }
      .line { font-size: 25px; font-weight: 700; line-height: 1.3; letter-spacing: -0.01em; opacity: 0; }
      .line.small { font-size: 23px; font-weight: 600; }
      .jimatRow { margin-top: 14px; display: flex; align-items: baseline; gap: 24px; }
      .jimat { display: inline-block; background: #D7FF00; font-size: 140px; font-weight: 900; line-height: 0.94; padding: 6px 24px 16px; letter-spacing: -0.04em; opacity: 0; }
      .old { font-size: 44px; font-weight: 900; color: rgba(17,17,17,0.42); text-decoration: line-through; text-decoration-thickness: 6px; opacity: 0; }

      /* verbatim karaoke captions — word-by-word, lime highlight on the active word */
      #caption { position: absolute; left: 72px; top: 1300px; width: 936px; z-index: 42;
        font-size: 40px; font-weight: 800; line-height: 1.18; letter-spacing: -0.012em; color: #111111; text-wrap: balance; }
      #caption .cap { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      #caption .w { display: inline-block; padding: 2px 7px; margin: 3px 3px 3px 0; border-radius: 8px; color: inherit; opacity: 0; }
      #caption .w.em { font-size: 1.18em; padding: 0 10px; }

      /* assumption bar */
      #assump { position: absolute; left: 0; bottom: 92px; width: 1080px; text-align: center; font-size: 21px; font-weight: 900; letter-spacing: 0.06em; z-index: 20; opacity: 0; }
      #assumpHead { position: absolute; left: 72px; top: 610px; width: 936px; z-index: 21; opacity: 0; }
      #assumpHead .ah1 { font-size: 88px; font-weight: 900; letter-spacing: -0.03em; line-height: 0.98; }
      #assumpHead .ah2 { display: inline-block; margin-top: 22px; background: #D7FF00; font-size: 32px; font-weight: 900; letter-spacing: 0.1em; padding: 10px 18px 12px; }

      /* title card — variable word-by-word kinetic typography */
      #title { position: absolute; inset: 0; background: #D7FF00; z-index: 30; opacity: 0; padding: 0 74px; display: flex; flex-direction: column; justify-content: center; }
      #introKick { font-size: 24px; font-weight: 900; letter-spacing: 0.16em; margin-bottom: 46px; }
      #introA { font-size: 72px; font-weight: 900; letter-spacing: -0.035em; line-height: 1.06; text-wrap: balance; }
      #introB { margin-top: 44px; font-size: 44px; font-weight: 800; letter-spacing: -0.015em; line-height: 1.18; text-wrap: balance; color: rgba(17,17,17,0.82); }
      .introW { display: inline-block; padding: 2px 8px; margin: 2px 3px; border-radius: 10px; opacity: 0; }

      /* close */
      #close { position: absolute; inset: 0; background: #F7F7F2; z-index: 26; opacity: 0; padding: 300px 72px 0; }
      #closeKick { font-size: 30px; font-weight: 900; letter-spacing: 0.1em; opacity: 0; }
      #closeBig { font-size: 182px; font-weight: 900; letter-spacing: -0.05em; line-height: 0.94; margin-top: 18px; opacity: 0; }
      #closeChip { display: inline-block; margin-top: 48px; background: #111111; color: #D7FF00; font-size: 31px; font-weight: 900; letter-spacing: 0.04em; padding: 20px 28px 22px; opacity: 0; }

      /* end card */
      #end { position: absolute; inset: 0; background: #111111; color: #FFFFFF; z-index: 28; opacity: 0; padding: 190px 72px 0; }
      #endCta { font-size: 96px; font-weight: 900; color: #D7FF00; letter-spacing: -0.03em; line-height: 1.0; }
      #endCaps { margin-top: 36px; font-size: 29px; font-weight: 900; letter-spacing: 0.2em; color: #FFFFFF; }
      #endRule { margin-top: 46px; width: 100%; height: 4px; background: #D7FF00; transform-origin: left center; }
      #endDis { margin-top: 32px; font-size: 27px; font-weight: 600; line-height: 1.4; color: rgba(255,255,255,0.88); }
      #endSrc { margin-top: 28px; font-size: 22px; font-weight: 600; line-height: 1.4; color: rgba(255,255,255,0.55); }

      #grain { position: absolute; inset: 0; z-index: 46; pointer-events: none; opacity: 0.05; mix-blend-mode: multiply;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
        background-size: 240px 240px; }
      #progress { position: absolute; left: 72px; bottom: 56px; width: 936px; height: 4px; background: rgba(17,17,17,0.14); z-index: 50; }
      #progressFill { position: absolute; inset: 0; background: #111111; transform-origin: left center; }
    </style>
  </head>
  <body>
    <div data-composition-id="main" data-start="0" data-duration="0.00" data-width="1080" data-height="1920" id="root">
      <div id="gridBg"></div>
      <div id="hdrL">PRS · RELIEF RM3,000</div>
      <div id="hdrR">TAHUN TAKSIRAN 2026</div>

      <div id="ladder"></div>
      <div id="block"></div>
      <div id="card"></div>
      <div id="caption"></div>

      <div id="assump">CONTOH / ANDAAN, BUKAN NASIHAT · BUJANG · KWSP 11% CAP RM4,000 · RELIEF DIRI RM9,000</div>
      <div id="assumpHead">
        <div class="ah1">CONTOH<br>ANDAIAN SAJA</div>
        <div class="ah2">BUKAN NASIHAT</div>
      </div>

      <div id="title">
        <div id="introKick">PRS · RELIEF RM3,000 · TAHUN TAKSIRAN 2026</div>
        <div id="introA"></div>
        <div id="introB"></div>
      </div>

      <div id="close">
        <div id="closeKick">RM3,000 YANG SAMA → JIMAT RM90 SAMPAI RM750</div>
        <div id="closeBig">31 DIS 2026</div>
        <div id="closeChip">70% SUB-AKAUN A · TERKUNCI SAMPAI UMUR 55</div>
      </div>

      <div id="end">
        <div id="endCta">Jangan lupa<br>like, comment,<br>share dan follow.</div>
        <div id="endCaps">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endRule"></div>
        <div id="endDis">Educational purpose only, bukan nasihat beli/jual. Unit price &amp; distribution boleh naik atau turun. Caj dan kos affect return. Baca prospectus/PHS dan faham risiko. Contoh/andaian, bukan jaminan.</div>
        <div id="endSrc">Sumber: LHDN hasil.gov.my · PPA ppa.my</div>
      </div>

      <div id="grain"></div>
      <div id="progress"><div id="progressFill"></div></div>
      <!--AUDIO-->
    </div>
    <script>
      (function () {
        const TIMING = /*__TIMING__*/null;
        const B = TIMING.beats;
        const S = i => B[i].s;
        const L = i => B[i].L;
        const E = i => B[i].s + B[i].L;
        const q = s => document.querySelector(s);
        const el = (tag, cls, html) => {
          const n = document.createElement(tag);
          if (cls) n.className = cls;
          if (html !== undefined) n.innerHTML = html;
          return n;
        };
        const LIME = "#D7FF00", INK = "#111111";

        // Word-anchored cue helper: returns absolute film time when the i-th
        // (0-based) beat SPOKE `target`, optionally the occ-th occurrence.
        const norm = s => String(s).toLowerCase().replace(/[^\w%-]/g, "");
        const WT = (i, target, fallback, occ) => {
          const ws = (B[i] && B[i].swords) || [];
          const t = norm(target), want = occ || 0;
          let hits = 0;
          for (let j = 0; j < ws.length; j++) {
            if (norm(ws[j].w) === t || norm(ws[j].w).indexOf(t) === 0) {
              if (hits === want) return S(i) + ws[j].ws;
              hits++;
            }
          }
          return S(i) + (fallback === undefined ? 0.4 : fallback);
        };
        const clampBeat = (t, i, tailPad) => Math.min(t, E(i) - (tailPad || 0.35));

        const RUNG = [
          { gaji: "GAJI RM3,000 / BULAN", rate: "KADAR 3% · KWSP 11% PENUH",
            lines: ["RM36,000 − KWSP RM3,960 (11% PENUH) − diri RM9,000 = RM23,040"], jimat: "RM90",
            sal: "tiga", rateAt: "kadar", lineAt: "bercukai", jimatAt: "jimat" },
          { gaji: "GAJI RM5,000 / BULAN", rate: "KADAR 6% · KWSP CAP RM4,000",
            lines: ["RM60,000 − KWSP RM4,000 (CAP) − diri RM9,000 = RM47,000"], jimat: "RM180",
            sal: "lima", rateAt: "kadar", lineAt: "bercukai", jimatAt: "jimat" },
          { gaji: "GAJI RM7,000 / BULAN", rate: "KADAR 19% · LINTAS TEPI RM70,001",
            lines: ["RM84,000 − KWSP RM4,000 (CAP) − diri RM9,000 = RM71,000",
                    "Cukai RM71,000: 3,700 + 190 = 3,890",
                    "Cukai RM68,000 (lepas relief): 1,500 + 1,980 = 3,480"],
            jimat: "RM410", old: "RM570",
            sal: "tujuh", rateAt: "bercukai", lineAt: "bercukai", jimatAt: "beza" },
          { gaji: "GAJI RM8,000 / BULAN", rate: "KADAR 19%",
            lines: ["RM96,000 − KWSP RM4,000 (CAP) − diri RM9,000 = RM83,000"], jimat: "RM570",
            sal: "lapan", rateAt: "kadar", lineAt: "bercukai", jimatAt: "jimat" },
          { gaji: "GAJI RM10,000 / BULAN", rate: "KADAR 25%",
            lines: ["RM120,000 − KWSP RM4,000 (CAP) − diri RM9,000 = RM107,000"], jimat: "RM750",
            sal: "sepuluh", rateAt: "kadar", lineAt: "bercukai", jimatAt: "jimat" }
        ];

        // build staircase rungs
        const ladder = q("#ladder");
        const rungEls = [], rungWidths = [];
        RUNG.forEach((r, i) => {
          const n = el("div", "rung");
          n.id = "rung" + i;
          n.style.top = (4 - i) * 82 + "px";
          rungWidths.push(220 + i * 178);
          n.style.width = rungWidths[i] + "px";
          ladder.appendChild(n);
          rungEls.push(n);
        });

        // build rung cards
        const card = q("#card");
        const cardEls = [];
        RUNG.forEach((r, i) => {
          const wrap = el("div", "rc");
          wrap.id = "rc" + i;
          wrap.appendChild(el("div", "gaji", r.gaji));
          wrap.appendChild(el("div", "rate", r.rate));
          const lines = el("div", "lines");
          r.lines.forEach((ln) => lines.appendChild(el("div", "line" + (i === 2 ? " small" : ""), ln)));
          wrap.appendChild(lines);
          const row = el("div", "jimatRow");
          row.appendChild(el("div", "jimat", r.jimat));
          if (r.old) row.appendChild(el("div", "old", r.old));
          wrap.appendChild(row);
          card.appendChild(wrap);
          cardEls.push(wrap);
        });

        const tl = gsap.timeline({ paused: true });
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: TIMING.total, ease: "none" }, 0);

        // ---- verbatim kinetic captions (word-by-word, lime while spoken) ----
        // Beat 0 has its own large variable-text kinetic intro, so skip the band there.
        const capRoot = q("#caption");
        B.forEach((b, i) => {
          if (i === 0 || !b.words || !b.words.length) return;
          const no = i + 1;
          const div = el("div", "cap", "");
          div.id = "cap" + no;
          b.words.forEach((w, j) => {
            const sp = el("span", "w" + (w.em ? " em" : ""), w.w);
            sp.id = "w" + no + "_" + j;
            div.appendChild(sp);
          });
          capRoot.appendChild(div);
          tl.set(div, { opacity: 1 }, S(i));
          b.words.forEach((w, j) => {
            const id = "#w" + no + "_" + j;
            const t0 = S(i) + w.ws, t1 = t0 + w.wd;
            if (w.em) {
              tl.fromTo(id, { opacity: 0, y: 22, scale: 1.28, rotation: -3 },
                { opacity: 1, y: 0, scale: 1, rotation: 0, duration: 0.22, ease: "back.out(2)", immediateRender: false }, t0);
            } else {
              tl.fromTo(id, { opacity: 0, y: 18, scale: 0.92 },
                { opacity: 1, y: 0, scale: 1, duration: 0.16, ease: "power2.out", immediateRender: false }, t0);
            }
            tl.set(id, { backgroundColor: LIME, color: INK }, t0);
            tl.set(id, { backgroundColor: "rgba(0,0,0,0)", color: INK }, t1);
          });
          tl.to(div, { opacity: 0, duration: 0.16, ease: "power1.in" }, E(i) - 0.16);
        });

        // ---- beat 0: variable word-by-word kinetic intro ------------------
        tl.set("#title", { opacity: 1 }, S(0));
        (function buildIntro() {
          const words = (B[0] && B[0].words) || [];
          const split = words.findIndex(w => /^ramai/i.test(w.w));
          const cut = split < 0 ? words.length : split;
          const hostA = q("#introA"), hostB = q("#introB");
          words.forEach((w, j) => {
            const sp = el("span", "introW", w.w);
            sp.id = "iw" + j;
            (j < cut ? hostA : hostB).appendChild(sp);
            const t0 = S(0) + w.ws, t1 = t0 + w.wd;
            tl.fromTo("#iw" + j, { opacity: 0, y: 26, scale: 0.9 },
              { opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "power2.out", immediateRender: false }, t0);
            tl.set("#iw" + j, { backgroundColor: INK, color: LIME }, t0);
            tl.set("#iw" + j, { backgroundColor: "rgba(0,0,0,0)", color: INK }, t1);
          });
        })();
        tl.set("#title", { opacity: 0 }, E(0) - 0.14);

        // ---- beat 1: assumption + ladder rises ----------------------------
        tl.set("#ladder", { opacity: 1, scaleY: 0.1 }, S(1));
        tl.to("#ladder", { scaleY: 1, duration: 0.55, ease: "power3.out" }, S(1) + 0.02);
        tl.fromTo("#assumpHead", { opacity: 0, y: 24 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, WT(1, "andaian", 0.4));
        tl.set("#assumpHead", { opacity: 0 }, E(1) - 0.16);
        tl.fromTo("#assump", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.32, ease: "power2.out", immediateRender: false }, WT(1, "nasihat", 0.3));
        tl.set("#block", { opacity: 1, x: 72, y: 4 * 82 }, S(1) + 0.4);

        // ---- beats 2..6: ladder rungs, each keyword lands AFTER it is spoken
        for (let i = 0; i < RUNG.length; i++) {
          const r = RUNG[i], b = 2 + i;
          const salT = clampBeat(WT(b, r.sal, 0.3) + 0.08, b);
          const rateT = clampBeat(WT(b, r.rateAt, 1.0) + 0.06, b);
          const lineT = clampBeat(WT(b, r.lineAt, 1.2) + 0.25, b);
          const jimatT = clampBeat(WT(b, r.jimatAt, L(b) * 0.62) + 0.06, b, 0.6);

          tl.to(rungEls[i], { backgroundColor: LIME, duration: 0.22, ease: "power1.out" }, salT);
          tl.to("#block", { x: 72 + rungWidths[i] - 46, y: (4 - i) * 82, duration: 0.38, ease: "power2.out" }, salT);
          tl.set(cardEls[i], { opacity: 1 }, salT);
          tl.fromTo(cardEls[i].querySelector(".gaji"), { y: 24, opacity: 0 }, { y: 0, opacity: 1, duration: 0.26, ease: "power2.out", immediateRender: false }, salT);
          tl.fromTo(cardEls[i].querySelector(".rate"), { opacity: 0, scale: 0.86 }, { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(1.8)", immediateRender: false }, rateT);

          const lnEls = cardEls[i].querySelectorAll(".line");
          if (i === 2) {
            const turnAnchors = [lineT, clampBeat(WT(b, "dari", 4.0), b), clampBeat(WT(b, "kepada", 6.0), b)];
            lnEls.forEach((ln, j) => {
              tl.fromTo(ln, { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.2, ease: "power1.out", immediateRender: false }, turnAnchors[j]);
            });
            tl.fromTo(cardEls[i].querySelector(".old"), { opacity: 0 }, { opacity: 1, duration: 0.2, immediateRender: false }, clampBeat(WT(b, "bukan", 9.0), b, 0.4));
          } else {
            lnEls.forEach((ln) => {
              tl.fromTo(ln, { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.2, ease: "power1.out", immediateRender: false }, lineT);
            });
          }
          tl.fromTo(cardEls[i].querySelector(".jimat"), { scale: 0.82, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.3, ease: "back.out(2)", immediateRender: false }, jimatT);
          tl.set(cardEls[i], { opacity: 0 }, E(b) - 0.1);
        }
        tl.set("#ladder", { opacity: 0 }, S(7) - 0.05);
        tl.set("#block", { opacity: 0 }, S(7) - 0.05);
        tl.set("#assump", { opacity: 0 }, S(7) - 0.05);

        // ---- beat 7: close ----------------------------------------------
        tl.set("#close", { opacity: 1 }, S(7));
        tl.fromTo("#closeKick", { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.28, ease: "power2.out", immediateRender: false }, clampBeat(WT(7, "lima", 2.2), 7));
        tl.fromTo("#closeBig", { opacity: 0, scale: 0.88 }, { opacity: 1, scale: 1, duration: 0.34, ease: "back.out(1.7)", immediateRender: false }, clampBeat(WT(7, "Disember", 4.0) + 0.4, 7));
        tl.fromTo("#closeChip", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, clampBeat(WT(7, "Sub-Akaun", 7.0), 7, 0.5));

        // ---- beat 8: end card -------------------------------------------
        tl.set("#end", { opacity: 1 }, S(8));
        tl.fromTo("#endCta", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.4, ease: "power2.out", immediateRender: false }, S(8) + 0.06);
        tl.fromTo("#endCaps", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, S(8) + 0.3);
        tl.fromTo("#endRule", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, S(8) + 0.26);
        tl.fromTo("#endDis", { opacity: 0 }, { opacity: 1, duration: 0.35, immediateRender: false }, S(8) + 0.42);
        tl.fromTo("#endSrc", { opacity: 0 }, { opacity: 1, duration: 0.35, immediateRender: false }, S(8) + 0.55);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
