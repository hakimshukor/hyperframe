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

      #hdrL, #hdrR { position: absolute; top: 58px; font-size: 21px; font-weight: 900; letter-spacing: 0.2em; z-index: 22; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }

      /* staircase */
      #ladder { position: absolute; left: 72px; top: 170px; width: 936px; height: 612px; z-index: 6; opacity: 0; transform-origin: center bottom; }
      .rung { position: absolute; left: 0; height: 62px; background: rgba(17,17,17,0.13); border-left: 7px solid #111111; }
      #block { position: absolute; left: 0; top: 0; width: 54px; height: 54px; background: #111111; z-index: 8; opacity: 0; border: 5px solid #D7FF00; }

      /* rung cards */
      #card { position: absolute; left: 72px; top: 820px; width: 936px; height: 880px; z-index: 12; }
      .rc { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      .gaji { font-size: 66px; font-weight: 900; letter-spacing: -0.02em; line-height: 1.0; }
      .rate { display: inline-block; margin-top: 16px; font-size: 26px; font-weight: 900; letter-spacing: 0.09em; border: 4px solid #111111; padding: 7px 15px 8px; }
      .lines { margin-top: 20px; }
      .line { font-size: 31px; font-weight: 700; line-height: 1.32; letter-spacing: -0.01em; }
      .line.small { font-size: 29px; font-weight: 600; }
      .jimatRow { margin-top: 22px; display: flex; align-items: baseline; gap: 26px; }
      .jimat { display: inline-block; background: #D7FF00; font-size: 156px; font-weight: 900; line-height: 0.94; padding: 6px 26px 18px; letter-spacing: -0.04em; }
      .old { font-size: 46px; font-weight: 900; color: rgba(17,17,17,0.42); text-decoration: line-through; text-decoration-thickness: 6px; }
      .oldNote { font-size: 26px; font-weight: 900; letter-spacing: 0.08em; color: #111111; }

      /* assumption bar */
      #assump { position: absolute; left: 0; bottom: 108px; width: 1080px; text-align: center; font-size: 23px; font-weight: 900; letter-spacing: 0.07em; z-index: 20; opacity: 0; }
      #assumpHead { position: absolute; left: 72px; top: 860px; width: 936px; z-index: 21; opacity: 0; }
      #assumpHead .ah1 { font-size: 92px; font-weight: 900; letter-spacing: -0.03em; line-height: 0.98; }
      #assumpHead .ah2 { display: inline-block; margin-top: 22px; background: #D7FF00; font-size: 34px; font-weight: 900; letter-spacing: 0.1em; padding: 10px 18px 12px; }

      /* title card */
      #title { position: absolute; inset: 0; background: #D7FF00; z-index: 30; opacity: 0; padding: 0 74px; display: flex; flex-direction: column; justify-content: center; }
      #titleKick { font-size: 25px; font-weight: 900; letter-spacing: 0.18em; margin-bottom: 34px; }
      .t1 { font-size: 132px; font-weight: 900; letter-spacing: -0.035em; line-height: 0.95; }
      #titleNote { margin-top: 46px; font-size: 40px; font-weight: 800; letter-spacing: -0.01em; }

      /* close */
      #close { position: absolute; inset: 0; background: #F7F7F2; z-index: 26; opacity: 0; padding: 340px 72px 0; }
      #closeKick { font-size: 32px; font-weight: 900; letter-spacing: 0.22em; }
      #closeBig { font-size: 182px; font-weight: 900; letter-spacing: -0.05em; line-height: 0.94; margin-top: 18px; }
      #closeChip { display: inline-block; margin-top: 56px; background: #111111; color: #D7FF00; font-size: 40px; font-weight: 900; letter-spacing: 0.05em; padding: 20px 28px 22px; }

      /* end card */
      #end { position: absolute; inset: 0; background: #111111; color: #FFFFFF; z-index: 28; opacity: 0; padding: 190px 72px 0; }
      #endCta { font-size: 96px; font-weight: 900; color: #D7FF00; letter-spacing: -0.03em; line-height: 1.0; }
      #endCaps { margin-top: 36px; font-size: 29px; font-weight: 900; letter-spacing: 0.2em; color: #FFFFFF; }
      #endRule { margin-top: 46px; width: 100%; height: 4px; background: #D7FF00; transform-origin: left center; }
      #endDis { margin-top: 32px; font-size: 27px; font-weight: 600; line-height: 1.4; color: rgba(255,255,255,0.88); }
      #endSrc { margin-top: 28px; font-size: 22px; font-weight: 600; line-height: 1.4; color: rgba(255,255,255,0.55); }

      #grain { position: absolute; inset: 0; z-index: 40; pointer-events: none; opacity: 0.05; mix-blend-mode: multiply;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
        background-size: 240px 240px; }
      #progress { position: absolute; left: 72px; bottom: 68px; width: 936px; height: 4px; background: rgba(17,17,17,0.14); z-index: 50; }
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

      <div id="assump">CONTOH ANDAIAN · BUJANG · EPF + RELIEF DIRI RM9,000 · EPF CAP RM4,000 · BUKAN NASIHAT</div>
      <div id="assumpHead">
        <div class="ah1">CONTOH<br>ANDAIAN SAJA</div>
        <div class="ah2">BUKAN NASIHAT</div>
      </div>

      <div id="title">
        <div id="titleKick">PRS · RELIEF RM3,000 · TAHUN TAKSIRAN 2026</div>
        <div class="t1" id="t1">MASUK RM3,000,</div>
        <div class="t1" id="t2">JIMAT RM3,000?</div>
        <div id="titleNote">Padahal tak. Jom kira gaji demi gaji.</div>
      </div>

      <div id="close">
        <div id="closeKick">TARIKH AKHIR</div>
        <div id="closeBig">31 DIS 2026</div>
        <div id="closeChip">70% TERKUNCI SAMPAI UMUR 55</div>
      </div>

      <div id="end">
        <div id="endCta">Jangan lupa<br>like, comment,<br>share dan follow.</div>
        <div id="endCaps">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endRule"></div>
        <div id="endDis">Educational purpose only, bukan nasihat beli/jual. Unit price &amp; distribution boleh naik atau turun. Caj dan kos affect return. Baca prospectus/PHS dan faham risiko. Contoh/andaian, bukan jaminan.</div>
        <div id="endSrc">Sumber: LHDN hasil.gov.my · PPA ppa.my · PwC Tax Summaries (Dis 2026)</div>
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

        const RUNG = [
          { gaji: "GAJI RM2,000 &amp; RM2,500 / BULAN", rate: "KADAR 1%",
            lines: ["RM24,000 − EPF RM2,640 − diri RM9,000 = RM12,360", "RM30,000 − EPF RM3,300 − diri RM9,000 = RM17,700"], jimat: "RM30" },
          { gaji: "GAJI RM3,000 / BULAN", rate: "KADAR 3% · EPF 11% PENUH",
            lines: ["RM36,000 − EPF RM3,960 (11% PENUH) − diri RM9,000 = RM23,040"], jimat: "RM90" },
          { gaji: "GAJI RM3,500 &amp; RM4,000 / BULAN", rate: "KADAR 3% · EPF CAP RM4,000",
            lines: ["RM42,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM29,000", "RM48,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM35,000"], jimat: "RM90" },
          { gaji: "GAJI RM4,500 &amp; RM5,000 / BULAN", rate: "KADAR 6%",
            lines: ["RM54,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM41,000", "RM60,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM47,000"], jimat: "RM180" },
          { gaji: "GAJI RM5,500 &amp; RM6,000 / BULAN", rate: "KADAR 11%",
            lines: ["RM66,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM53,000", "RM72,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM59,000"], jimat: "RM330" },
          { gaji: "GAJI RM7,000 / BULAN", rate: "KADAR 19% · LINTAS TEPI RM70,001",
            lines: ["RM84,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM71,000", "Cukai RM71,000: 3,700 + 190 = 3,890", "Cukai RM68,000 (lepas relief): 1,500 + 1,980 = 3,480"],
            jimat: "RM410", old: "RM570" },
          { gaji: "GAJI RM8,000 &amp; RM9,000 / BULAN", rate: "KADAR 19%",
            lines: ["RM96,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM83,000", "RM108,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM95,000"], jimat: "RM570" },
          { gaji: "GAJI RM10,000 &amp; RM30,000 / BULAN", rate: "KADAR 25%",
            lines: ["RM120,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM107,000", "RM360,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM347,000"], jimat: "RM750" },
          { gaji: "GAJI RM40,000 / BULAN", rate: "KADAR 26%",
            lines: ["RM480,000 − EPF RM4,000 (CAP) − diri RM9,000 = RM467,000"], jimat: "RM780" }
        ];

        // build staircase rungs
        const ladder = q("#ladder");
        const rungEls = [], rungWidths = [];
        RUNG.forEach((r, i) => {
          const n = el("div", "rung");
          n.id = "rung" + i;
          n.style.top = (8 - i) * 68 + "px";
          rungWidths.push(250 + i * 74);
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
          r.lines.forEach((ln, j) => lines.appendChild(el("div", "line" + (i === 5 ? " small" : ""), ln)));
          wrap.appendChild(lines);
          const row = el("div", "jimatRow");
          row.appendChild(el("div", "jimat", r.jimat));
          if (r.old) {
            row.appendChild(el("div", "old", r.old));
          }
          wrap.appendChild(row);
          card.appendChild(wrap);
          cardEls.push(wrap);
        });

        const tl = gsap.timeline({ paused: true });
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: TIMING.total, ease: "none" }, 0);

        // ---- beat 0: title card -------------------------------------------
        tl.set("#title", { opacity: 1 }, S(0));
        tl.fromTo("#t1", { y: 46, opacity: 0 }, { y: 0, opacity: 1, duration: 0.32, ease: "power3.out", immediateRender: false }, S(0) + 0.05);
        tl.fromTo("#t2", { y: 46, opacity: 0 }, { y: 0, opacity: 1, duration: 0.32, ease: "power3.out", immediateRender: false }, S(0) + 0.42);
        tl.fromTo("#titleNote", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, S(0) + 1.1);
        tl.set("#title", { opacity: 0 }, E(0) - 0.14);

        // ---- beat 1: assumption + ladder rises ----------------------------
        tl.set("#ladder", { opacity: 1, scaleY: 0.1 }, S(1));
        tl.to("#ladder", { scaleY: 1, duration: 0.55, ease: "power3.out" }, S(1) + 0.02);
        tl.fromTo("#assump", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.32, ease: "power2.out", immediateRender: false }, S(1) + 0.08);
        tl.fromTo("#assumpHead", { opacity: 0, y: 24 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, S(1) + 0.35);
        tl.set("#assumpHead", { opacity: 0 }, E(1) - 0.16);
        tl.set("#block", { opacity: 1, x: 0, y: 8 * 68 - 40 }, S(1) + 0.4);

        // ---- beats 2..10: ladder rungs ------------------------------------
        for (let i = 0; i < 9; i++) {
          const b = 2 + i;
          tl.to(rungEls[i], { backgroundColor: "#D7FF00", duration: 0.22, ease: "power1.out" }, S(b) + 0.02);
          tl.to("#block", { x: rungWidths[i] - 54, y: (8 - i) * 68 - 44, duration: 0.38, ease: "power2.out" }, S(b) + 0.02);
          tl.set(cardEls[i], { opacity: 1 }, S(b));
          tl.fromTo(cardEls[i].querySelector(".gaji"), { y: 26, opacity: 0 }, { y: 0, opacity: 1, duration: 0.28, ease: "power2.out", immediateRender: false }, S(b) + 0.04);
          tl.fromTo(cardEls[i].querySelector(".rate"), { opacity: 0, scale: 0.86 }, { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(1.8)", immediateRender: false }, S(b) + 0.16);
          const lnEls = cardEls[i].querySelectorAll(".line");
          lnEls.forEach((ln, j) => {
            tl.fromTo(ln, { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.2, ease: "power1.out", immediateRender: false }, S(b) + 0.28 + j * (L(b) * 0.16));
          });
          tl.fromTo(cardEls[i].querySelector(".jimat"), { scale: 0.82, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.3, ease: "back.out(2)", immediateRender: false }, S(b) + L(b) * 0.62);
          if (i === 5) {
            tl.fromTo(cardEls[i].querySelector(".old"), { opacity: 0 }, { opacity: 1, duration: 0.2, immediateRender: false }, S(b) + L(b) * 0.74);
          }
          tl.set(cardEls[i], { opacity: 0 }, E(b) - 0.1);
        }
        tl.set("#ladder", { opacity: 0 }, S(11) - 0.05);
        tl.set("#block", { opacity: 0 }, S(11) - 0.05);
        tl.set("#assump", { opacity: 0 }, S(11) - 0.05);

        // ---- beat 11: close ----------------------------------------------
        tl.set("#close", { opacity: 1 }, S(11));
        tl.fromTo("#closeKick", { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.28, ease: "power2.out", immediateRender: false }, S(11) + 0.04);
        tl.fromTo("#closeBig", { opacity: 0, scale: 0.88 }, { opacity: 1, scale: 1, duration: 0.34, ease: "back.out(1.7)", immediateRender: false }, S(11) + 0.16);
        tl.fromTo("#closeChip", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, S(11) + 0.5);

        // ---- beat 12: end card -------------------------------------------
        tl.set("#end", { opacity: 1 }, S(12));
        tl.fromTo("#endCta", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.4, ease: "power2.out", immediateRender: false }, S(12) + 0.06);
        tl.fromTo("#endCaps", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, S(12) + 0.3);
        tl.fromTo("#endRule", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, S(12) + 0.26);
        tl.fromTo("#endDis", { opacity: 0 }, { opacity: 1, duration: 0.35, immediateRender: false }, S(12) + 0.42);
        tl.fromTo("#endSrc", { opacity: 0 }, { opacity: 1, duration: 0.35, immediateRender: false }, S(12) + 0.55);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
