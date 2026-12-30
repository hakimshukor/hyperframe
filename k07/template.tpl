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
      html, body { width: 1080px; height: 1920px; overflow: hidden; background: #111111; font-family: "Archivo", "Helvetica Neue", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; color: #F7F7F2; background: #111111; }
      #bg { position: absolute; inset: 0; background: #111111; }
      #grain { position: absolute; inset: 0; z-index: 40; pointer-events: none; opacity: 0.05; background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>"); background-size: 240px 240px; }
      #gridSvg { position: absolute; inset: 0; z-index: 1; opacity: 0.8; }
      .hdr { position: absolute; top: 64px; font-size: 22px; font-weight: 800; letter-spacing: 0.22em; z-index: 20; color: rgba(247,247,242,0.78); }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; opacity: 0; }
      #progress { position: absolute; left: 72px; bottom: 70px; width: 936px; height: 4px; background: rgba(247,247,242,0.16); z-index: 50; }
      #progressFill { position: absolute; inset: 0; background: #D7FF00; transform-origin: left center; }

      .grp { opacity: 0; }
      .roller { position: absolute; left: 72px; width: 936px; height: 230px; overflow: hidden; }
      .rInner .rl { height: 230px; display: flex; align-items: center; font-size: 118px; font-weight: 900; letter-spacing: -0.04em; line-height: 1; white-space: nowrap; }

      /* 1-2 / 4 */
      #screenA { position: absolute; inset: 0; z-index: 4; }
      #kicker { position: absolute; left: 72px; top: 248px; font-size: 30px; font-weight: 800; letter-spacing: 0.16em; color: rgba(247,247,242,0.55); }
      #rollA { top: 300px; }
      #ulA { position: absolute; left: 72px; top: 560px; width: 936px; height: 8px; background: #D7FF00; transform-origin: left center; }
      #stampPow { position: absolute; left: 72px; top: 598px; font-size: 82px; font-weight: 900; letter-spacing: -0.02em; color: #D7FF00; opacity: 0; }
      #chips23 { position: absolute; left: 72px; top: 744px; display: flex; gap: 20px; }
      .chip { font-size: 30px; font-weight: 800; letter-spacing: 0.06em; border: 2px solid rgba(247,247,242,0.35); border-radius: 999px; padding: 12px 24px 13px; opacity: 0; }
      #lab554 { position: absolute; left: 72px; top: 630px; font-size: 34px; font-weight: 800; letter-spacing: 0.12em; color: #D7FF00; opacity: 0; }

      /* 3 */
      #screenB { position: absolute; inset: 0; z-index: 4; }
      #rollB { top: 360px; }
      #barBox { position: absolute; left: 72px; top: 720px; width: 936px; height: 200px; }
      #barTrack { position: absolute; left: 0; top: 0; width: 936px; height: 70px; border: 3px solid rgba(247,247,242,0.3); border-radius: 10px; overflow: hidden; }
      #barFill { position: absolute; left: 0; top: 0; width: 936px; height: 70px; background: #D7FF00; transform-origin: left center; }
      #pct100, #pct55 { position: absolute; right: 0; top: -50px; font-size: 36px; font-weight: 900; }
      #pct55 { opacity: 0; color: #D7FF00; }
      #sb2026 { position: absolute; left: 0; top: 92px; font-size: 30px; font-weight: 700; color: rgba(247,247,242,0.6); }
      #sb2046 { position: absolute; right: 0; top: 92px; font-size: 30px; font-weight: 700; color: rgba(247,247,242,0.6); }
      #barLabel { position: absolute; left: 0; top: 138px; font-size: 30px; font-weight: 800; letter-spacing: 0.14em; color: rgba(247,247,242,0.55); }

      /* 5 grid */
      #gridWrap { position: absolute; inset: 0; z-index: 4; }
      #gridCount { position: absolute; left: 72px; top: 226px; font-size: 64px; font-weight: 900; letter-spacing: -0.02em; color: #D7FF00; }
      #gridCount span { color: rgba(247,247,242,0.4); }
      #gridBox { position: absolute; left: 174px; top: 330px; width: 732px; height: 732px; }
      .gtile { position: absolute; width: 66px; height: 66px; background: #F7F7F2; border: 2px solid #F7F7F2; border-radius: 4px; }

      /* 6 bars */
      #barsWrap { position: absolute; left: 0; top: 320px; width: 1080px; height: 760px; z-index: 4; }
      #barBase { position: absolute; left: 72px; top: 700px; width: 936px; height: 4px; background: rgba(247,247,242,0.32); }
      #bar2026 { position: absolute; left: 190px; top: 400px; width: 220px; height: 300px; background: #F7F7F2; border-radius: 6px 6px 0 0; transform-origin: center bottom; }
      #bar2046 { position: absolute; left: 650px; top: 90px; width: 220px; height: 610px; background: #D7FF00; border-radius: 6px 6px 0 0; transform-origin: center bottom; }
      #v2026 { position: absolute; left: 178px; top: 336px; font-size: 54px; font-weight: 900; }
      #v2046 { position: absolute; left: 610px; top: 16px; font-size: 64px; font-weight: 900; color: #D7FF00; }
      #y2026 { position: absolute; left: 240px; top: 716px; font-size: 30px; font-weight: 700; color: rgba(247,247,242,0.6); }
      #y2046 { position: absolute; left: 706px; top: 716px; font-size: 30px; font-weight: 700; color: rgba(247,247,242,0.6); }
      #multBracket { position: absolute; left: 478px; top: 408px; font-size: 52px; font-weight: 900; color: #D7FF00; }

      /* 7 */
      #calcWrap, #calc2Wrap { position: absolute; left: 72px; top: 280px; width: 936px; height: 700px; border: 3px solid rgba(247,247,242,0.26); border-radius: 20px; z-index: 4; }
      #calcWrap > div, #calc2Wrap > div { position: absolute; }
      #L1 { left: 44px; top: 54px; font-size: 52px; font-weight: 800; white-space: nowrap; }
      #L2 { left: 44px; top: 136px; font-size: 104px; font-weight: 900; letter-spacing: -0.03em; color: #D7FF00; white-space: nowrap; }
      #L2s { font-size: 34px; font-weight: 800; color: rgba(247,247,242,0.75); letter-spacing: 0; }
      #chip7 { left: 44px; top: 286px; font-size: 28px; font-weight: 800; letter-spacing: 0.1em; color: #D7FF00; border: 2px solid rgba(215,255,0,0.55); border-radius: 999px; padding: 8px 18px; }
      #cbALab { left: 44px; top: 386px; font-size: 30px; font-weight: 800; }
      #cbA { left: 44px; top: 430px; width: 350px; height: 46px; background: #D7FF00; border-radius: 5px; transform-origin: left center; }
      #cbBLab { left: 44px; top: 510px; font-size: 30px; font-weight: 800; color: rgba(247,247,242,0.75); }
      #cbB { left: 44px; top: 554px; width: 420px; height: 46px; border: 2px solid rgba(247,247,242,0.45); border-radius: 5px; transform-origin: left center; }
      #cbNote { left: 44px; top: 628px; font-size: 24px; font-weight: 600; letter-spacing: 0.04em; color: rgba(247,247,242,0.45); }

      /* 8 */
      #q1 { left: 44px; top: 44px; font-size: 44px; font-weight: 800; color: rgba(247,247,242,0.75); white-space: nowrap; }
      #q1b { left: 44px; top: 102px; font-size: 76px; font-weight: 900; letter-spacing: -0.02em; white-space: nowrap; }
      #q2 { left: 44px; top: 216px; font-size: 54px; font-weight: 900; color: #D7FF00; }
      #q3 { left: 44px; top: 288px; font-size: 104px; font-weight: 900; letter-spacing: -0.035em; color: #D7FF00; white-space: nowrap; }
      #q4 { left: 44px; top: 442px; font-size: 32px; font-weight: 900; background: #D7FF00; color: #111111; border-radius: 8px; padding: 10px 20px 11px; letter-spacing: 0.04em; }
      #ghostOld { left: 44px; top: 552px; font-size: 40px; font-weight: 800; color: rgba(247,247,242,0.4); letter-spacing: 0.04em; }
      #ghostStrike { left: 44px; top: 574px; width: 260px; height: 5px; background: #D7FF00; transform-origin: left center; }

      /* 9 dials */
      #dialsWrap { position: absolute; left: 72px; top: 470px; width: 936px; height: 420px; z-index: 6; }
      .dial { position: absolute; left: 0; width: 936px; height: 110px; }
      .dlabel { position: absolute; left: 0; top: 20px; font-size: 44px; font-weight: 900; letter-spacing: 0.02em; }
      .dtrack { position: absolute; left: 430px; top: 42px; width: 400px; height: 10px; background: rgba(247,247,242,0.25); border-radius: 5px; }
      .dknob { position: absolute; top: 28px; width: 36px; height: 36px; border-radius: 50%; background: #D7FF00; box-shadow: 0 0 0 6px rgba(215,255,0,0.18); }

      /* 10 */
      #qOld { position: absolute; inset: 0; z-index: 5; }
      #qKick { position: absolute; left: 72px; top: 400px; font-size: 34px; font-weight: 900; letter-spacing: 0.18em; color: #D7FF00; }
      #qBig1 { position: absolute; left: 72px; top: 470px; font-size: 128px; font-weight: 900; letter-spacing: -0.04em; line-height: 1; white-space: nowrap; }
      #qBig2 { position: absolute; left: 72px; top: 610px; font-size: 104px; font-weight: 900; letter-spacing: -0.04em; line-height: 1; white-space: nowrap; }
      #strikeOld { position: absolute; left: 72px; top: 668px; width: 790px; height: 14px; background: #D7FF00; transform-origin: left center; }

      /* 11 */
      #qFields { position: absolute; inset: 0; z-index: 5; }
      .fld { position: absolute; left: 72px; width: 936px; height: 170px; border: 3px solid rgba(247,247,242,0.32); border-radius: 16px; }
      .flabel { position: absolute; left: 40px; top: 44px; font-size: 76px; font-weight: 900; letter-spacing: -0.02em; white-space: nowrap; }
      .cur { position: absolute; right: 44px; top: 48px; width: 22px; height: 72px; background: #D7FF00; }

      /* word-synced captions */
      #caps .cue { position: absolute; left: 72px; top: 1372px; width: 936px; opacity: 0; font-weight: 800; line-height: 1.08; letter-spacing: -0.02em; z-index: 12; }
      #caps .w { display: inline-block; padding: 2px 8px 4px; margin: 0 4px 6px 0; border-radius: 8px; line-height: 1.04; opacity: 0; }
      #caps .w.num { color: inherit; }

      /* end card */
      #end { position: absolute; inset: 0; z-index: 15; opacity: 0; background: #111111; }
      #endKick { position: absolute; left: 72px; top: 178px; font-size: 26px; font-weight: 800; letter-spacing: 0.24em; color: rgba(247,247,242,0.5); }
      #endHead { position: absolute; left: 72px; top: 280px; width: 936px; font-size: 112px; font-weight: 900; line-height: 0.98; letter-spacing: -0.04em; }
      #endHead .hl { color: #D7FF00; }
      #endCta { position: absolute; left: 72px; top: 748px; font-size: 42px; font-weight: 900; letter-spacing: 0.02em; background: #D7FF00; color: #111111; border-radius: 10px; padding: 16px 22px 18px; }
      #endSub { position: absolute; left: 72px; top: 852px; width: 936px; font-size: 27px; font-weight: 600; line-height: 1.3; color: rgba(247,247,242,0.88); }
      #endRule { position: absolute; left: 72px; top: 968px; width: 936px; height: 4px; background: #D7FF00; transform-origin: left center; }
      #endDis { position: absolute; left: 72px; top: 1020px; width: 936px; font-size: 27px; font-weight: 500; line-height: 1.38; color: rgba(247,247,242,0.72); }
      #endNote { position: absolute; left: 72px; bottom: 120px; font-size: 22px; font-weight: 700; letter-spacing: 0.14em; color: rgba(247,247,242,0.42); }

      #gridCount, #v2026, #v2046, #y2026, #y2046, #multBracket,
      #L1, #L2, #chip7, #cbALab, #cbBLab, #cbNote,
      #q1, #q1b, #q2, #q3, #q4, #ghostOld,
      #qKick, #qBig1, #qBig2, #strikeOld,
      #kicker, #rollA, #rollB { opacity: 0; }
      .gtile { opacity: 0; }
      .dial { opacity: 0; }
      #bar2026, #bar2046 { transform: scaleY(0); transform-origin: center bottom; }
      #barFill, #cbA, #cbB, #ghostStrike, #ulA { transform: scaleX(0); transform-origin: left center; }
      #strikeOld { transform: scaleX(0); transform-origin: left center; }
      #endKick, #endHead, #endCta, #endDis, #endNote { opacity: 0; }
      #endRule { opacity: 0; transform: scaleX(0); transform-origin: left center; }
      #qFields .fld { opacity: 0; }
      #qFields .cur { opacity: 1; }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="118.00" data-width="1080" data-height="1920">
      <div id="bg"></div>
      <svg id="gridSvg" width="1080" height="1920" viewBox="0 0 1080 1920" xmlns="http://www.w3.org/2000/svg">
        <g stroke="#F7F7F2" stroke-opacity="0.07" stroke-width="1.2" fill="none">
          <line x1="72" y1="124" x2="72" y2="1846"/><line x1="228" y1="124" x2="228" y2="1846"/>
          <line x1="384" y1="124" x2="384" y2="1846"/><line x1="540" y1="124" x2="540" y2="1846"/>
          <line x1="696" y1="124" x2="696" y2="1846"/><line x1="852" y1="124" x2="852" y2="1846"/>
          <line x1="1008" y1="124" x2="1008" y2="1846"/>
        </g>
        <line x1="72" y1="108" x2="1008" y2="108" stroke="#F7F7F2" stroke-opacity="0.15" stroke-width="2"/>
        <line x1="72" y1="1846" x2="1008" y2="1846" stroke="#F7F7F2" stroke-opacity="0.15" stroke-width="2"/>
      </svg>
      <div class="hdr" id="hdrL">K07 · BERSARA</div>
      <div class="hdr" id="hdrR">CONTOH / ANDAIAN</div>

      <div id="screenA" class="grp">
        <div id="kicker">BERSARA · 20 TAHUN</div>
        <div class="roller" id="rollA">
          <div class="rInner">
            <div class="rl" style="color:#F7F7F2">RM1,000,000</div>
            <div class="rl" style="color:#D7FF00">±RM554,000</div>
          </div>
        </div>
        <div id="ulA"></div>
        <div id="stampPow">÷ 1.03²⁰</div>
        <div id="chips23"><div class="chip">3% SETAHUN</div><div class="chip">20 TAHUN</div></div>
        <div id="lab554">KUASA BELI · 2046</div>
      </div>

      <div id="screenB" class="grp">
        <div class="roller" id="rollB">
          <div class="rInner">
            <div class="rl" style="color:#F7F7F2">RM100</div>
            <div class="rl" style="color:#D7FF00">±RM55.40</div>
          </div>
        </div>
        <div id="barBox">
          <div id="barTrack"><div id="barFill"></div></div>
          <div id="pct100">100%</div>
          <div id="pct55">55.40%</div>
          <div id="sb2026">2026</div>
          <div id="sb2046">2046</div>
          <div id="barLabel">KUASA BELI</div>
        </div>
      </div>

      <div id="gridWrap" class="grp">
        <div id="gridCount">55 <span>/ 100</span></div>
        <div id="gridBox"></div>
      </div>

      <div id="barsWrap" class="grp">
        <div id="barBase"></div>
        <div id="bar2026"></div>
        <div id="bar2046"></div>
        <div id="v2026">RM4,000</div>
        <div id="v2046">±RM7,224</div>
        <div id="y2026">HARI NI</div>
        <div id="y2046">2046</div>
        <div id="multBracket">×1.81</div>
      </div>

      <div id="calcWrap" class="grp">
        <div id="L1">RM1,000,000 × 4% ÷ 12</div>
        <div id="L2">= ±RM3,333 <span id="L2s">/ BULAN</span></div>
        <div id="chip7">NILAI HARI NI</div>
        <div id="cbALab">±RM3,333 / BULAN</div>
        <div id="cbA"></div>
        <div id="cbBLab">RM4,000 / BULAN (YANG KAU NAK)</div>
        <div id="cbB"></div>
        <div id="cbNote">CONTOH: 4% SETAHUN ÷ 12. BUKAN JANJI.</div>
      </div>

      <div id="calc2Wrap" class="grp">
        <div id="q1">RM4,000 × 12 ÷ 4% =</div>
        <div id="q1b">RM1.2 JUTA</div>
        <div id="q2">× 1.81</div>
        <div id="q3">= ±RM2.17 JUTA</div>
        <div id="q4">RINGGIT 2046</div>
        <div id="ghostOld">RM1 JUTA TADI</div>
        <div id="ghostStrike"></div>
      </div>

      <div id="dialsWrap" class="grp">
        <div class="dial" style="top:0px"><div class="dlabel">INFLASI</div><div class="dtrack"></div><div class="dknob" style="left:470px"></div></div>
        <div class="dial" style="top:130px"><div class="dlabel">PULANGAN</div><div class="dtrack"></div><div class="dknob" style="left:620px"></div></div>
        <div class="dial" style="top:260px"><div class="dlabel">UMUR BERSARA</div><div class="dtrack"></div><div class="dknob" style="left:540px"></div></div>
      </div>

      <div id="qOld" class="grp">
        <div id="qKick">SOALAN BETUL</div>
        <div id="qBig1">RM1 JUTA</div>
        <div id="qBig2">CUKUP KE TAK?</div>
        <div id="strikeOld"></div>
      </div>

      <div id="qFields" class="grp">
        <div class="fld" style="top:360px"><div class="flabel">GAYA HIDUP APA?</div><div class="cur"></div></div>
        <div class="fld" style="top:554px"><div class="flabel">BILA?</div><div class="cur"></div></div>
        <div class="fld" style="top:748px"><div class="flabel">BERAPA LAMA?</div><div class="cur"></div></div>
      </div>

      <div id="caps"></div>

      <div id="end">
        <div id="endKick">K07 · BERSARA</div>
        <div id="endHead">KIRA ANGKA<br>KAU <span class="hl">SENDIRI</span><br>DULU</div>
        <div id="endCta">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endSub">So kau kira angka kau sendiri dulu ikut gaya hidup kau,<br>umur bersara kau, dan berapa lama kau nak duit tu bertahan.<br>Pastu jangan lupa like, comment, share dan follow tau.</div>
        <div id="endRule"></div>
        <div id="endDis">Angka ialah contoh andaian (inflasi 3% setahun, keluaran 4% setahun, 20 tahun), bukan ramalan atau janji pulangan. Educational purpose only, bukan nasihat pelaburan peribadi. Harga unit dan distribution boleh naik atau turun. Caj dan kos boleh affect return. Baca prospectus/PHS dan faham risiko.</div>
        <div id="endNote">EDUKASI KEWANGAN · BUKAN NASIHAT PERIBADI</div>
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
        const qa = s => Array.from(document.querySelectorAll(s));
        const tl = gsap.timeline({ paused: true });

        // --- generated 10x10 tile grid -------------------------------------
        const gb = q("#gridBox");
        for (let i = 0; i < 100; i++) {
          const t = document.createElement("div");
          t.className = "gtile";
          t.style.left = ((i % 10) * 74) + "px";
          t.style.top = (Math.floor(i / 10) * 74) + "px";
          gb.appendChild(t);
        }

        // --- progress --------------------------------------------------------
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: TIMING.total, ease: "none" }, 0);

        // --- word-synced captions (verbatim VO, numeral tokens) -------------
        const capsRoot = q("#caps");
        B.forEach((b, bi) => {
          if (!b.cues) return;
          b.cues.forEach((cue, ci) => {
            const div = document.createElement("div");
            div.className = "cue";
            div.style.fontSize = cue.size + "px";
            cue.words.forEach((w, j) => {
              const sp = document.createElement("span");
              sp.className = "w" + (w.num ? " num" : "");
              sp.id = "cw" + bi + "_" + ci + "_" + j;
              sp.textContent = w.w;
              div.appendChild(sp);
            });
            capsRoot.appendChild(div);
            const cs = S(bi) + cue.start;
            tl.set(div, { opacity: 1 }, cs);
            cue.words.forEach((w, j) => {
              const id = "#cw" + bi + "_" + ci + "_" + j;
              const t0 = cs + w.ws;
              tl.fromTo(id, { opacity: 0, y: 14, scale: 0.92 }, { opacity: 1, y: 0, scale: 1, duration: 0.16, ease: "power2.out", immediateRender: false }, t0);
              tl.set(id, { backgroundColor: "#D7FF00", color: "#111111" }, t0);
              tl.set(id, { backgroundColor: "rgba(0,0,0,0)", color: "#F7F7F2" }, t0 + w.wd);
            });
            const hideAt = ci < b.cues.length - 1 ? S(bi) + b.cues[ci + 1].start : E(bi) - 0.16;
            tl.set(div, { opacity: 0 }, hideAt);
          });
        });

        // --- word-time lookup: when a displayed token is spoken -------------
        function wt(bi, word, mode) {
          const b = B[bi];
          if (b && b.cues) {
            const target = word.replace(/[.,?!]/g, "").toLowerCase();
            for (const cue of b.cues) {
              for (const w of cue.words) {
                if (w.w.replace(/[.,?!]/g, "").toLowerCase() === target) {
                  const t0 = S(bi) + cue.start + w.ws;
                  return mode === "end" ? t0 + w.wd : t0;
                }
              }
            }
          }
          return null;
        }
        function wtOr(bi, word, mode, fallback) {
          const t = wt(bi, word, mode);
          return t === null ? fallback : t;
        }

        // --- 1 hook ----------------------------------------------------------
        tl.set("#screenA", { opacity: 1 }, S(0));
        tl.fromTo("#kicker", { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.5, ease: "power2.out", immediateRender: false }, S(0) + 0.05);
        tl.fromTo("#rollA", { opacity: 0, y: 80 }, { opacity: 1, y: 0, duration: 0.65, ease: "power3.out", immediateRender: false }, S(0) + 0.05);
        tl.fromTo("#ulA", { scaleX: 0 }, { scaleX: 1, duration: 0.8, ease: "power2.out", immediateRender: false }, S(0) + 0.4);

        // --- 2 assumptions ---------------------------------------------------
        tl.set("#hdrR", { opacity: 1 }, S(1));
        const tInfl = Math.min(wtOr(1, "inflasi", "end", S(1) + 0.3), E(1) - 0.55);
        const t3 = Math.min(wtOr(1, "3%", "end", tInfl + 0.25), E(1) - 0.45);
        const t20 = Math.min(wtOr(1, "20", "end", t3 + 0.25), E(1) - 0.3);
        tl.fromTo("#stampPow", { opacity: 0, scale: 1.4 }, { opacity: 1, scale: 1, duration: 0.45, ease: "back.out(2)", immediateRender: false }, tInfl);
        const chipTimes = [t3, t20];
        qa("#chips23 .chip").forEach((c, i) => {
          tl.fromTo(c, { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.35, ease: "power2.out", immediateRender: false }, chipTimes[i]);
        });
        tl.set("#stampPow", { opacity: 0 }, E(1) - 0.14);
        tl.set("#chips23", { opacity: 0 }, E(1) - 0.14);
        tl.to("#screenA", { opacity: 0, duration: 0.18 }, S(2) - 0.16);

        // --- 3 RM100 -> RM55 -------------------------------------------------
        tl.set("#screenB", { opacity: 1 }, S(2));
        tl.fromTo("#rollB", { opacity: 0, y: 60 }, { opacity: 1, y: 0, duration: 0.5, ease: "power3.out", immediateRender: false }, S(2) + 0.02);
        tl.fromTo("#barFill", { scaleX: 0 }, { scaleX: 1, duration: 0.6, ease: "power2.out", immediateRender: false }, S(2) + 0.2);
        const tRoll = Math.min(wtOr(2, "RM55.40", "end", S(2) + L(2) * 0.55), E(2) - 0.75);
        tl.to("#rollB .rInner", { y: -230, duration: 0.6, ease: "power2.inOut" }, tRoll);
        tl.to("#barFill", { scaleX: 0.554, duration: 0.65, ease: "power2.inOut" }, tRoll + 0.02);
        tl.set("#pct100", { opacity: 0 }, tRoll + 0.05);
        tl.set("#pct55", { opacity: 1 }, tRoll + 0.05);
        tl.to("#screenB", { opacity: 0, duration: 0.18 }, S(3) - 0.16);

        // --- 4 RM1m purchasing power ----------------------------------------
        const t4 = Math.min(wtOr(3, "RM554,000", "end", S(3) + 1.0), E(3) - 0.8);
        tl.set("#screenA", { opacity: 1 }, S(3));
        tl.to("#rollA .rInner", { y: -230, duration: 0.6, ease: "power2.inOut" }, t4);
        tl.fromTo("#lab554", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, t4 + 0.55);
        tl.to("#screenA", { opacity: 0, duration: 0.18 }, S(4) - 0.16);

        // --- 5 100 -> 55 tiles ----------------------------------------------
        tl.set("#gridWrap", { opacity: 1 }, S(4));
        const tDim = Math.min(wtOr(4, "besar", "end", S(4) + 0.9), E(4) - 1.9);
        qa("#gridBox .gtile").forEach((t, i) => {
          tl.fromTo(t, { opacity: 0, scale: 0.4 }, { opacity: 1, scale: 1, duration: 0.28, ease: "back.out(1.6)", immediateRender: false }, S(4) + 0.05 + i * 0.012);
        });
        const gstep = Math.max(0.018, Math.min(0.06, (E(4) - 0.35 - tDim) / 45));
        qa("#gridBox .gtile").slice(0, 45).forEach((t, k) => {
          tl.to(t, { backgroundColor: "#161616", borderColor: "rgba(247,247,242,0.10)", duration: 0.2 }, tDim + k * gstep);
        });
        tl.fromTo("#gridCount", { opacity: 0, scale: 0.8 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.8)", immediateRender: false }, tDim);
        tl.to("#gridWrap", { opacity: 0, duration: 0.18 }, S(5) - 0.16);

        // --- 6 bars 4k -> 7.2k ----------------------------------------------
        const t4000 = Math.min(wtOr(5, "RM4,000", "end", S(5) + 0.8), E(5) - 4.0);
        const t7224 = Math.min(wtOr(5, "RM7,224", "end", S(5) + 4.5), E(5) - 1.7);
        const t2046 = Math.min(wtOr(5, "2046", "end", t7224 + 0.5), E(5) - 0.5);
        tl.set("#barsWrap", { opacity: 1 }, S(5));
        tl.fromTo("#bar2026", { scaleY: 0 }, { scaleY: 1, duration: 0.55, ease: "power2.out", immediateRender: false }, t4000);
        tl.fromTo("#bar2046", { scaleY: 0 }, { scaleY: 1, duration: 0.6, ease: "power2.out", immediateRender: false }, t7224);
        tl.fromTo("#v2026", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.3, immediateRender: false }, t4000 + 0.25);
        tl.fromTo("#v2046", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.3, immediateRender: false }, t7224 + 0.3);
        tl.fromTo("#y2026", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, t4000 + 0.3);
        tl.fromTo("#y2046", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, t2046);
        tl.fromTo("#multBracket", { opacity: 0, scale: 0.7 }, { opacity: 1, scale: 1, duration: 0.35, ease: "back.out(2)", immediateRender: false }, t7224 + 0.45);
        tl.to("#barsWrap", { opacity: 0, duration: 0.18 }, S(6) - 0.16);

        // --- 7 4% calc -------------------------------------------------------
        const tL1 = Math.min(wtOr(6, "RM1", "end", S(6) + 1.5), E(6) - 2.6);
        const tL2 = Math.min(wtOr(6, "RM3,333", "end", S(6) + 3.5), E(6) - 1.4);
        tl.set("#calcWrap", { opacity: 1 }, S(6));
        tl.fromTo("#calcWrap", { y: 30 }, { y: 0, duration: 0.45, ease: "power2.out", immediateRender: false }, S(6) + 0.02);
        tl.fromTo("#L1", { opacity: 0, x: -24 }, { opacity: 1, x: 0, duration: 0.4, immediateRender: false }, tL1);
        tl.fromTo("#L2", { opacity: 0, scale: 0.9 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.6)", immediateRender: false }, tL2);
        tl.fromTo("#chip7", { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.3, immediateRender: false }, tL2 + 0.45);
        tl.fromTo("#cbALab, #cbBLab", { opacity: 0 }, { opacity: 1, duration: 0.3, stagger: 0.12, immediateRender: false }, tL2 + 0.6);
        tl.fromTo("#cbA", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, tL2 + 0.7);
        tl.fromTo("#cbB", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, tL2 + 0.82);
        tl.fromTo("#cbNote", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, tL2 + 0.95);
        tl.to("#calcWrap", { opacity: 0, duration: 0.18 }, S(7) - 0.16);

        // --- 8 corpus calc ---------------------------------------------------
        const t8q1 = Math.min(wtOr(7, "RM4,000", "end", S(7) + 1.0), E(7) - 3.6);
        const t8q1b = Math.min(wtOr(7, "RM1.2", "end", S(7) + 3.5), E(7) - 2.6);
        const t8q2 = Math.min(wtOr(7, "2046", "start", S(7) + 6.0), E(7) - 2.2);
        const t8q3 = Math.min(wtOr(7, "RM2.17", "end", S(7) + 8.0), E(7) - 1.2);
        tl.set("#calc2Wrap", { opacity: 1 }, S(7));
        tl.fromTo("#calc2Wrap", { y: 30 }, { y: 0, duration: 0.45, ease: "power2.out", immediateRender: false }, S(7) + 0.02);
        tl.fromTo("#q1", { opacity: 0, x: -20 }, { opacity: 1, x: 0, duration: 0.35, immediateRender: false }, t8q1);
        tl.fromTo("#q1b", { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, t8q1b);
        tl.fromTo("#q2", { opacity: 0, scale: 1.4 }, { opacity: 1, scale: 1, duration: 0.35, ease: "back.out(2)", immediateRender: false }, t8q2);
        tl.fromTo("#q3", { opacity: 0, scale: 0.9 }, { opacity: 1, scale: 1, duration: 0.45, ease: "back.out(1.6)", immediateRender: false }, t8q3);
        tl.fromTo("#q4", { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.3, ease: "back.out(1.8)", immediateRender: false }, t8q3 + 0.35);
        tl.fromTo("#ghostOld", { opacity: 0 }, { opacity: 1, duration: 0.3, immediateRender: false }, t8q3 + 0.5);
        tl.fromTo("#ghostStrike", { scaleX: 0 }, { scaleX: 1, duration: 0.35, immediateRender: false }, t8q3 + 0.65);
        const tDim8 = Math.min(wtOr(8, "andaian", "start", S(8) + 1.0), E(8) - 3.1);
        tl.to("#calc2Wrap", { opacity: 0.22, duration: 0.3 }, tDim8);
        tl.to("#calc2Wrap", { opacity: 0, duration: 0.18 }, S(9) - 0.16);

        // --- 9 dials ---------------------------------------------------------
        const tDial1 = Math.min(wtOr(8, "Inflasi", "end", S(8) + 2.0), E(8) - 2.0);
        const tDial2 = Math.min(wtOr(8, "pulangan", "end", tDial1 + 0.6), E(8) - 1.4);
        const tDial3 = Math.min(wtOr(8, "umur", "end", tDial2 + 0.6), E(8) - 0.8);
        const dialTimes = [tDial1, tDial2, tDial3];
        tl.set("#dialsWrap", { opacity: 1 }, tDial1 - 0.15);
        qa("#dialsWrap .dial").forEach((d, i) => {
          tl.fromTo(d, { opacity: 0, x: 40 }, { opacity: 1, x: 0, duration: 0.4, ease: "power2.out", immediateRender: false }, dialTimes[i]);
        });
        qa("#dialsWrap .dknob").forEach((k, i) => {
          tl.fromTo(k, { x: -30 }, { x: 30, duration: 0.55, repeat: 3, yoyo: true, ease: "sine.inOut", immediateRender: false }, dialTimes[i] + 0.3);
        });
        tl.to("#dialsWrap", { opacity: 0, duration: 0.18 }, S(9) - 0.16);

        // --- 10 question strike ---------------------------------------------
        const t10big = Math.min(wtOr(9, "cukup", "start", S(9) + 0.5), E(9) - 1.4);
        const t10strike = Math.min(wtOr(9, "tak", "end", t10big + 1.0), E(9) - 0.6);
        tl.set("#qOld", { opacity: 1 }, S(9));
        tl.fromTo("#qKick", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, S(9) + 0.1);
        tl.fromTo("#qBig1", { opacity: 0, y: 40 }, { opacity: 1, y: 0, duration: 0.45, ease: "power3.out", immediateRender: false }, S(9) + 0.3);
        tl.fromTo("#qBig2", { opacity: 0, y: 40 }, { opacity: 1, y: 0, duration: 0.45, ease: "power3.out", immediateRender: false }, t10big);
        tl.to("#qBig2", { opacity: 0.4, duration: 0.35 }, t10strike);
        tl.fromTo("#strikeOld", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.4, ease: "power2.out", immediateRender: false }, t10strike + 0.05);
        tl.to("#qOld", { opacity: 0, duration: 0.18 }, S(10) - 0.16);

        // --- 11 question fields ----------------------------------------------
        const tF1 = Math.min(wtOr(10, "gaya", "start", S(10) + 1.0), E(10) - 3.0);
        const tF2 = Math.min(wtOr(10, "umur", "start", S(10) + 4.0), E(10) - 2.0);
        const tF3 = Math.min(wtOr(10, "lama", "start", S(10) + 7.0), E(10) - 1.0);
        const fTimes = [tF1, tF2, tF3];
        tl.set("#qFields", { opacity: 1 }, tF1 - 0.1);
        qa("#qFields .fld").forEach((f, i) => {
          tl.fromTo(f, { opacity: 0, y: 26 }, { opacity: 1, y: 0, duration: 0.36, ease: "power2.out", immediateRender: false }, fTimes[i]);
        });
        tl.to("#qFields .cur", { opacity: 0.15, duration: 0.35, repeat: 5, yoyo: true, ease: "steps(1)" }, tF1 + 0.3);
        tl.to("#qFields", { opacity: 0, duration: 0.18 }, S(11) - 0.16);

        // --- 12 end card -----------------------------------------------------
        tl.set("#end", { opacity: 1 }, S(11));
        tl.fromTo("#endKick", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, S(11) + 0.1);
        tl.fromTo("#endHead", { opacity: 0, y: 50 }, { opacity: 1, y: 0, duration: 0.55, ease: "power3.out", immediateRender: false }, S(11) + 0.08);
        tl.fromTo("#endCta", { opacity: 0, scale: 0.9 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.7)", immediateRender: false }, S(11) + 0.6);
        tl.fromTo("#endRule", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, S(11) + 0.75);
        tl.fromTo("#endDis, #endNote", { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.4, stagger: 0.1, immediateRender: false }, S(11) + 0.95);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
