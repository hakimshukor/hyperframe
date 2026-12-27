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
      html, body { width: 1080px; height: 1920px; overflow: hidden;
        background: #F7F7F2; font-family: "Archivo", "Helvetica Neue", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; color: #111111; }
      #bg { position: absolute; inset: 0; background: #F7F7F2; z-index: 0; }
      #cam { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; transform-origin: 50% 55%; }
      #wipeD, #wipeL { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 45; }
      #wipeD { background: #111111; clip-path: inset(0% 0% 0% 100%); }
      #wipeL { background: #F7F7F2; clip-path: inset(0% 100% 0% 0%); }
      #grain { position: absolute; inset: 0; z-index: 46; pointer-events: none; opacity: 0.07; mix-blend-mode: multiply;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
        background-size: 240px 240px; }
      #gridSvg { position: absolute; left: 0; top: 0; z-index: 1; }
      .hdr { position: absolute; top: 62px; font-size: 21px; font-weight: 700;
        letter-spacing: 0.22em; color: #111111; z-index: 5; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }
      .h { opacity: 0; }
      .lab { position: absolute; font-size: 26px; font-weight: 800;
        letter-spacing: 0.14em; color: #111111; z-index: 8; }

      /* big number */
      #numRow, #numRow2, #zero { position: absolute; display: flex; align-items: baseline; gap: 16px; z-index: 8; }
      #numRow { left: 72px; top: 186px; }
      #numRow2 { left: 72px; top: 196px; }
      #zero { left: 72px; top: 186px; }
      #nGaji { display: inline-block; font-size: 190px; font-weight: 900; letter-spacing: -0.045em; line-height: 1; }
      #nSisa { display: inline-block; font-size: 220px; font-weight: 900; letter-spacing: -0.045em; line-height: 1; }
      .odc { display: inline-block; overflow: hidden; height: 1em; line-height: 1; width: 0.62em; text-align: center; vertical-align: bottom; }
      .odt { display: block; line-height: 1; }
      .odt div { height: 1em; line-height: 1; }

      /* gaji bar */
      #bar { position: absolute; left: 72px; top: 630px; width: 936px; height: 132px;
        opacity: 0; transform-origin: left center; z-index: 6; }
      .seg { position: absolute; top: 0; height: 132px; background: #111111; z-index: 6; }
      #seg5 { z-index: 9; }
      .cut { position: absolute; top: 0; width: 8px; height: 132px; background: #F7F7F2;
        transform-origin: top center; opacity: 0; z-index: 7; }

      /* ledger */
      #ledger { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 8; }
      .row { position: absolute; left: 72px; width: 936px; height: 78px; z-index: 9;
        display: flex; align-items: center;
        border-bottom: 1.5px solid rgba(17,17,17,0.18); }
      .rno { width: 56px; font-size: 24px; font-weight: 900; letter-spacing: 0.12em; color: rgba(17,17,17,0.5); }
      .rname { flex: 1; font-size: 44px; font-weight: 900; letter-spacing: -0.01em; }
      .rpct { width: 128px; text-align: right; font-size: 33px; font-weight: 800; letter-spacing: 0.02em; color: rgba(17,17,17,0.62); }
      .rrm { width: 204px; text-align: right; font-size: 44px; font-weight: 900; }

      #row5plate { position: absolute; left: 58px; top: 1150px; width: 964px; height: 86px;
        background: #D7FF00; border-radius: 10px; transform-origin: left center; z-index: 7; }
      #tagAuto { position: absolute; left: 72px; top: 552px; height: 54px; padding: 0 22px;
        display: flex; align-items: center; background: #D7FF00; color: #111111; border-radius: 10px;
        font-size: 28px; font-weight: 900; letter-spacing: 0.05em; white-space: nowrap; z-index: 12; }
      #subBar { position: absolute; left: 72px; top: 800px; width: 936px; text-align: right;
        font-size: 30px; font-weight: 800; letter-spacing: 0.05em; color: #111111; z-index: 9; }
      #labDiv { position: absolute; left: 72px; top: 516px; font-size: 30px; font-weight: 900; letter-spacing: 0.06em; z-index: 9; }

      /* hook word */
      #gajiWord { position: absolute; left: 56px; top: 620px; font-size: 300px; font-weight: 900;
        letter-spacing: -0.05em; line-height: 0.92; color: #111111; z-index: 9; }

      /* dark stage */
      #labSisa { position: absolute; left: 72px; top: 156px; font-size: 26px; font-weight: 800;
        letter-spacing: 0.14em; color: #F7F7F2; z-index: 8; }
      #labSisa2 { position: absolute; left: 72px; top: 812px; font-size: 26px; font-weight: 800;
        letter-spacing: 0.12em; color: rgba(247,247,242,0.62); z-index: 8; }
      #limeBlock { position: absolute; left: 72px; top: 660px; width: 93.6px; height: 132px;
        background: #D7FF00; transform-origin: left center; z-index: 8; }
      #numRow2 { color: #F7F7F2; }
      #kosong { position: absolute; left: 56px; top: 900px; font-size: 200px; font-weight: 900;
        letter-spacing: -0.045em; line-height: 0.94; color: #F7F7F2; z-index: 9; }

      /* end card */
      #endT1, #endT2 { position: absolute; font-size: 104px; font-weight: 900; line-height: 0.96;
        letter-spacing: -0.035em; color: #111111; z-index: 9; }
      #endT1 { left: 72px; top: 404px; }
      #endT2 { left: 72px; top: 528px; }
      #endPlate { position: absolute; left: 56px; top: 516px; width: 968px; height: 126px;
        background: #D7FF00; transform-origin: left center; border-radius: 4px; z-index: 8; }
      #endBrand { position: absolute; left: 128px; top: 740px; font-size: 54px; font-weight: 900;
        letter-spacing: 0.12em; color: #111111; z-index: 9; }
      #endL1 { position: absolute; left: 72px; top: 830px; font-size: 29px; font-weight: 700;
        color: rgba(17,17,17,0.84); z-index: 9; }
      #endL2 { position: absolute; left: 72px; top: 876px; width: 900px; font-size: 28px; font-weight: 600;
        line-height: 1.32; color: rgba(17,17,17,0.72); z-index: 9; }
      #endL3 { position: absolute; left: 72px; top: 972px; font-size: 27px; font-weight: 600;
        color: rgba(17,17,17,0.55); z-index: 9; }
      #dotC { position: absolute; left: 0; top: 0; width: 34px; height: 34px; border-radius: 50%;
        background: #D7FF00; border: 3px solid #111111; z-index: 10; }

      /* captions */
      #caption { position: absolute; left: 72px; top: 1452px; width: 936px; z-index: 40;
        font-size: 56px; font-weight: 800; line-height: 1.14; letter-spacing: -0.012em; color: #111111; text-wrap: balance; }
      #caption .cap { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      #caption .w { display: inline-block; padding: 2px 8px; margin: 4px 4px 4px 0; border-radius: 10px; color: inherit; }
      #caption .w.em { font-size: 1.22em; padding: 0 12px; }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="48.00"
         data-width="1080" data-height="1920">
      <div id="cam">
        <div id="bg"></div>
        <svg id="gridSvg" width="1080" height="1920" viewBox="0 0 1080 1920" xmlns="http://www.w3.org/2000/svg">
          <g id="gridG" stroke="#111111" stroke-width="1.5" opacity="0.10" fill="none">
            <line x1="72" y1="124" x2="72" y2="1410"/><line x1="228" y1="124" x2="228" y2="1410"/>
            <line x1="384" y1="124" x2="384" y2="1410"/><line x1="540" y1="124" x2="540" y2="1410"/>
            <line x1="696" y1="124" x2="696" y2="1410"/><line x1="852" y1="124" x2="852" y2="1410"/>
            <line x1="1008" y1="124" x2="1008" y2="1410"/>
          </g>
          <line id="ruleTop" x1="72" y1="106" x2="1008" y2="106" stroke="#111111" stroke-width="2"/>
          <line id="ruleBottom" x1="72" y1="1410" x2="1008" y2="1410" stroke="#111111" stroke-width="2"/>
        </svg>
        <div class="hdr" id="hdrL">K06 · ENAM MANGKUK</div>
        <div class="hdr" id="hdrR">GAJI RM3,000 / BULAN</div>

        <!-- beat 1 : hook -->
        <div id="gajiWord" class="h">GAJI.</div>

        <!-- beat 2 : total number -->
        <div id="labGaji" class="h lab" style="left:72px;top:136px">CONTOH GAJI SEBULAN</div>
        <div id="labBaki" class="h lab" style="left:72px;top:136px">BAKI</div>
        <div id="numRow" class="h">
          <span style="font-size:68px;font-weight:900;letter-spacing:-0.02em">RM</span>
          <span id="nGaji">0</span>
        </div>
        <div id="zero" class="h">
          <span style="font-size:68px;font-weight:900;letter-spacing:-0.02em">RM</span>
          <span style="font-size:190px;font-weight:900;letter-spacing:-0.045em;line-height:1">0</span>
        </div>

        <!-- the bar -->
        <div id="bar">
          <div class="seg" id="seg1" style="left:0;width:374.4px"><div class="cut" id="cut1" style="right:-4px"></div></div>
          <div class="seg" id="seg2" style="left:374.4px;width:187.2px"><div class="cut" id="cut2" style="right:-4px"></div></div>
          <div class="seg" id="seg3" style="left:561.6px;width:140.4px"><div class="cut" id="cut3" style="right:-4px"></div></div>
          <div class="seg" id="seg4" style="left:702px;width:93.6px"><div class="cut" id="cut4" style="right:-4px"></div></div>
          <div class="seg" id="seg5" style="left:795.6px;width:93.6px"><div class="cut" id="cut5" style="right:-4px"></div></div>
          <div class="seg" id="seg6" style="left:889.2px;width:46.8px"></div>
        </div>

        <div id="labDiv" class="h">RM3,000 ÷ 6 MANGKUK</div>
        <div id="subBar" class="h">BAKI UNTUK BELANJA · RM2,700</div>
        <div id="tagAuto" class="h">AUTO-TRANSFER · HARI GAJI</div>

        <!-- ledger -->
        <div id="ledger">
          <div id="row5plate" class="h"></div>
          <div class="row h" id="row1" style="top:846px">
            <div class="rno">01</div><div class="rname">KEPERLUAN</div><div class="rpct">40%</div><div class="rrm">RM1,200</div></div>
          <div class="row h" id="row2" style="top:924px">
            <div class="rno">02</div><div class="rname">MAKAN</div><div class="rpct">20%</div><div class="rrm">RM600</div></div>
          <div class="row h" id="row3" style="top:1002px">
            <div class="rno">03</div><div class="rname">HUTANG</div><div class="rpct">15%</div><div class="rrm">RM450</div></div>
          <div class="row h" id="row4" style="top:1080px">
            <div class="rno">04</div><div class="rname">TRANSPORT</div><div class="rpct">10%</div><div class="rrm">RM300</div></div>
          <div class="row h" id="row5" style="top:1158px">
            <div class="rno">05</div><div class="rname">SIMPANAN</div><div class="rpct">10%</div><div class="rrm">RM300</div></div>
          <div class="row h" id="row6" style="top:1236px">
            <div class="rno">06</div><div class="rname">LAIN-LAIN</div><div class="rpct">5%</div><div class="rrm">RM150</div></div>
        </div>

        <!-- beat 10 : dark stage -->
        <div id="labSisa" class="h">SIMPANAN TUNGGU BAKI</div>
        <div id="numRow2" class="h">
          <span style="font-size:84px;font-weight:900;letter-spacing:-0.02em">RM</span>
          <span id="nSisa">300</span>
        </div>
        <div id="limeBlock" class="h"></div>
        <div id="labSisa2" class="h">YANG TINGGAL UNTUK SIMPANAN</div>
        <div id="kosong" class="h">KOSONG.</div>

        <!-- beat 12 : end card -->
        <div id="endT1" class="h">GAJI MASUK,</div>
        <div id="endT2" class="h">BAHAGI DULU.</div>
        <div id="endPlate" class="h"></div>
        <div id="dotC" class="h"></div>
        <div id="endBrand" class="h">HAKIM SHUKOR</div>
        <div id="endL1" class="h">Edukasi sahaja — bukan nasihat kewangan atau pelaburan.</div>
        <div id="endL2" class="h">Ilustrasi agihan RM3,000 sebulan. Peratusan ini contoh — ubah ikut keadaan kau.</div>
        <div id="endL3" class="h">Bukan cadangan produk atau dana.</div>
      </div>
      <div id="wipeD"></div>
      <div id="wipeL"></div>
      <div id="grain"></div>
      <div id="caption"></div>
<!--AUDIO-->
    </div>
    <script>
      (function () {
        const T = /*__TIMING__*/null;
        const q = (s) => document.querySelector(s);
        const qa = (s) => Array.from(document.querySelectorAll(s));
        const INK = "#111111", PAPER = "#F7F7F2", LIME = "#D7FF00", WHITE = "#FFFFFF";

        const S = T.beats.map(b => b.s), L = T.beats.map(b => b.L);
        const REF = T.beats.map(b => b.ref || b.L);
        const TS = (i, sec) => S[i - 1] + sec * (L[i - 1] / REF[i - 1]);
        const END = (i) => S[i - 1] + L[i - 1];
        const DARK_BEATS = [10];
        const DUR = (i) => T.beats[i - 1].dur;
        const SW = (i) => (T.beats[i - 1].swords || T.beats[i - 1].words || []);
        const norm = (s) => s.toLowerCase().replace(/[^\w%-]/g, "");
        const WT = (i, target, fallback) => {
          const ws = SW(i), t = norm(target);
          for (let j = 0; j < ws.length; j++) { if (norm(ws[j].w) === t) return S[i - 1] + ws[j].ws; }
          for (let j = 0; j < ws.length; j++) { if (norm(ws[j].w).indexOf(t) === 0) return S[i - 1] + ws[j].ws; }
          return S[i - 1] + (fallback || 0);
        };

        /* ---------- odometer ---------- */
        function buildOdo(el, nDigits, commaAfter) {
          el.innerHTML = "";
          const cols = [];
          for (let pos = 0; pos < nDigits; pos++) {
            const place = nDigits - 1 - pos;
            const c = document.createElement("span"); c.className = "odc";
            const t = document.createElement("span"); t.className = "odt";
            for (let d = 0; d < 11; d++) { const dd = document.createElement("div"); dd.textContent = d % 10; t.appendChild(dd); }
            c.appendChild(t); el.appendChild(c); cols.push({ t: t, place: place });
            if (pos === commaAfter) {
              const cm = document.createElement("span"); cm.textContent = ",";
              cm.style.cssText = "display:inline-block;width:.32em;text-align:left;vertical-align:bottom";
              el.appendChild(cm); el._comma = cm;
            }
          }
          return cols;
        }
        function odoSet(cols, v, cell) {
          cols.forEach(function (c) {
            var coord;
            if (c.place === 0) { coord = ((v % 10) + 10) % 10; }
            else {
              var p10 = Math.pow(10, c.place);
              var digit = Math.floor(v / p10) % 10;
              var lower = v % p10;
              var t = Math.max(0, (lower / p10 - 0.9) / 0.1);
              coord = digit + t;
            }
            c.t.style.transform = "translateY(" + (-coord * cell) + "px)";
          });
        }
        function odoLead(cols, el, v, cell) {
          odoSet(cols, v, cell);
          const n = String(Math.max(0, Math.round(v))).length;
          const hideCount = cols.length - Math.min(4, n);
          cols.forEach(function (c, idx) { c.t.parentElement.style.display = idx < hideCount ? "none" : "inline-block"; });
          if (el._comma) el._comma.style.display = hideCount > 0 ? "none" : "inline-block";
        }
        const colsG = buildOdo(q("#nGaji"), 4, 0);
        const colsS = buildOdo(q("#nSisa"), 3, -1);
        odoSet(colsG, 0, 190); odoSet(colsS, 300, 220);

        /* ---------- captions ---------- */
        const capRoot = q("#caption");
        const tl = gsap.timeline({ paused: true });
        T.beats.forEach((b, i) => {
          if (!b.words || !b.words.length) return;
          const no = i + 1;
          const base = DARK_BEATS.indexOf(no) >= 0 ? PAPER : INK;
          const div = document.createElement("div");
          div.className = "cap"; div.id = "cap" + no;
          b.words.forEach((w, j) => {
            const sp = document.createElement("span");
            sp.className = "w" + (w.em ? " em" : ""); sp.id = "w" + no + "_" + j; sp.textContent = w.w;
            div.appendChild(sp);
          });
          capRoot.appendChild(div);
          tl.set(div, { opacity: 1 }, S[i]);
          b.words.forEach((w, j) => {
            const id = "#w" + no + "_" + j;
            const t0 = S[i] + w.ws, t1 = t0 + w.wd;
            if (w.em) {
              tl.fromTo(id, { opacity: 0, y: 26, scale: 1.32, rotation: -3 },
                { opacity: 1, y: 0, scale: 1, rotation: 0, duration: 0.24, ease: "back.out(2)" }, t0);
            } else {
              tl.fromTo(id, { opacity: 0, y: 24, scale: 0.9 },
                { opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(1.8)" }, t0);
            }
            tl.set(id, { backgroundColor: LIME, color: INK }, t0);
            tl.set(id, { backgroundColor: "rgba(0,0,0,0)", color: base }, t1);
          });
          tl.to(div, { opacity: 0, duration: 0.16, ease: "power1.in" }, S[i] + L[i] - 0.16);
        });

        /* ---------- init ---------- */
        gsap.set("#cam", { scale: 1.035, x: 0, y: 0 });
        gsap.set("#bar", { scaleX: 0, scaleY: 0.045 });
        gsap.set("#dotC", { x: 84 - 17, y: 763 - 17 });

        const cG = { v: 0 }, cS = { v: 300 };

        /* ================= BEAT 1 : hook ================= */
        tl.to("#cam", { scale: 1, duration: 1.8, ease: "power1.out" }, TS(1, 0.08));
        tl.fromTo("#gajiWord", { opacity: 0, y: -110, scale: 1.26, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, y: 0, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.42, ease: "power4.out" }, TS(1, 0.16));
        const gOut = S[0] + DUR(1) * 0.78;
        tl.to("#gajiWord", { y: -150, opacity: 0, scale: 0.86, duration: 0.32, ease: "power2.in" }, gOut);
        tl.set("#bar", { opacity: 1 }, gOut + 0.16);
        tl.fromTo("#bar", { scaleX: 0 }, { scaleX: 1, duration: 0.46, ease: "power3.out" }, gOut + 0.18);

        /* ================= BEAT 2 : total ================= */
        tl.to("#bar", { scaleY: 1, duration: 0.4, ease: "power3.out" }, TS(2, 0.04));
        tl.fromTo("#numRow", { opacity: 0, clipPath: "inset(100% 0% 0% 0%)" },
          { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, TS(2, 0.12));
        tl.fromTo("#labGaji", { opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.22 }, TS(2, 0.16));
        tl.fromTo(cG, { v: 0 }, { v: 3000, duration: 0.9, ease: "power3.out",
          onUpdate: () => odoLead(colsG, q('#nGaji'), cG.v, 190), immediateRender: false }, WT(2, "tiga", 0.3) - 0.05);

        /* ================= BEATS 3-8 : six bowls ================= */
        const bowls = [
          { i: 3, seg: "#seg1", cut: "#cut1", row: "#row1", from: 3000, to: 1800, amt: "seribu", rollDur: 0.72 },
          { i: 4, seg: "#seg2", cut: "#cut2", row: "#row2", from: 1800, to: 1200, amt: "enam", rollDur: 0.62 },
          { i: 5, seg: "#seg3", cut: "#cut3", row: "#row3", from: 1200, to: 750, amt: "empat", rollDur: 0.62 },
          { i: 6, seg: "#seg4", cut: "#cut4", row: "#row4", from: 750, to: 450, amt: "tiga", rollDur: 0.62 },
          { i: 7, seg: "#seg5", cut: "#cut5", row: "#row5", from: 450, to: 150, amt: "tiga", rollDur: 0.62 },
          { i: 8, seg: "#seg6", cut: null, row: "#row6", from: 150, to: 0, amt: "seratus", rollDur: 0.62 }
        ];
        const ALLSEG = ["#seg1", "#seg2", "#seg3", "#seg4", "#seg5", "#seg6"];
        bowls.forEach(function (b) {
          const others = ALLSEG.filter(s => s !== b.seg);
          const lift = (b.seg === "#seg5") ? -24 : -16;
          tl.to(b.seg, { y: lift, duration: 0.24, ease: "power2.out" }, TS(b.i, 0.05));
          tl.to(others, { opacity: 0.2, duration: 0.22 }, TS(b.i, 0.07));
          if (b.seg === "#seg5") {
            tl.to("#seg5", { backgroundColor: LIME, duration: 0.24 }, TS(b.i, 0.05));
            tl.fromTo("#row5plate", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.32, ease: "power3.out" }, TS(b.i, 0.16));
          }
          if (b.cut) {
            tl.fromTo(b.cut, { scaleY: 0, opacity: 0 }, { scaleY: 1, opacity: 1, duration: 0.24, ease: "power3.out" }, TS(b.i, 0.18));
          }
          tl.fromTo(b.row, { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.26, ease: "power2.out" }, TS(b.i, 0.14));
          tl.fromTo(cG, { v: b.from }, { v: b.to, duration: b.rollDur, ease: "power2.out",
            onUpdate: () => odoLead(colsG, q('#nGaji'), cG.v, 190), immediateRender: false }, WT(b.i, b.amt, 1.2) - 0.08);
          tl.to(b.seg, { y: 0, duration: 0.24, ease: "power2.inOut" }, END(b.i) - 0.32);
          tl.to(others, { opacity: 1, duration: 0.22 }, END(b.i) - 0.3);
        });

        /* beat 3 extra: label swap to BAKI */
        tl.fromTo("#labBaki", { opacity: 0 }, { opacity: 1, duration: 0.2 }, TS(3, 0.4));
        tl.to("#labGaji", { opacity: 0, duration: 0.2 }, TS(3, 0.4));

        /* beat 8 extra: RM0 */
        const zT = WT(8, "seratus", 1.2) + 0.78;
        tl.to("#numRow", { opacity: 0, duration: 0.18 }, zT);
        tl.fromTo("#zero", { opacity: 0, scale: 1.12 }, { opacity: 1, scale: 1, duration: 0.26, ease: "power3.out" }, zT + 0.02);

        /* ================= BEAT 9 : recap ================= */
        tl.to("#cam", { scale: 1.02, duration: 1.2, ease: "power1.inOut" }, S[8] + 0.02);
        tl.to(qa(".row"), { borderBottomColor: "rgba(17,17,17,0.85)", duration: 0.3, stagger: 0.05 }, S[8] + 0.05);
        tl.fromTo("#labDiv", { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.26 }, WT(9, "Sekarang", 0.9) - 0.18);
        tl.to(ALLSEG, { y: -6, duration: 0.12, yoyo: true, repeat: 1, stagger: 0.05, ease: "power1.out" }, WT(9, "tiap", 1.5) - 0.1);

        /* ================= BEAT 10 : dark, baki = 0 ================= */
        tl.to(["#numRow", "#zero", "#labBaki", "#labDiv", "#bar", "#ledger", "#row5plate", "#gajiWord", "#subBar", "#tagAuto"],
          { opacity: 0, duration: 0.24 }, TS(10, 0.0));
        tl.fromTo("#wipeD", { clipPath: "inset(0% 0% 0% 100%)", opacity: 1 },
          { clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power3.inOut" }, TS(10, 0.0));
        tl.set("#wipeD", { opacity: 0 }, TS(10, 0.64));
        tl.to("#bg", { backgroundColor: INK, duration: 0.16 }, TS(10, 0.42));
        tl.to(["#ruleTop", "#ruleBottom"], { stroke: PAPER, duration: 0.16 }, TS(10, 0.42));
        tl.to("#gridG", { stroke: PAPER, opacity: 0.14, duration: 0.16 }, TS(10, 0.42));
        tl.to(qa(".hdr"), { color: PAPER, duration: 0.16 }, TS(10, 0.42));
        tl.to("#cam", { scale: 1.03, duration: 2.2, ease: "power1.inOut" }, TS(10, 0.1));
        tl.fromTo("#labSisa", { opacity: 0 }, { opacity: 1, duration: 0.22 }, TS(10, 0.52));
        tl.fromTo("#numRow2", { opacity: 0, clipPath: "inset(100% 0% 0% 0%)" },
          { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, TS(10, 0.52));
        tl.fromTo("#limeBlock", { opacity: 0 }, { opacity: 1, duration: 0.24 }, TS(10, 0.56));
        const kT = WT(10, "kosong", 2.2);
        tl.fromTo(cS, { v: 300 }, { v: 0, duration: 0.95, ease: "power2.inOut",
          onUpdate: () => odoLead(colsS, q('#nSisa'), cS.v, 220), immediateRender: false }, kT - 1.02);
        tl.to("#limeBlock", { scaleX: 0, duration: 0.95, ease: "power2.inOut" }, kT - 1.02);
        tl.fromTo("#labSisa2", { opacity: 0 }, { opacity: 1, duration: 0.25 }, kT - 0.95);
        tl.fromTo("#kosong", { opacity: 0, scale: 1.3, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.36, ease: "power4.out" }, kT - 0.04);

        /* ================= BEAT 11 : swap order ================= */
        tl.to(["#labSisa", "#numRow2", "#limeBlock", "#kosong", "#labSisa2"], { opacity: 0, duration: 0.2 }, TS(11, 0.0));
        tl.fromTo("#wipeL", { clipPath: "inset(0% 100% 0% 0%)", opacity: 1 },
          { clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power2.inOut" }, TS(11, 0.0));
        tl.set("#wipeL", { opacity: 0 }, TS(11, 0.58));
        tl.to("#bg", { backgroundColor: PAPER, duration: 0.16 }, TS(11, 0.34));
        tl.to(["#ruleTop", "#ruleBottom"], { stroke: INK, duration: 0.16 }, TS(11, 0.34));
        tl.to("#gridG", { stroke: INK, opacity: 0.10, duration: 0.16 }, TS(11, 0.34));
        tl.to(qa(".hdr"), { color: INK, duration: 0.16 }, TS(11, 0.34));
        tl.to("#cam", { scale: 1.0, duration: 0.7, ease: "power2.inOut" }, TS(11, 0.03));
        const aT = WT(11, "auto-transfer", 2.0);
        tl.set("#bar", { opacity: 1 }, TS(11, 0.5));
        tl.to("#seg5", { y: -58, duration: 0.2, ease: "power2.out" }, aT - 0.1);
        tl.to("#seg5", { x: -795.6, duration: 0.72, ease: "power2.inOut" }, aT + 0.08);
        tl.to(["#seg1", "#seg2", "#seg3", "#seg4"], { x: 93.6, duration: 0.72, ease: "power2.inOut" }, aT + 0.08);
        tl.to("#seg5", { y: 0, duration: 0.24, ease: "back.out(1.6)" }, aT + 0.78);
        tl.fromTo("#tagAuto", { opacity: 0, y: 14, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(1.8)" }, aT + 0.94);
        tl.fromTo("#subBar", { opacity: 0, x: -14 }, { opacity: 1, x: 0, duration: 0.28 }, WT(11, "dua", 3.4) - 0.12);
        tl.to("#cam", { scale: 1.02, duration: 1.4, ease: "power1.inOut" }, TS(11, 0.6));

        /* ================= BEAT 12 : end card ================= */
        tl.to(["#bar", "#tagAuto", "#subBar"], { opacity: 0, duration: 0.26 }, TS(12, 0.0));
        tl.to("#cam", { scale: 1.035, duration: 1.4, ease: "power1.out" }, TS(12, 0.05));
        tl.fromTo("#endT1", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.38, ease: "power3.out" }, TS(12, 0.06));
        tl.fromTo("#endT2", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.38, ease: "power3.out" }, TS(12, 0.18));
        tl.fromTo("#endPlate", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.32, ease: "power3.out" }, TS(12, 0.32));
        tl.fromTo("#dotC", { opacity: 0, scale: 0 }, { opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)" }, TS(12, 0.3));
        tl.fromTo("#endBrand", { opacity: 0, x: -18 }, { opacity: 1, x: 0, duration: 0.34 }, TS(12, 0.44));
        tl.fromTo(["#endL1", "#endL2", "#endL3"], { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.28, stagger: 0.08 }, TS(12, 0.52));

        tl.set({}, {}, T.total);
        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>