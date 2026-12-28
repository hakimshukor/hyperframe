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
      #bg { position: absolute; inset: 0; background: #F7F7F2; }
      #grain { position: absolute; inset: 0; z-index: 40; pointer-events: none; opacity: 0.06; mix-blend-mode: multiply; background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>"); background-size: 240px 240px; }
      #gridSvg { position: absolute; inset: 0; z-index: 1; opacity: 0.10; }
      .hdr { position: absolute; top: 64px; font-size: 22px; font-weight: 800; letter-spacing: 0.22em; z-index: 20; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }
      #progress { position: absolute; left: 72px; bottom: 70px; width: 936px; height: 4px; background: rgba(17,17,17,0.14); z-index: 50; transform-origin: left center; }
      #progressFill { position: absolute; inset: 0; background: #D7FF00; transform-origin: left center; }
      .scene { position: absolute; inset: 0; opacity: 0; }
      #heads .head { position: absolute; left: 72px; top: 1260px; width: 936px; opacity: 0; font-weight: 900; line-height: 0.96; letter-spacing: -0.035em; z-index: 12; }
      #heads .head .w { display: inline-block; padding: 0 2px; }
      #heads .head .hl { background: #D7FF00; color: #111111; padding: 0 12px 8px; border-radius: 6px; }
      #cal { position: absolute; left: 260px; top: 360px; width: 560px; height: 640px; background: #FFFFFF; border: 6px solid #111111; border-radius: 30px; z-index: 4; opacity: 0; box-shadow: 0 24px 0 rgba(17,17,17,0.10); }
      #cal .calTop { position: absolute; left: 0; top: 34px; width: 100%; text-align: center; font-size: 24px; font-weight: 800; letter-spacing: 0.28em; color: rgba(17,17,17,0.55); }
      .calMonth { position: absolute; left: 0; top: 100px; width: 100%; text-align: center; font-size: 170px; font-weight: 900; letter-spacing: -0.06em; line-height: 1; }
      #calMonthFeb { opacity: 0; }
      #calDayWrap { position: absolute; left: 165px; top: 320px; width: 230px; height: 230px; }
      #calRing { position: absolute; inset: -18px; border: 8px solid #D7FF00; border-radius: 50%; }
      #calDay { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; font-size: 112px; font-weight: 900; letter-spacing: -0.06em; }
      #moodWrap { position: absolute; left: 0; top: 300px; width: 1080px; height: 760px; opacity: 0; z-index: 4; }
      #moodSvg { position: absolute; inset: 0; }
      #moodPath { fill: none; stroke: #111111; stroke-width: 10; stroke-linecap: round; stroke-linejoin: round; }
      #moodLabel { position: absolute; left: 72px; top: 80px; font-size: 24px; font-weight: 800; letter-spacing: 0.24em; color: rgba(17,17,17,0.6); }
      #dots { position: absolute; left: 72px; top: 790px; width: 936px; height: 80px; opacity: 0; z-index: 4; }
      .mdot { position: absolute; width: 48px; height: 48px; border-radius: 50%; background: #D7FF00; border: 4px solid #111111; }
      #bars { position: absolute; left: 72px; top: 340px; width: 936px; height: 800px; opacity: 0; z-index: 4; }
      .barGroup { position: absolute; bottom: 90px; width: 300px; text-align: center; }
      #barKnow { left: 70px; }
      #barBeh { left: 566px; }
      .barVal { font-size: 78px; font-weight: 900; letter-spacing: -0.05em; margin-bottom: 12px; }
      .bar { width: 220px; margin: 0 auto; background: #111111; transform-origin: bottom center; }
      #barKnow .bar { background: #111111; }
      #barBeh .bar { background: #111111; }
      .barLab { margin-top: 20px; font-size: 25px; font-weight: 800; letter-spacing: 0.12em; }
      .barArrow { font-size: 64px; font-weight: 900; margin-top: 4px; }
      #barKnow .barArrow { color: #111111; }
      #barBeh .barArrow { color: #111111; }
      #bars .src { position: absolute; left: 0; bottom: 0; width: 100%; text-align: center; font-size: 28px; font-weight: 800; letter-spacing: 0.08em; color: rgba(17,17,17,0.72); }
      #timeline { position: absolute; left: 72px; top: 710px; width: 936px; height: 150px; opacity: 0; z-index: 4; }
      .slot { position: absolute; bottom: 0; width: 44px; height: 110px; border: 4px solid #111111; border-radius: 8px; background: #FFFFFF; transform-origin: center bottom; }
      .slot .tick { position: absolute; left: 50%; bottom: 0; width: 8px; height: 48px; margin-left: -4px; background: #111111; border-radius: 4px; transform-origin: bottom center; }
      .slot .tick.on { background: #D7FF00; }
      #warning { position: absolute; left: 130px; top: 610px; width: 820px; height: 320px; background: #111111; color: #FFFFFF; z-index: 8; border-radius: 22px; opacity: 0; box-shadow: 0 22px 0 rgba(17,17,17,0.16); }
      #warning .warnA { position: absolute; left: 0; top: 30px; width: 100%; text-align: center; font-size: 30px; font-weight: 800; letter-spacing: 0.12em; color: #D7FF00; }
      #warning .warnB { position: absolute; left: 0; top: 82px; width: 100%; text-align: center; font-size: 60px; font-weight: 900; letter-spacing: -0.04em; line-height: 1.08; }
      #end { position: absolute; inset: 0; z-index: 15; opacity: 0; background: #F7F7F2; }
      #endKicker { position: absolute; left: 72px; top: 220px; font-size: 26px; font-weight: 800; letter-spacing: 0.24em; color: rgba(17,17,17,0.55); }
      #endHead { position: absolute; left: 72px; top: 340px; width: 936px; font-size: 126px; font-weight: 900; line-height: 0.98; letter-spacing: -0.05em; }
      #endHead .cta { display: inline-block; background: #D7FF00; padding: 8px 18px 16px; margin-top: 18px; border-radius: 6px; }
      #endRule { position: absolute; left: 72px; top: 1130px; width: 936px; height: 4px; background: #111111; transform-origin: left center; }
      #endDis { position: absolute; left: 72px; top: 1190px; width: 936px; font-size: 27px; font-weight: 600; line-height: 1.35; color: rgba(17,17,17,0.72); }
      #endNote { position: absolute; left: 72px; bottom: 120px; font-size: 22px; font-weight: 700; letter-spacing: 0.14em; color: rgba(17,17,17,0.45); }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="54.00" data-width="1080" data-height="1920">
      <div id="bg"></div>
      <svg id="gridSvg" width="1080" height="1920" viewBox="0 0 1080 1920" xmlns="http://www.w3.org/2000/svg">
        <g stroke="#111111" stroke-width="1.2" fill="none">
          <line x1="72" y1="124" x2="72" y2="1846"/><line x1="228" y1="124" x2="228" y2="1846"/>
          <line x1="384" y1="124" x2="384" y2="1846"/><line x1="540" y1="124" x2="540" y2="1846"/>
          <line x1="696" y1="124" x2="696" y2="1846"/><line x1="852" y1="124" x2="852" y2="1846"/>
          <line x1="1008" y1="124" x2="1008" y2="1846"/>
        </g>
        <line x1="72" y1="108" x2="1008" y2="108" stroke="#111111" stroke-width="2"/>
        <line x1="72" y1="1846" x2="1008" y2="1846" stroke="#111111" stroke-width="2"/>
      </svg>
      <div class="hdr" id="hdrL">RESOLUSI 2027</div>
      <div class="hdr" id="hdrR">BM · COMPOUNDING</div>

      <div id="cal">
        <div class="calTop">KALENDAR</div>
        <div id="calMonthJan" class="calMonth">JAN</div>
        <div id="calMonthFeb" class="calMonth">FEB</div>
        <div id="calDayWrap"><div id="calRing"></div><div id="calDay">01</div></div>
      </div>

      <div id="moodWrap">
        <div id="moodLabel">MOOD</div>
        <svg id="moodSvg" width="1080" height="760" viewBox="0 0 1080 760" xmlns="http://www.w3.org/2000/svg">
          <path id="moodPath" d="M 72 520 L 170 340 L 250 640 L 340 300 L 430 700 L 520 360 L 610 660 L 700 320 L 790 610 L 880 430 L 1008 520" />
        </svg>
      </div>

      <div id="dots"></div>

      <div id="bars">
        <div class="barGroup" id="barKnow">
          <div class="barVal">62.9</div>
          <div class="bar" id="barKnowFill" style="height:520px"></div>
          <div class="barLab">PENGETAHUAN</div>
          <div class="barArrow">↑</div>
        </div>
        <div class="barGroup" id="barBeh">
          <div class="barVal">59.9</div>
          <div class="bar" id="barBehFill" style="height:495px"></div>
          <div class="barLab">TINGKAH LAKU</div>
          <div class="barArrow">↓</div>
        </div>
        <div class="src">BNM FCI 2024</div>
      </div>

      <div id="timeline"></div>
      <div id="warning">
        <div class="warnA">RISIKO TETAP ADA</div>
        <div class="warnB">HARGA BOLEH TURUN<br>CAJ ADA</div>
      </div>

      <div id="heads">
        <div class="head" id="h1" style="font-size:136px"><span class="w">JANUARI</span><br><span class="w">JANJI</span> <span class="w">BARU</span></div>
        <div class="head" id="h2" style="font-size:136px"><span class="w">JANUARI</span><br><span class="w">PLAN</span> <span class="w">BESAR</span></div>
        <div class="head" id="h3" style="font-size:124px"><span class="w">FEBRUARI</span><br><span class="w">SENYAP</span> <span class="w">LAGI</span></div>
        <div class="head" id="h4" style="font-size:106px"><span class="w">SEMANGAT</span> <span class="w">JE</span><br><span class="w">TAK</span> <span class="w">CUKUP</span></div>
        <div class="head" id="h5" style="font-size:106px"><span class="w">MOOD</span> <span class="w">TAK</span> <span class="w">AKAN</span><br><span class="w">KEKAL</span></div>
        <div class="head" id="h6" style="font-size:102px"><span class="w">KUMPUL</span> <span class="w">SIKIT</span><br><span class="w">TIAP</span> <span class="w">BULAN</span></div>
        <div class="head" id="h7" style="font-size:98px"><span class="w">SENYAP</span> <span class="w">TANPA</span><br><span class="w">GANGGU</span> <span class="w">GAJI</span></div>
        <div class="head" id="h8" style="font-size:156px"><span class="w">62.9</span> <span class="w" style="font-size:96px">vs</span> <span class="w">59.9</span></div>
        <div class="head" id="h9" style="font-size:98px"><span class="w">BUKAN</span> <span class="w">ILMU</span><br><span class="w">TIADA</span> <span class="w">SISTEM</span></div>
        <div class="head" id="h10" style="font-size:94px"><span class="w">KECIL</span> <span class="w">KONSISTEN</span><br><span class="w">AUTO-DEBIT</span></div>
        <div class="head" id="h11" style="font-size:96px"><span class="w">SET</span> <span class="w">SEKALI</span><br><span class="w">JALAN</span> <span class="w">SENDIRI</span></div>
        <div class="head" id="h12" style="font-size:94px"><span class="w">HARGA</span> <span class="w">BOLEH</span> <span class="w">TURUN</span><br><span class="w">CAJ</span> <span class="w">ADA</span></div>
        <div class="head" id="h13" style="font-size:94px"><span class="w">MASA</span> <span class="w">BUAT</span><br><span class="w">COMPOUNDING</span> <span class="w">JALAN</span></div>
      </div>

      <div id="end">
        <div id="endKicker">RINGKASAN</div>
        <div id="endHead">JANGAN LUPA<br><span class="cta">LIKE<br>COMMENT<br>SHARE<br>FOLLOW</span></div>
        <div id="endRule"></div>
        <div id="endDis">Educational purpose only, bukan cadangan beli/jual. Harga unit &amp; distribution boleh naik atau turun. Caj dan kos boleh affect return. Baca prospectus/PHS dan faham risiko.</div>
        <div id="endNote">EDUKASI KEWANGAN · BUKAN NASIHAT PERIBADI</div>
      </div>

      <div id="grain"></div>
      <div id="progress"><div id="progressFill"></div></div>
      <!--AUDIO-->
    </div>
    <script>
      (function () {
        const T = /*__TIMING__*/null;
        const B = T.beats;
        const S = i => B[i].s;
        const L = i => B[i].L;
        const E = i => B[i].s + B[i].L;
        const q = s => document.querySelector(s);
        const qa = s => Array.from(document.querySelectorAll(s));
        const tl = gsap.timeline({ paused: true });

        // 12 dots + 12 timeline slots
        const dots = q("#dots");
        for (let i = 0; i < 12; i++) {
          const d = document.createElement("div");
          d.className = "mdot";
          d.style.left = (i * 78) + "px";
          dots.appendChild(d);
        }
        const timeline = q("#timeline");
        for (let i = 0; i < 12; i++) {
          const s = document.createElement("div");
          s.className = "slot";
          s.style.left = (i * 78) + "px";
          s.innerHTML = '<div class="tick"></div>';
          timeline.appendChild(s);
        }

        // progress bar
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: T.total, ease: "none" }, 0);

        // headline reveal for beats 1-13
        for (let i = 0; i < 13; i++) {
          const h = q("#h" + (i + 1));
          tl.set(h, { opacity: 1 }, S(i));
          tl.fromTo(h.querySelectorAll(".w"), { y: 90, opacity: 0 }, { y: 0, opacity: 1, duration: 0.46, stagger: 0.065, ease: "power3.out" }, S(i) + 0.04);
          tl.set(h, { opacity: 0 }, E(i) - 0.12);
        }

        // 1-3: calendar
        tl.set("#cal", { opacity: 1, scale: 0.84 }, S(0));
        tl.to("#cal", { scale: 1, duration: 0.7, ease: "back.out(1.4)" }, S(0) + 0.04);
        tl.to("#cal", { scale: 1.06, duration: L(0) - 0.1, ease: "none" }, S(0) + 0.5);
        tl.fromTo("#calRing", { scale: 0.6, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.5, ease: "back.out(2)" }, S(0) + 0.35);
        tl.set("#cal", { opacity: 0 }, S(3));
        tl.set("#cal", { opacity: 1, scale: 1 }, S(1));
        tl.to("#cal", { scale: 1.10, duration: L(1) - 0.1, ease: "none" }, S(1) + 0.1);
        tl.set("#calMonthJan", { opacity: 0 }, S(2));
        tl.set("#calMonthFeb", { opacity: 1 }, S(2));
        tl.set("#cal", { filter: "grayscale(1)" }, S(2));
        tl.set("#calRing", { opacity: 0 }, S(2));
        tl.set("#calDay", { opacity: 0.6 }, S(2));
        tl.set("#cal", { opacity: 0 }, S(3) - 0.02);

        // 4-5: mood line
        const moodPath = q("#moodPath");
        const moodLen = moodPath.getTotalLength();
        moodPath.style.strokeDasharray = moodLen + "px";
        moodPath.style.strokeDashoffset = moodLen + "px";
        tl.set("#moodWrap", { opacity: 1 }, S(3));
        tl.to(moodPath, { strokeDashoffset: 0, duration: 1.25, ease: "power2.out" }, S(3) + 0.15);
        tl.to(moodPath, { rotation: 1.2, duration: 0.35, repeat: 3, yoyo: true, ease: "sine.inOut" }, S(4) + 0.1);
        tl.to("#moodWrap", { opacity: 0, duration: 0.2 }, S(5) - 0.22);

        // 6-7: dots
        tl.set("#dots", { opacity: 1 }, S(5));
        qa("#dots .mdot").forEach((d, i) => {
          tl.fromTo(d, { scale: 0, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.28, ease: "back.out(2)" }, S(5) + 0.1 + i * 0.09);
        });
        tl.to("#dots", { scale: 1.03, transformOrigin: "50% 50%", duration: L(6) - 0.2, ease: "none" }, S(6) + 0.1);
        tl.to("#dots", { opacity: 0, duration: 0.2 }, S(7) - 0.22);

        // 8-9: bars
        tl.set("#bars", { opacity: 1 }, S(7));
        tl.fromTo("#barKnowFill", { scaleY: 0 }, { scaleY: 1, duration: 0.6, ease: "power3.out" }, S(7) + 0.15);
        tl.fromTo("#barBehFill", { scaleY: 0 }, { scaleY: 1, duration: 0.6, ease: "power3.out" }, S(7) + 0.28);
        tl.fromTo("#barKnow .barVal, #barBeh .barVal, #barKnow .barLab, #barBeh .barLab, #bars .src", { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.32, stagger: 0.06, ease: "power2.out" }, S(7) + 0.35);
        tl.to("#bars", { opacity: 0, duration: 0.2 }, S(9) - 0.22);

        // 10-13: timeline
        const slots = qa("#timeline .slot");
        tl.set("#timeline", { opacity: 1 }, S(9));
        slots.forEach((slot, i) => {
          tl.fromTo(slot, { scaleY: 0, opacity: 0 }, { scaleY: 1, opacity: 1, duration: 0.25, ease: "back.out(1.8)" }, S(9) + 0.12 + i * 0.09);
          tl.fromTo(slot.querySelector(".tick"), { scaleY: 0 }, { scaleY: 1, duration: 0.2, ease: "power2.out" }, S(9) + 0.18 + i * 0.09);
        });
        slots.forEach((slot) => {
          tl.set(slot.querySelector(".tick"), { className: "tick on" }, S(10));
        });
        tl.set("#warning", { opacity: 1, y: 0 }, S(11));
        tl.fromTo("#warning", { y: 24 }, { y: 0, duration: 0.35, ease: "power3.out" }, S(11));
        tl.to("#warning", { opacity: 0, duration: 0.2 }, S(12) - 0.2);
        tl.to("#timeline", { scale: 1.02, transformOrigin: "50% 100%", duration: L(12) - 0.1, ease: "none" }, S(12) + 0.1);
        tl.to("#timeline", { opacity: 0, duration: 0.2 }, S(13) - 0.22);

        // 14: end card
        tl.set("#end", { opacity: 1 }, S(13));
        tl.fromTo("#endHead .cta", { scale: 0.92, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.5, ease: "back.out(1.7)" }, S(13) + 0.12);
        tl.fromTo("#endRule", { scaleX: 0 }, { scaleX: 1, duration: 0.55, ease: "power2.out" }, S(13) + 0.28);
        tl.fromTo("#endDis, #endNote", { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.4, stagger: 0.1, ease: "power2.out" }, S(13) + 0.42);

        // make sure the timeline is seekable
        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
