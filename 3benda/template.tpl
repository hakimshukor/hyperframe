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

      #hdrL, #hdrR { position: absolute; top: 54px; font-size: 21px; font-weight: 900; letter-spacing: 0.2em; z-index: 24; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }

      /* hero card — one continuous object */
      #hero { position: absolute; left: 72px; top: 250px; width: 936px; height: 760px; background: #FFFFFF; border: 3px solid #111111; z-index: 6; opacity: 0; }
      #heroTab { position: absolute; left: 876px; top: 250px; width: 132px; height: 132px; background: #D7FF00; z-index: 9; opacity: 0; }
      #titleArea { position: absolute; left: 44px; top: 152px; width: 848px; z-index: 10; }
      .tA { font-size: 126px; font-weight: 900; letter-spacing: -0.05em; line-height: 0.96; text-transform: uppercase; }
      .tB { font-size: 62px; font-weight: 900; letter-spacing: -0.03em; line-height: 1.06; text-transform: uppercase; margin-top: 24px; }
      .tw { display: inline-block; padding: 2px 8px; margin: 2px 2px; border-radius: 10px; opacity: 0; }

      .chip { position: absolute; width: 78px; height: 78px; line-height: 78px; text-align: center; background: #D7FF00; color: #111111;
        font-size: 38px; font-weight: 900; letter-spacing: -0.02em; z-index: 26; opacity: 0; }
      #c1 { left: 110px; top: 286px; } #c2 { left: 200px; top: 286px; } #c3 { left: 290px; top: 286px; }

      /* beat 1 — emergency fund block */
      #block { position: absolute; left: 260px; top: 380px; width: 710px; height: 500px; background: #111111; z-index: 12; opacity: 0; transform-origin: 0% 0%; }
      #lockSvg { position: absolute; inset: 0; z-index: 13; pointer-events: none; opacity: 0; }
      #invCard { position: absolute; left: 70px; top: 640px; width: 150px; height: 112px; background: #FFFFFF; border: 4px solid #111111; z-index: 14; opacity: 0; }
      #invTab { position: absolute; right: 0; top: 0; width: 40px; height: 40px; background: #D7FF00; }
      #invTxt { position: absolute; left: 10px; bottom: 8px; font-size: 20px; font-weight: 900; letter-spacing: 0.04em; }

      /* labels + highlight plates */
      .lab { position: absolute; left: 110px; top: 196px; font-size: 30px; font-weight: 900; letter-spacing: 0.12em; z-index: 23; opacity: 0; }
      .hl { position: absolute; left: 110px; top: 1044px; background: #D7FF00; color: #111111; font-size: 46px; font-weight: 900;
        letter-spacing: -0.01em; padding: 20px 26px 22px; z-index: 23; opacity: 0; }

      /* beat 2/3 — target */
      #tgtSvg { position: absolute; inset: 0; z-index: 8; pointer-events: none; }
      #tgtSvg circle { opacity: 0; }
      .tag { position: absolute; left: 580px; background: #FFFFFF; border: 4px solid #111111; padding: 14px 26px 16px;
        font-size: 44px; font-weight: 900; letter-spacing: -0.01em; z-index: 20; opacity: 0; }
      #tg1 { top: 430px; } #tg2 { top: 552px; } #tg3 { top: 674px; }

      /* beat 4/5 — ruler, marker, trail */
      #ruler { position: absolute; left: 60px; top: 780px; width: 960px; height: 10px; background: #111111; transform-origin: left center; z-index: 14; opacity: 0; }
      #ticks { position: absolute; left: 60px; top: 790px; width: 960px; height: 34px; z-index: 14; opacity: 0;
        background-image: repeating-linear-gradient(90deg, #111111 0 4px, transparent 4px 60px); }
      #trail { position: absolute; left: 60px; top: 776px; width: 960px; height: 18px; background: #D7FF00; transform-origin: left center; z-index: 11; opacity: 0; }
      #marker { position: absolute; left: 60px; top: 696px; width: 56px; height: 120px; background: #D7FF00; z-index: 16; opacity: 0; }
      #word5 { position: absolute; left: 72px; top: 400px; font-size: 140px; font-weight: 900; letter-spacing: -0.05em; line-height: 0.96; z-index: 18; opacity: 0; }
      #word5 span { display: inline-block; } #w5b { margin-left: 0.17em; }
      #sub5 { position: absolute; left: 72px; top: 600px; font-size: 42px; font-weight: 900; letter-spacing: 0.03em; z-index: 18; opacity: 0; }

      /* beat 6 — checklist card */
      #hdrBar { position: absolute; left: 72px; top: 250px; width: 936px; height: 130px; background: #D7FF00; transform-origin: left center; z-index: 7; opacity: 0; }
      #decide { position: absolute; left: 110px; top: 470px; font-size: 112px; font-weight: 900; letter-spacing: -0.04em; line-height: 0.98; z-index: 10; opacity: 0; }
      #anchorBlock { position: absolute; left: 110px; top: 838px; width: 320px; height: 96px; background: #111111; z-index: 10; opacity: 0; }
      #anchorBar { position: absolute; left: 46px; top: 42px; width: 228px; height: 12px; background: #D7FF00; }

      /* verbatim karaoke captions — word-by-word, lime highlight on the active word */
      #caption { position: absolute; left: 72px; top: 1310px; width: 936px; z-index: 44;
        font-size: 40px; font-weight: 800; line-height: 1.2; letter-spacing: -0.012em; color: #111111; text-wrap: balance; }
      #caption .cap { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      #caption .w { display: inline-block; padding: 2px 7px; margin: 3px 3px 3px 0; border-radius: 8px; color: inherit; opacity: 0; }
      #caption .w.em { font-size: 1.18em; padding: 0 10px; }

      /* end card */
      #end { position: absolute; inset: 0; background: #111111; z-index: 30; opacity: 0; }
      #endBar { position: absolute; left: 72px; top: 190px; width: 936px; height: 150px; background: #D7FF00; transform-origin: left center; z-index: 31; opacity: 0; }
      #endCta { position: absolute; left: 100px; top: 212px; width: 880px; font-size: 46px; font-weight: 900; letter-spacing: -0.01em; line-height: 1.14; color: #111111; z-index: 32; }
      .cw { display: inline-block; padding: 2px 8px; margin: 2px 3px; border-radius: 8px; opacity: 0; }
      #endCaps { position: absolute; left: 72px; top: 420px; font-size: 30px; font-weight: 900; letter-spacing: 0.18em; color: #FFFFFF; z-index: 32; opacity: 0; }
      #endRule { position: absolute; left: 72px; top: 486px; width: 936px; height: 4px; background: #D7FF00; transform-origin: left center; z-index: 32; opacity: 0; }
      #endDis { position: absolute; left: 72px; top: 530px; width: 936px; font-size: 29px; font-weight: 600; line-height: 1.42; color: rgba(255,255,255,0.9); z-index: 32; opacity: 0; }
      #endSrc { position: absolute; left: 72px; top: 760px; font-size: 22px; font-weight: 700; letter-spacing: 0.04em; color: rgba(255,255,255,0.55); z-index: 32; opacity: 0; }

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
      <div id="hdrL">3 BENDA SEBELUM INVEST</div>
      <div id="hdrR">2027</div>

      <div id="hero">
        <div id="titleArea">
          <div class="tA" id="lnA"></div>
          <div class="tB" id="lnB"></div>
          <div class="tB" id="lnC"></div>
          <div class="tB" id="lnD"></div>
        </div>
      </div>
      <div id="heroTab"></div>

      <div class="chip" id="c1">01</div>
      <div class="chip" id="c2">02</div>
      <div class="chip" id="c3">03</div>

      <div id="block"></div>
      <svg id="lockSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
        <g fill="none" stroke="#D7FF00" stroke-width="16" stroke-linecap="round" stroke-linejoin="round">
          <path id="lkShackle" d="M 555 600 L 555 556 A 60 60 0 0 1 675 556 L 675 600" />
          <rect id="lkBody" x="505" y="600" width="220" height="176" rx="24" />
        </g>
        <circle id="lkKey" cx="615" cy="672" r="20" fill="#D7FF00" />
        <rect id="lkStem" x="607" y="678" width="16" height="44" rx="8" fill="#D7FF00" />
      </svg>
      <div id="invCard"><div id="invTab"></div><div id="invTxt">INVEST</div></div>

      <div class="lab" id="lab1">01 · DUIT KECEMASAN</div>
      <div class="lab" id="lab2">02 · TARGET</div>
      <div class="lab" id="lab3">03 · TEMPOH MASA</div>

      <svg id="tgtSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
        <circle id="ring1" cx="540" cy="630" r="212" fill="none" stroke="#111111" stroke-width="10" />
        <circle id="ring2" cx="540" cy="630" r="146" fill="none" stroke="#111111" stroke-width="10" />
      </svg>

      <div class="tag" id="tg1">RUMAH</div>
      <div class="tag" id="tg2">PENDIDIKAN</div>
      <div class="tag" id="tg3">HARI TUA</div>

      <div id="ruler"></div>
      <div id="ticks"></div>
      <div id="trail"></div>
      <div id="marker"></div>
      <div id="word5"><span>LONG</span><span id="w5b">TERM</span></div>
      <div id="sub5">UNIT TRUST PERLUKAN MASA</div>

      <div id="hdrBar"></div>
      <div id="decide">KAU&nbsp;YANG<br>DECIDE&nbsp;DULU</div>
      <div id="anchorBlock"><div id="anchorBar"></div></div>

      <div class="hl" id="hl1">KENA ADA DULU · JANGAN SENTUH</div>
      <div class="hl" id="hl2">KENA ADA TARGET</div>
      <div class="hl" id="hl3">BERAPA LAMA?</div>

      <div id="caption"></div>

      <div id="end">
        <div id="endBar"></div>
        <div id="endCta"></div>
        <div id="endCaps">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endRule"></div>
        <div id="endDis">Educational purpose only, bukan cadangan beli/jual. Harga unit &amp; distribution boleh naik atau turun. Caj dan kos boleh affect return. Baca prospectus/PHS dan faham risiko.</div>
        <div id="endSrc">Rujukan: PIDM (9 Sep 2023) · SC InvestSmart</div>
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
        const norm = s => String(s).toLowerCase().replace(/[^\w%]/g, "");

        // Word-anchored cue helper: absolute film time when beat i SPOKE `target`.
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

        const tl = gsap.timeline({ paused: true });
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: TIMING.total, ease: "none" }, 0);

        // ---- verbatim kinetic captions (beats 1..6; beat 0 and end card carry their own type) ----
        const capRoot = q("#caption");
        B.forEach((b, i) => {
          if (i === 0 || i === B.length - 1 || !b.words || !b.words.length) return;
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

        // ---- beat 0: hero card rises, title kinetic typography on the card ----
        tl.fromTo("#hero", { opacity: 0, y: 120 }, { opacity: 1, y: 0, duration: 0.6, ease: "power3.out" }, 0.03);
        tl.fromTo("#heroTab", { opacity: 0, y: -90 }, { opacity: 1, y: 0, duration: 0.5, ease: "back.out(1.8)" }, 0.12);
        const hosts = [q("#lnA"), q("#lnB"), q("#lnC"), q("#lnD")];
        const bounds = [2, 5, 7, 10];
        B[0].words.forEach((w, j) => {
          const sp = el("span", "tw", w.w);
          sp.id = "tw" + j;
          let ln = 0;
          while (ln < bounds.length - 1 && j >= bounds[ln]) ln++;
          hosts[ln].appendChild(sp);
          const t0 = S(0) + w.ws, t1 = t0 + w.wd;
          tl.fromTo("#tw" + j, { opacity: 0, y: 26, scale: 0.92 },
            { opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "power2.out", immediateRender: false }, t0);
          tl.set("#tw" + j, { backgroundColor: INK, color: LIME }, t0);
          if (norm(w.w) === "2027") {
            tl.set("#tw" + j, { backgroundColor: LIME, color: INK }, t1);
          } else {
            tl.set("#tw" + j, { backgroundColor: "rgba(0,0,0,0)", color: INK }, t1);
          }
        });
        ["sebelum", "invest", "2027"].forEach((w, k) => {
          const t = clampBeat(WT(0, w, 0.5 + 0.3 * k) + 0.05, 0);
          tl.fromTo("#c" + (k + 1), { opacity: 0, scale: 0.4 },
            { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2.4)", immediateRender: false }, t);
        });
        tl.to("#titleArea", { opacity: 0, duration: 0.16, ease: "power1.in" }, E(0) - 0.18);

        // ---- beat 1: chip 01 expands into the emergency-fund block ----
        tl.set("#block", { opacity: 1, x: -150, y: -94, scaleX: 78 / 710, scaleY: 78 / 500 }, S(1) + 0.02);
        tl.to("#block", { x: 0, y: 0, scaleX: 1, scaleY: 1, duration: 0.5, ease: "power3.inOut" }, S(1) + 0.02);
        tl.to("#hero", { opacity: 0, duration: 0.25, ease: "power1.in" }, S(1) + 0.04);
        tl.to("#heroTab", { opacity: 0, duration: 0.2 }, S(1) + 0.04);
        tl.set("#lab1", { opacity: 1 }, S(1) + 0.2);

        const dash = (id) => {
          const e = q(id);
          const len = e.getTotalLength();
          e.style.strokeDasharray = len;
          e.style.strokeDashoffset = len;
          return e;
        };
        const lkS = dash("#lkShackle"), lkB = dash("#lkBody");
        tl.set("#lockSvg", { opacity: 1 }, S(1) + 0.4);
        tl.to(lkS, { strokeDashoffset: 0, duration: 0.45, ease: "power2.inOut" }, S(1) + 0.4);
        tl.to(lkB, { strokeDashoffset: 0, duration: 0.5, ease: "power2.inOut" }, S(1) + 0.72);
        tl.fromTo("#lkKey", { opacity: 0, scale: 0.2, svgOrigin: "615 672" },
          { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2.6)", immediateRender: false }, WT(1, "dulu", 3.2) + 0.05);
        tl.fromTo("#lkStem", { opacity: 0, scale: 0.2, svgOrigin: "615 700" },
          { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2.6)", immediateRender: false }, WT(1, "dulu", 3.2) + 0.11);

        tl.set("#invCard", { opacity: 1, x: -320 }, S(1) + 0.85);
        tl.to("#invCard", { x: 0, duration: 0.95, ease: "power4.out" }, S(1) + 0.9);
        tl.fromTo("#hl1", { opacity: 0, y: 26, scale: 0.94 },
          { opacity: 1, y: 0, scale: 1, duration: 0.26, ease: "back.out(1.8)", immediateRender: false }, WT(1, "dulu", 3.2) + 0.15);

        // ---- beat 2: block folds back, tab becomes target centre ----
        tl.to("#block", { x: -150, y: -94, scaleX: 78 / 710, scaleY: 78 / 500, duration: 0.45, ease: "power3.inOut" }, S(2) + 0.02);
        tl.set("#block", { opacity: 0 }, S(2) + 0.48);
        tl.to("#lockSvg", { opacity: 0, duration: 0.2 }, S(2) + 0.02);
        tl.to("#invCard", { x: -320, duration: 0.45, ease: "power2.in" }, S(2) + 0.02);
        tl.set("#invCard", { opacity: 0 }, S(2) + 0.48);
        tl.set("#lab1", { opacity: 0 }, S(2) + 0.05);
        tl.set("#hl1", { opacity: 0 }, S(2) + 0.05);
        tl.to("#hero", { opacity: 1, duration: 0.25 }, S(2) + 0.3);
        tl.fromTo("#heroTab", { opacity: 0 }, { opacity: 1, duration: 0.2 }, S(2) + 0.28);
        tl.to("#heroTab", { x: -402, y: 314, scale: 0.5, duration: 0.5, ease: "power3.inOut" }, S(2) + 0.35);

        ["#ring1", "#ring2"].forEach((id, k) => {
          const p = q(id);
          const len = p.getTotalLength();
          p.style.strokeDasharray = len;
          p.style.strokeDashoffset = len;
          const t = WT(2, "target", 0.6) + 0.15 + 0.28 * k;
          tl.set(id, { opacity: 1 }, t);
          tl.to(id, { strokeDashoffset: 0, duration: 0.55, ease: "power2.inOut" }, t);
        });
        tl.set("#lab2", { opacity: 1 }, S(2) + 0.2);
        tl.fromTo("#hl2", { opacity: 0, y: 26, scale: 0.94 },
          { opacity: 1, y: 0, scale: 1, duration: 0.26, ease: "back.out(1.8)", immediateRender: false }, WT(2, "jelas", L(2) * 0.7));

        // ---- beat 3: example tags pop out of the target centre ----
        [["#tg1", "rumah"], ["#tg2", "pendidikan"], ["#tg3", "hari"]].forEach((pair, k) => {
          const t = clampBeat(WT(3, pair[1], 0.6 + 0.5 * k), 3, 0.5);
          tl.fromTo(pair[0], { opacity: 0, x: -180, scale: 0.7 },
            { opacity: 1, x: 0, scale: 1, duration: 0.26, ease: "back.out(2.2)", immediateRender: false }, t);
        });
        tl.to("#tg1, #tg2, #tg3", { opacity: 0, x: -140, scale: 0.7, duration: 0.24, ease: "power2.in", stagger: 0.05 }, E(3) - 0.46);

        // ---- beat 4: target flattens into the timeline ruler ----
        tl.to("#hero", { opacity: 0, duration: 0.25 }, S(4) + 0.02);
        tl.to("#ring1, #ring2", { opacity: 0, duration: 0.2 }, S(4) + 0.02);
        tl.to("#heroTab", { opacity: 0, duration: 0.2 }, S(4) + 0.02);
        tl.set("#c1", { opacity: 0 }, S(4) + 0.02);
        tl.set("#c2", { opacity: 0 }, S(4) + 0.02);
        tl.set("#lab2", { opacity: 0 }, S(4) + 0.02);
        tl.set("#hl2", { opacity: 0 }, S(4) + 0.02);
        tl.to("#c3", { backgroundColor: INK, color: LIME, duration: 0.2 }, S(4) + 0.05);
        tl.set("#ruler", { opacity: 1, scaleX: 0 }, S(4) + 0.05);
        tl.to("#ruler", { scaleX: 1, duration: 0.55, ease: "power3.out" }, S(4) + 0.05);
        tl.fromTo("#ticks", { opacity: 0 }, { opacity: 0.5, duration: 0.35 }, S(4) + 0.35);
        tl.set("#lab3", { opacity: 1 }, S(4) + 0.2);
        tl.fromTo("#hl3", { opacity: 0, y: 26, scale: 0.94 },
          { opacity: 1, y: 0, scale: 1, duration: 0.26, ease: "back.out(1.8)", immediateRender: false }, WT(4, "berapa", L(4) * 0.6));

        // ---- beat 5: marker runs slowly along the ruler, trail fills behind it ----
        const tM = WT(5, "long", 0.5) + 0.1;
        const tEnd = clampBeat(E(5) - 0.22, 5, 0.25);
        const run = Math.max(tEnd - tM, 0.5);
        tl.fromTo("#word5", { opacity: 0, y: 34, scale: 0.94 },
          { opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(1.7)", immediateRender: false }, tM);
        tl.fromTo("#sub5", { opacity: 0, y: 18 },
          { opacity: 1, y: 0, duration: 0.26, ease: "power2.out", immediateRender: false }, WT(5, "take", L(5) * 0.7));
        tl.set("#marker", { opacity: 1, x: 0 }, tM);
        tl.set("#trail", { opacity: 1, scaleX: 0 }, tM);
        tl.to("#marker", { x: 904, duration: run, ease: "none" }, tM);
        tl.to("#trail", { scaleX: 1, duration: run, ease: "none" }, tM);

        // ---- beat 6: ruler compresses back into the checklist card ----
        tl.to("#ruler, #ticks, #trail, #marker, #word5, #sub5, #lab3, #hl3, #c3", { opacity: 0, duration: 0.2 }, S(6) + 0.02);
        tl.to("#hero", { opacity: 1, duration: 0.25 }, S(6) + 0.1);
        tl.set("#hdrBar", { opacity: 1, scaleX: 0 }, S(6) + 0.08);
        tl.to("#hdrBar", { scaleX: 1, duration: 0.4, ease: "power3.out" }, S(6) + 0.08);
        ["#c1", "#c2", "#c3"].forEach((id) => {
          tl.set(id, { backgroundColor: INK, color: LIME, opacity: 0, scale: 0.4 }, S(6) + 0.05);
        });
        [["#c1", "tiga"], ["#c2", "benda"], ["#c3", "ni"]].forEach((pair, k) => {
          const t = clampBeat(WT(6, pair[1], 0.3 + 0.35 * k) + 0.05, 6);
          tl.set(pair[0], { opacity: 1 }, t);
          tl.to(pair[0], { scale: 1, duration: 0.22, ease: "back.out(2.4)" }, t);
        });
        tl.fromTo("#decide", { opacity: 0, y: 34, scale: 0.96 },
          { opacity: 1, y: 0, scale: 1, duration: 0.32, ease: "back.out(1.7)", immediateRender: false },
          clampBeat(WT(6, "decide", L(6) * 0.35), 6));
        tl.fromTo("#anchorBlock", { opacity: 0, scale: 0.6 },
          { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2.2)", immediateRender: false },
          clampBeat(WT(6, "dulu", L(6) * 0.6), 6));

        // ---- beat 7: end card ----
        tl.to("#hero, #heroTab, #hdrBar, #decide, #anchorBlock, #hdrL, #hdrR", { opacity: 0, duration: 0.12 }, S(7) - 0.14);
        tl.set("#c1, #c2, #c3", { opacity: 0 }, S(7) - 0.12);
        tl.set("#end", { opacity: 1 }, S(7) + 0.02);
        tl.fromTo("#endBar", { opacity: 1, scaleX: 0 }, { opacity: 1, scaleX: 1, duration: 0.34, ease: "power3.out", immediateRender: false }, S(7) + 0.05);
        const ctaHost = q("#endCta");
        B[7].words.forEach((w, j) => {
          const sp = el("span", "cw", w.w);
          sp.id = "cw" + j;
          ctaHost.appendChild(sp);
          const t0 = S(7) + 0.12 + w.ws, t1 = t0 + w.wd;
          tl.fromTo("#cw" + j, { opacity: 0, y: 18 },
            { opacity: 1, y: 0, duration: 0.16, ease: "power2.out", immediateRender: false }, t0);
          tl.set("#cw" + j, { backgroundColor: INK, color: LIME }, t0);
          tl.set("#cw" + j, { backgroundColor: "rgba(0,0,0,0)", color: INK }, t1);
        });
        const tCard = S(7) + B[7].dur + 0.06;
        tl.fromTo("#endCaps", { opacity: 0 }, { opacity: 1, duration: 0.3 }, tCard);
        tl.fromTo("#endRule", { opacity: 1, scaleX: 0 }, { opacity: 1, scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }, tCard + 0.05);
        tl.fromTo("#endDis", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, tCard + 0.2);
        tl.fromTo("#endSrc", { opacity: 0 }, { opacity: 1, duration: 0.3 }, tCard + 0.35);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
