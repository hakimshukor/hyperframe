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

      /* headline band */
      .hd { position: absolute; left: 72px; top: 138px; width: 936px; font-size: 54px; font-weight: 900;
        letter-spacing: -0.02em; line-height: 1.02; text-transform: uppercase; z-index: 24; opacity: 0; }

      /* beat 0 — calendar card */
      #cal { position: absolute; left: 220px; top: 300px; width: 640px; height: 640px; background: #FFFFFF;
        border: 5px solid #111111; z-index: 10; opacity: 0; transform-origin: 50% 50%; }
      #calTab { position: absolute; right: -5px; top: -5px; width: 190px; height: 100px; background: #D7FF00; }
      #calYear { position: absolute; left: 0; top: 168px; width: 630px; text-align: center; font-size: 224px;
        font-weight: 900; letter-spacing: -0.06em; line-height: 1; }
      #calSub { position: absolute; left: 0; top: 462px; width: 630px; text-align: center; font-size: 32px;
        font-weight: 900; letter-spacing: 0.22em; }
      #calQ { position: absolute; left: -74px; top: -78px; width: 170px; height: 170px; background: #D7FF00;
        font-size: 150px; font-weight: 900; line-height: 156px; text-align: center; z-index: 12; opacity: 0; }
      .cf { position: absolute; width: 30px; height: 56px; background: #D7FF00; z-index: 11; opacity: 0; }

      /* viewer motif */
      #motif { position: absolute; left: 465px; top: 555px; width: 150px; height: 150px; background: #111111; z-index: 12; opacity: 0; }
      #motifDot { position: absolute; left: 57px; top: 57px; width: 36px; height: 36px; border-radius: 50%; background: #D7FF00; }
      #pulse { position: absolute; left: 405px; top: 495px; width: 270px; height: 270px; border: 12px solid #D7FF00;
        z-index: 11; opacity: 0; }
      #motif2 { position: absolute; left: 440px; top: 1000px; width: 200px; height: 200px; background: #111111; z-index: 12; opacity: 0; }
      #motif2Dot { position: absolute; left: 78px; top: 78px; width: 44px; height: 44px; border-radius: 50%; background: #D7FF00; }

      /* beat 1 — what is inside the focus box vs outside */
      #fbox { position: absolute; left: 240px; top: 340px; width: 600px; height: 600px; border: 12px solid #D7FF00;
        z-index: 9; opacity: 0; }
      #flab { position: absolute; left: 276px; top: 316px; background: #D7FF00; padding: 8px 20px 12px;
        font-size: 32px; font-weight: 900; letter-spacing: 0.04em; text-transform: uppercase; z-index: 16; opacity: 0; }
      .mini { position: absolute; z-index: 8; opacity: 0; }
      .mini svg { display: block; }
      #fa1 { left: 96px; top: 380px; }
      #fa2 { left: 890px; top: 372px; width: 88px; height: 88px; background: #FFFFFF; border: 5px solid #111111; }
      #fa2 i { position: absolute; left: 14px; top: 18px; width: 52px; height: 10px; background: #111111; }
      #fa2 b { position: absolute; left: 14px; top: 40px; width: 40px; height: 10px; background: #111111; }
      #fa2 u { position: absolute; left: 14px; top: 60px; width: 48px; height: 10px; background: #111111; }
      #fa3 { left: 96px; top: 838px; font-size: 104px; font-weight: 900; line-height: 1; }
      #fa4 { left: 884px; top: 830px; }

      /* beat 2 — market chart card */
      #chart { position: absolute; left: 190px; top: 340px; width: 700px; height: 620px; background: #FFFFFF;
        border: 5px solid #111111; z-index: 10; opacity: 0; }
      #chartTag { position: absolute; left: 30px; top: 30px; background: #D7FF00; padding: 6px 18px 10px;
        font-size: 30px; font-weight: 900; letter-spacing: 0.06em; z-index: 3; }
      #chSvg { position: absolute; left: 0; top: 0; z-index: 2; }
      #chAxes { fill: none; stroke: #111111; stroke-width: 9; stroke-linecap: round; stroke-linejoin: round; }
      .cnd rect { stroke: none; }
      .cnd line { stroke: #111111; stroke-width: 7; stroke-linecap: round; }
      #coin { position: absolute; left: 486px; top: 1012px; width: 112px; height: 112px; border-radius: 50%;
        background: #FFFFFF; border: 10px solid #111111; z-index: 14; opacity: 0; text-align: center;
        font-size: 38px; font-weight: 900; line-height: 88px; }
      #xbadge { position: absolute; left: 898px; top: 300px; width: 92px; height: 92px; background: #D7FF00; z-index: 26; opacity: 0; }
      #xbadge i { position: absolute; left: 41px; top: 14px; width: 10px; height: 64px; background: #111111; }
      #x1 { transform: rotate(45deg); }
      #x2 { transform: rotate(-45deg); }

      /* beat 3 — newspaper + stack cards */
      #news { position: absolute; left: 260px; top: 340px; width: 560px; height: 620px; background: #FFFFFF;
        border: 5px solid #111111; z-index: 10; opacity: 0; }
      #newsMast { position: absolute; left: 34px; top: 30px; font-size: 66px; font-weight: 900; letter-spacing: 0.02em; }
      #newsRule { position: absolute; left: 34px; top: 112px; width: 490px; height: 8px; background: #111111; }
      #news .nb { position: absolute; background: #111111; }
      .nc { position: absolute; width: 300px; height: 190px; background: #111111; z-index: 14; opacity: 0; }
      .nc .nct { position: absolute; left: 22px; top: 22px; background: #D7FF00; color: #111111; padding: 4px 14px 8px;
        font-size: 30px; font-weight: 900; letter-spacing: 0.04em; }
      .nc b { position: absolute; left: 22px; top: 100px; width: 236px; height: 12px; background: #FFFFFF; opacity: 0.85; }
      .nc u { position: absolute; left: 22px; top: 132px; width: 170px; height: 12px; background: #FFFFFF; opacity: 0.6; }
      #nc1 { left: 232px; top: 486px; } #nc2 { left: 500px; top: 574px; } #nc3 { left: 288px; top: 690px; }

      /* beat 4 — economy building + interest rate */
      #bldSvg { position: absolute; left: 130px; top: 400px; z-index: 10; opacity: 0; }
      #bldSvg rect, #bldSvg polygon { fill: #111111; }
      #pct { position: absolute; left: 545px; top: 380px; font-size: 330px; font-weight: 900; line-height: 1; z-index: 10; opacity: 0; }
      .tg { position: absolute; background: #FFFFFF; border: 5px solid #111111; padding: 10px 22px 14px;
        font-size: 34px; font-weight: 900; letter-spacing: -0.01em; z-index: 20; opacity: 0; }
      #tgE { left: 130px; top: 806px; } #tgK { left: 500px; top: 806px; }

      /* beat 5 — clock */
      #clockWrap { position: absolute; inset: 0; z-index: 10; opacity: 0; }
      #ckFace { fill: #FFFFFF; stroke: #111111; stroke-width: 15; }
      #ckTick { stroke: #111111; stroke-width: 9; stroke-linecap: round; }
      #ckHandH { stroke: #111111; stroke-width: 22; stroke-linecap: round; }
      #ckHandM { stroke: #111111; stroke-width: 14; stroke-linecap: round; }
      #ckCap { fill: #D7FF00; stroke: #111111; stroke-width: 8; }

      /* beat 6 — spending receipt with readable rows */
      #rcpt { position: absolute; left: 300px; top: 340px; width: 480px; height: 760px; background: #FFFFFF;
        border: 5px solid #111111; z-index: 10; opacity: 0; transform-origin: 50% 50%; }
      #rcHead { position: absolute; left: 34px; top: 34px; font-size: 46px; font-weight: 900; letter-spacing: 0.04em; }
      #rcRule { position: absolute; left: 34px; top: 100px; width: 400px; height: 6px; background: #111111; }
      .rr { position: absolute; left: 34px; font-size: 38px; font-weight: 700; letter-spacing: -0.01em; }
      #rcHi { position: absolute; left: 14px; top: 128px; width: 444px; height: 56px; background: #D7FF00; z-index: 1; opacity: 0; }
      .sk { position: absolute; height: 10px; background: #111111; z-index: 3; opacity: 0; transform-origin: left center; }
      #rcTear { position: absolute; left: 0; top: 744px; width: 470px; height: 4px; background: #111111; }

      /* beat 7 — savings jar + RM coins */
      #tin { position: absolute; left: 310px; top: 470px; width: 460px; height: 470px; background: #111111;
        border-radius: 70px 70px 34px 34px; z-index: 10; opacity: 0; transform-origin: 50% 100%; }
      #tinNeck { position: absolute; left: 80px; top: -36px; width: 300px; height: 72px; background: #111111;
        border-radius: 18px 18px 6px 6px; }
      #tinSlot { position: absolute; left: 148px; top: -14px; width: 164px; height: 16px; background: #D7FF00; }
      #tinLab { position: absolute; left: 0; top: 170px; width: 450px; text-align: center; font-size: 54px; font-weight: 900;
        letter-spacing: 0.06em; color: #D7FF00; }
      #tinBase { position: absolute; left: 70px; top: 396px; width: 320px; height: 12px; background: #D7FF00; }
      .tc { position: absolute; left: 494px; top: 300px; width: 96px; height: 96px; border-radius: 50%;
        background: #FFFFFF; border: 10px solid #D7FF00; z-index: 16; opacity: 0; text-align: center;
        font-size: 30px; font-weight: 900; line-height: 76px; }

      /* beat 8 — objective target + tags */
      #tgtSvg { position: absolute; inset: 0; z-index: 10; pointer-events: none; opacity: 0; }
      #tgtSvg circle { fill: none; }
      #ring1 { stroke: #111111; stroke-width: 11; }
      #ring2 { stroke: #111111; stroke-width: 11; }
      #ring3 { stroke: #D7FF00; stroke-width: 24; }
      .tag { position: absolute; left: 72px; background: #FFFFFF; border: 5px solid #111111; padding: 12px 26px 16px;
        font-size: 36px; font-weight: 900; letter-spacing: -0.01em; z-index: 20; opacity: 0; }
      #tg1 { top: 462px; } #tg2 { top: 582px; } #tg3 { top: 702px; }

      /* beat 9 — phone + labelled notifications */
      #phone { position: absolute; left: 330px; top: 330px; width: 420px; height: 800px; background: #FFFFFF;
        border: 6px solid #111111; border-radius: 54px; z-index: 10; opacity: 0; overflow: hidden; }
      #pNotch { position: absolute; left: 135px; top: 28px; width: 150px; height: 14px; background: #111111; border-radius: 7px; }
      .pb { position: absolute; left: 34px; width: 352px; height: 60px; background: #111111; z-index: 12; opacity: 0; }
      .pb span { position: absolute; left: 14px; top: 15px; font-size: 23px; font-weight: 900; color: #FFFFFF; letter-spacing: 0.01em; }
      .pb i { position: absolute; right: 12px; top: 22px; width: 16px; height: 16px; background: #D7FF00; }
      #pSweep { position: absolute; left: 330px; top: 336px; width: 420px; height: 26px; background: #D7FF00; z-index: 14; opacity: 0; }

      /* beat 10 — four blocks */
      .blk { position: absolute; left: 230px; width: 620px; height: 118px; background: #FFFFFF; border: 5px solid #111111;
        z-index: 10; opacity: 0; }
      #blk0 { top: 372px; } #blk1 { top: 510px; } #blk2 { top: 648px; } #blk3 { top: 786px; }
      .blab { position: absolute; left: 30px; top: 32px; font-size: 42px; font-weight: 900; letter-spacing: -0.02em; }
      .bnum { position: absolute; left: 452px; top: 40px; font-size: 30px; font-weight: 900; letter-spacing: 0.06em; color: rgba(17,17,17,0.72); }
      .bt { position: absolute; left: 776px; width: 58px; height: 58px; background: #D7FF00; z-index: 12; opacity: 0; }
      #bt0 { top: 402px; } #bt1 { top: 540px; } #bt2 { top: 678px; } #bt3 { top: 816px; }
      #blLine { position: absolute; left: 230px; top: 934px; width: 620px; height: 12px; background: #D7FF00;
        transform-origin: left center; z-index: 11; opacity: 0; }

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
      <div id="hdrL">AS INVESTOR</div>
      <div id="hdrR">2027</div>

      <div class="hd" id="hd0">Happy New Year 2027</div>
      <div class="hd" id="hd1">Fokus benda boleh control</div>
      <div class="hd" id="hd2">Pasaran luar control kau</div>
      <div class="hd" id="hd3">Berita luar control kau</div>
      <div class="hd" id="hd4">Ekonomi luar control kau</div>
      <div class="hd" id="hd5">Timing luar control kau</div>
      <div class="hd" id="hd6">Kawal perbelanjaan kau</div>
      <div class="hd" id="hd7">Simpanan dulu sebelum belanja</div>
      <div class="hd" id="hd8">Objective kau mesti jelas</div>
      <div class="hd" id="hd9">Jangan ikut perasaan</div>
      <div class="hd" id="hd10">Bahagian kau, kau jaga</div>

      <!-- beat 0 -->
      <div id="cal">
        <div id="calTab"></div>
        <div id="calYear">2027</div>
        <div id="calSub">HAPPY NEW YEAR</div>
      </div>
      <div id="calQ">?</div>
      <div class="cf" id="cf0"></div><div class="cf" id="cf1"></div><div class="cf" id="cf2"></div>
      <div class="cf" id="cf3"></div><div class="cf" id="cf4"></div><div class="cf" id="cf5"></div>

      <!-- viewer motif + focus box (beat 1) -->
      <div id="fbox"></div>
      <div id="flab">Kau boleh control</div>
      <div id="motif"><div id="motifDot"></div></div>
      <div id="pulse"></div>
      <div class="mini" id="fa1">
        <svg width="104" height="78" viewBox="0 0 104 78"><polyline points="4,64 28,34 48,52 74,16 100,42" fill="none" stroke="#111111" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </div>
      <div class="mini" id="fa2"><i></i><b></b><u></u></div>
      <div class="mini" id="fa3">%</div>
      <div class="mini" id="fa4">
        <svg width="100" height="100" viewBox="0 0 100 100"><circle cx="50" cy="50" r="42" fill="#FFFFFF" stroke="#111111" stroke-width="8"/><line x1="50" y1="50" x2="50" y2="24" stroke="#111111" stroke-width="8" stroke-linecap="round"/><line x1="50" y1="50" x2="70" y2="58" stroke="#111111" stroke-width="8" stroke-linecap="round"/></svg>
      </div>

      <!-- beat 2 -->
      <div id="chart">
        <div id="chartTag">PASARAN</div>
        <svg id="chSvg" width="690" height="610" viewBox="0 0 690 610">
          <path id="chAxes" d="M 74 62 L 74 520 L 646 520" />
          <g class="cnd" id="cnd1"><line x1="127" y1="330" x2="127" y2="452"/><rect x="104" y="360" width="46" height="70" fill="#D7FF00"/></g>
          <g class="cnd" id="cnd2"><line x1="201" y1="364" x2="201" y2="494"/><rect x="178" y="392" width="46" height="78" fill="#111111"/></g>
          <g class="cnd" id="cnd3"><line x1="275" y1="272" x2="275" y2="424"/><rect x="252" y="300" width="46" height="100" fill="#D7FF00"/></g>
          <g class="cnd" id="cnd4"><line x1="349" y1="304" x2="349" y2="454"/><rect x="326" y="332" width="46" height="98" fill="#111111"/></g>
          <g class="cnd" id="cnd5"><line x1="423" y1="194" x2="423" y2="372"/><rect x="400" y="222" width="46" height="126" fill="#D7FF00"/></g>
          <g class="cnd" id="cnd6"><line x1="497" y1="234" x2="497" y2="394"/><rect x="474" y="262" width="46" height="108" fill="#111111"/></g>
          <g class="cnd" id="cnd7"><line x1="571" y1="122" x2="571" y2="294"/><rect x="548" y="150" width="46" height="120" fill="#D7FF00"/></g>
        </svg>
      </div>
      <div id="coin">RM</div>
      <div id="xbadge"><i id="x1"></i><i id="x2"></i></div>

      <!-- beat 3 -->
      <div id="news">
        <div id="newsMast">BERITA</div>
        <div id="newsRule"></div>
        <div class="nb" style="left:34px;top:152px;width:420px;height:26px;"></div>
        <div class="nb" style="left:34px;top:196px;width:300px;height:26px;"></div>
        <div class="nb" style="left:34px;top:262px;width:480px;height:14px;opacity:0.85;"></div>
        <div class="nb" style="left:34px;top:308px;width:420px;height:14px;opacity:0.85;"></div>
        <div class="nb" style="left:34px;top:354px;width:470px;height:14px;opacity:0.85;"></div>
        <div class="nb" style="left:34px;top:400px;width:360px;height:14px;opacity:0.85;"></div>
        <div class="nb" style="left:34px;top:446px;width:440px;height:14px;opacity:0.85;"></div>
        <div class="nb" style="left:34px;top:492px;width:300px;height:14px;opacity:0.85;"></div>
      </div>
      <div class="nc" id="nc1"><span class="nct">VIRAL</span><b></b><u></u></div>
      <div class="nc" id="nc2"><span class="nct">ALERT</span><b></b><u></u></div>
      <div class="nc" id="nc3"><span class="nct">PANAS</span><b></b><u></u></div>

      <!-- beat 4 -->
      <svg id="bldSvg" width="360" height="380" viewBox="0 0 360 380">
        <polygon points="180,18 344,118 16,118" />
        <rect x="34" y="304" width="292" height="34" />
        <rect x="70" y="138" width="52" height="164" />
        <rect x="154" y="138" width="52" height="164" />
        <rect x="238" y="138" width="52" height="164" />
      </svg>
      <div id="pct">%</div>
      <div class="tg" id="tgE">EKONOMI</div>
      <div class="tg" id="tgK">KADAR FAEDAH</div>

      <!-- beat 5 -->
      <div id="clockWrap">
        <svg width="1080" height="1920" viewBox="0 0 1080 1920">
          <circle id="ckFace" cx="540" cy="660" r="208" />
          <g id="ckTicks"></g>
          <line id="ckHandH" x1="540" y1="660" x2="540" y2="536" />
          <line id="ckHandM" x1="540" y1="660" x2="540" y2="452" />
          <circle id="ckCap" cx="540" cy="660" r="22" />
        </svg>
      </div>

      <!-- beat 6 -->
      <div id="rcpt">
        <div id="rcHead">RESIT</div>
        <div id="rcRule"></div>
        <div id="rcHi"></div>
        <div class="rr" style="top:138px;">Langganan</div>
        <div class="rr" style="top:234px;">Kopi pagi</div>
        <div class="rr" style="top:330px;">Makan luar</div>
        <div class="rr" style="top:426px;">Grab</div>
        <div class="rr" style="top:522px;">Benda kecil</div>
        <div class="sk" id="sk0" style="left:26px;top:166px;width:220px;"></div>
        <div class="sk" id="sk1" style="left:26px;top:262px;width:196px;"></div>
        <div class="sk" id="sk2" style="left:26px;top:358px;width:216px;"></div>
        <div class="sk" id="sk3" style="left:26px;top:454px;width:118px;"></div>
        <div class="sk" id="sk4" style="left:26px;top:550px;width:232px;"></div>
        <div id="rcTear"></div>
      </div>

      <!-- beat 7 -->
      <div id="tin">
        <div id="tinNeck"></div>
        <div id="tinSlot"></div>
        <div id="tinLab">SIMPANAN</div>
        <div id="tinBase"></div>
      </div>
      <div class="tc" id="tc0">RM</div><div class="tc" id="tc1">RM</div>
      <div class="tc" id="tc2">RM</div><div class="tc" id="tc3">RM</div>

      <!-- beat 8 -->
      <svg id="tgtSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
        <circle id="ring1" cx="772" cy="660" r="214" />
        <circle id="ring2" cx="772" cy="660" r="150" />
        <circle id="ring3" cx="772" cy="660" r="86" />
      </svg>
      <div class="tag" id="tg1">RUMAH</div>
      <div class="tag" id="tg2">PENDIDIKAN</div>
      <div class="tag" id="tg3">PERSARAAN</div>

      <!-- beat 9 -->
      <div id="phone">
        <div id="pNotch"></div>
        <div class="pb" id="pb0" style="top:100px;"><span>MARKET JATUH!</span><i></i></div>
        <div class="pb" id="pb1" style="top:176px;"><span>JUAL SEKARANG!</span><i></i></div>
        <div class="pb" id="pb2" style="top:252px;"><span>BERITA PANAS!</span><i></i></div>
        <div class="pb" id="pb3" style="top:328px;"><span>PANIC SELL!</span><i></i></div>
        <div class="pb" id="pb4" style="top:404px;"><span>MARKET JATUH!</span><i></i></div>
        <div class="pb" id="pb5" style="top:480px;"><span>VIRAL!</span><i></i></div>
      </div>
      <div id="pSweep"></div>

      <!-- beat 10 -->
      <div class="blk" id="blk0"><span class="blab">SPENDING</span><span class="bnum">01</span></div>
      <div class="blk" id="blk1"><span class="blab">SAVINGS</span><span class="bnum">02</span></div>
      <div class="blk" id="blk2"><span class="blab">OBJECTIVE</span><span class="bnum">03</span></div>
      <div class="blk" id="blk3"><span class="blab">TINGKAH LAKU</span><span class="bnum">04</span></div>
      <div class="bt" id="bt0"></div><div class="bt" id="bt1"></div>
      <div class="bt" id="bt2"></div><div class="bt" id="bt3"></div>
      <div id="blLine"></div>
      <div id="motif2"><div id="motif2Dot"></div></div>

      <div id="caption"></div>

      <div id="end">
        <div id="endBar"></div>
        <div id="endCta"></div>
        <div id="endCaps">LIKE · COMMENT · SHARE · FOLLOW</div>
        <div id="endRule"></div>
        <div id="endDis">Educational purpose only, bukan cadangan beli/jual. Harga unit &amp; distribution boleh naik atau turun. Caj dan kos boleh affect return. Baca prospectus/PHS dan faham risiko.</div>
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

        // ---- verbatim kinetic captions (beats 0..10; end card carries its own kinetic CTA) ----
        const capRoot = q("#caption");
        B.forEach((b, i) => {
          if (i === B.length - 1 || !b.words || !b.words.length) return;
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
              tl.fromTo(id, { opacity: 0, y: 22, scale: 1.24, rotation: -3 },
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

        // ---- headline band, one per content beat ----
        for (let i = 0; i <= 10; i++) {
          tl.fromTo("#hd" + i, { opacity: 0, y: 22 },
            { opacity: 1, y: 0, duration: 0.26, ease: "power2.out", immediateRender: false }, S(i) + 0.12);
          tl.to("#hd" + i, { opacity: 0, y: -14, duration: 0.16, ease: "power1.in" }, E(i) - 0.2);
        }

        // ---- beat 0: calendar card, excited burst, nervous lean, folds into the viewer motif ----
        tl.fromTo("#cal", { opacity: 0, y: 70, scale: 0.94 },
          { opacity: 1, y: 0, scale: 1, duration: 0.55, ease: "power3.out" }, S(0) + 0.05);
        tl.fromTo("#calYear", { scale: 0.82 }, { scale: 1, duration: 0.4, ease: "back.out(1.8)", immediateRender: false },
          clampBeat(WT(0, "2027", 0.25), 0));
        for (let k = 0; k < 6; k++) {
          const ang = -150 + k * 60;
          const dx = Math.cos(ang * Math.PI / 180) * 300, dy = Math.sin(ang * Math.PI / 180) * 260;
          tl.set("#cf" + k, { opacity: 1, left: 525, top: 605, rotation: ang + 40, x: 0, y: 0 }, WT(0, "excited", 3.3) + k * 0.03);
          tl.to("#cf" + k, { x: dx, y: dy, duration: 0.45, ease: "power2.out" }, WT(0, "excited", 3.3) + k * 0.03);
          tl.to("#cf" + k, { opacity: 0, duration: 0.3, ease: "power1.in" }, WT(0, "excited", 3.3) + 0.35 + k * 0.03);
        }
        tl.to("#cal", { rotation: -2.4, duration: 0.22, ease: "power2.out" }, WT(0, "nervous", 5.4));
        tl.fromTo("#calQ", { opacity: 0, scale: 0.3, rotation: -14 },
          { opacity: 1, scale: 1, rotation: 0, duration: 0.26, ease: "back.out(2.2)", immediateRender: false }, WT(0, "nervous", 5.4) + 0.08);
        tl.to("#calQ", { opacity: 0, scale: 0.4, duration: 0.18, ease: "power1.in" }, E(0) - 0.5);
        tl.to("#cal", { rotation: 0, scale: 150 / 640, duration: 0.42, ease: "power3.inOut" }, E(0) - 0.46);
        tl.set("#cal", { opacity: 0 }, E(0) - 0.04);
        tl.fromTo("#motif", { opacity: 0, scale: 0.86 }, { opacity: 1, scale: 1, duration: 0.2, ease: "power2.out", immediateRender: false }, E(0) - 0.05);

        // ---- beat 1: focus box = "kau"; the four outside things drift outside the box ----
        tl.fromTo("#fbox", { opacity: 0, scaleX: 0.86, scaleY: 0.86 },
          { opacity: 1, scaleX: 1, scaleY: 1, duration: 0.34, ease: "power3.out", immediateRender: false }, S(1) + 0.08);
        tl.fromTo("#flab", { opacity: 0, y: -12 }, { opacity: 1, y: 0, duration: 0.22, ease: "power2.out", immediateRender: false }, S(1) + 0.28);
        ["#fa1", "#fa2", "#fa3", "#fa4"].forEach((s, k) => {
          tl.fromTo(s, { opacity: 0, scale: 0.5 }, { opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2)", immediateRender: false }, S(1) + 0.3 + 0.08 * k);
        });
        const tCtrl = WT(1, "control", L(1) * 0.7);
        tl.fromTo("#pulse", { opacity: 0.95, scale: 0.72 }, { opacity: 0, scale: 1.32, duration: 0.55, ease: "power2.out", immediateRender: false }, tCtrl);
        tl.fromTo("#motifDot", { scale: 1 }, { scale: 1.5, duration: 0.16, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }, tCtrl);
        tl.to("#fbox, #flab", { opacity: 0, duration: 0.2, ease: "power1.in" }, E(1) - 0.3);
        tl.to(".mini", { opacity: 0, duration: 0.18, ease: "power1.in" }, E(1) - 0.3);
        tl.to("#motif", { opacity: 0, scale: 0.8, duration: 0.2, ease: "power1.in" }, E(1) - 0.22);

        // ---- beat 2: market chart card with candlesticks, RM coin bounces, X badge ----
        tl.fromTo("#chart", { opacity: 0, y: 50, scale: 0.95 },
          { opacity: 1, y: 0, scale: 1, duration: 0.36, ease: "power3.out", immediateRender: false }, S(2) + 0.05);
        const dashEl = (sel) => {
          const n = q(sel);
          const len = n.getTotalLength();
          n.style.strokeDasharray = len;
          n.style.strokeDashoffset = len;
          return n;
        };
        const chAx = dashEl("#chAxes");
        tl.to(chAx, { strokeDashoffset: 0, duration: 0.4, ease: "power2.out" }, S(2) + 0.12);
        for (let k = 1; k <= 7; k++) {
          tl.fromTo("#cnd" + k, { opacity: 0, y: 28 }, { opacity: 1, y: 0, duration: 0.22, ease: "back.out(1.6)", immediateRender: false }, S(2) + 0.18 + 0.09 * k);
        }
        tl.fromTo("#coin", { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2)", immediateRender: false }, S(2) + 0.55);
        const tNaik = clampBeat(WT(2, "naik", 0.3), 2);
        tl.to("#coin", { y: -92, duration: 0.28, ease: "power2.out" }, tNaik);
        tl.to("#coin", { y: 0, duration: 0.3, ease: "bounce.out" }, tNaik + 0.28);
        const tTurun = clampBeat(WT(2, "turun", 1.1), 2);
        tl.to("#coin", { y: -70, duration: 0.26, ease: "power2.out" }, tTurun);
        tl.to("#coin", { y: 0, duration: 0.3, ease: "bounce.out" }, tTurun + 0.26);
        tl.fromTo("#xbadge", { opacity: 0, scale: 0.3, rotation: -120 },
          { opacity: 1, scale: 1, rotation: 0, duration: 0.26, ease: "back.out(2.4)", immediateRender: false }, clampBeat(WT(2, "bukan", L(2) * 0.6), 2));
        tl.to("#chart, #coin", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(2) - 0.26);

        // ---- beat 3: newspaper masthead + alert cards stack over it ----
        tl.fromTo("#news", { opacity: 0, y: 50, scale: 0.94 }, { opacity: 1, y: 0, scale: 1, duration: 0.36, ease: "power3.out", immediateRender: false }, S(3) + 0.04);
        [["#nc1", "berita", 0.25, -7], ["#nc2", "sentimen", 0.55, 5], ["#nc3", "ramai", 0.8, -2]].forEach((c) => {
          const t = clampBeat(WT(3, c[1], L(3) * c[2]), 3);
          tl.fromTo(c[0], { opacity: 0, x: 420, rotation: c[3] - 8 },
            { opacity: 1, x: 0, rotation: c[3], duration: 0.3, ease: "power3.out", immediateRender: false }, t);
        });
        tl.to("#xbadge", { scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, ease: "power2.out" }, S(3) + 0.2);
        tl.to("#news, #nc1, #nc2, #nc3", { opacity: 0, duration: 0.22, ease: "power1.in", stagger: 0.03 }, E(3) - 0.28);

        // ---- beat 4: economy building + big percent = things you cannot set ----
        tl.fromTo("#bldSvg", { opacity: 0, y: 46 }, { opacity: 1, y: 0, duration: 0.34, ease: "power3.out", immediateRender: false }, S(4) + 0.06);
        tl.fromTo("#pct", { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.32, ease: "back.out(1.8)", immediateRender: false }, clampBeat(WT(4, "kadar", 0.6), 4));
        tl.fromTo("#tgE", { opacity: 0, x: -50 }, { opacity: 1, x: 0, duration: 0.24, ease: "back.out(2)", immediateRender: false }, S(4) + 0.22);
        tl.fromTo("#tgK", { opacity: 0, x: -50 }, { opacity: 1, x: 0, duration: 0.24, ease: "back.out(2)", immediateRender: false }, clampBeat(WT(4, "kadar", 0.6), 4) + 0.1);
        tl.to("#xbadge", { scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, ease: "power2.out" }, S(4) + 0.2);
        tl.to("#bldSvg, #pct, #tgE, #tgK", { opacity: 0, duration: 0.22, ease: "power1.in", stagger: 0.02 }, E(4) - 0.27);

        // ---- beat 5: clock hands spin, stop, clock tilts ----
        const tSpin = Math.max(clampBeat(WT(5, "timing", L(5) * 0.65), 5) - (S(5) + 0.1), 0.4);
        tl.fromTo("#clockWrap", { opacity: 0, scale: 0.9 }, { opacity: 1, scale: 1, duration: 0.32, ease: "power3.out", immediateRender: false }, S(5) + 0.04);
        tl.fromTo("#ckHandM", { rotation: 0 }, { rotation: 1040, svgOrigin: "540 660", duration: tSpin, ease: "power2.out", immediateRender: false }, S(5) + 0.1);
        tl.fromTo("#ckHandH", { rotation: 0 }, { rotation: 88, svgOrigin: "540 660", duration: tSpin, ease: "power2.out", immediateRender: false }, S(5) + 0.1);
        tl.to("#clockWrap", { rotation: -8, duration: 0.3, ease: "back.out(1.6)" }, S(5) + 0.1 + tSpin);
        tl.to("#xbadge", { scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, ease: "power2.out" }, S(5) + 0.2);
        tl.to("#clockWrap", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(5) - 0.26);
        tl.to("#xbadge", { opacity: 0, scale: 0.4, duration: 0.2, ease: "power1.in" }, S(6) + 0.02);

        // ---- beat 6: receipt with readable rows, highlight + strikes ----
        tl.fromTo("#rcpt", { opacity: 0, y: 60, scale: 0.95 }, { opacity: 1, y: 0, scale: 1, duration: 0.36, ease: "power3.out", immediateRender: false }, S(6) + 0.08);
        const tHi = clampBeat(WT(6, "langganan", L(6) * 0.45), 6);
        tl.set("#rcHi", { opacity: 1 }, tHi);
        tl.fromTo("#rcHi", { scaleX: 0.2, transformOrigin: "0% 50%" },
          { scaleX: 1, duration: 0.26, ease: "power2.out", immediateRender: false }, tHi);
        const tSk0 = clampBeat(WT(6, "contohnya", L(6) * 0.55), 6, 0.5);
        const tSk1 = clampBeat(WT(6, "bocor", L(6) * 0.85), 6, 0.42);
        const skSpan = Math.max((tSk1 - tSk0) / 4, 0.14);
        for (let k = 0; k < 5; k++) {
          const t = tSk0 + skSpan * k;
          tl.set("#sk" + k, { opacity: 1, scaleX: 0 }, t);
          tl.to("#sk" + k, { scaleX: 1, duration: 0.2, ease: "power2.out" }, t);
          tl.to("#rcpt", { rotation: 0.7, duration: 0.07, yoyo: true, repeat: 1, ease: "power1.inOut" }, t);
        }
        tl.to("#rcpt", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(6) - 0.27);

        // ---- beat 7: SIMPANAN jar, RM coins drop in ----
        tl.fromTo("#tin", { opacity: 0, scaleY: 0.6 }, { opacity: 1, scaleY: 1, duration: 0.4, ease: "back.out(1.5)", immediateRender: false }, S(7) + 0.06);
        ["tetapkan", "simpanan", "dulu", "belanja"].forEach((w, k) => {
          const t = clampBeat(WT(7, w, 0.5 + 0.8 * k), 7, 0.4);
          tl.set("#tc" + k, { opacity: 1, y: -40 }, t);
          tl.to("#tc" + k, { y: 130, duration: 0.36, ease: "power2.in" }, t);
          tl.to("#tc" + k, { opacity: 0, duration: 0.1 }, t + 0.3);
          tl.to("#tin", { scaleY: 0.965, duration: 0.08, yoyo: true, repeat: 1, ease: "power1.inOut" }, t + 0.3);
        });
        tl.to("#tin, .tc", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(7) - 0.27);

        // ---- beat 8: objective target rings + example tags ----
        tl.set("#tgtSvg", { opacity: 1 }, S(8) + 0.05);
        [["#ring1", 0], ["#ring2", 0.14], ["#ring3", 0.28]].forEach((p) => {
          const n = dashEl(p[0]);
          const t = S(8) + 0.12 + p[1];
          tl.set(p[0], { opacity: 1 }, t);
          tl.to(p[0], { strokeDashoffset: 0, duration: 0.5, ease: "power2.inOut" }, t);
        });
        [["#tg1", "rumah"], ["#tg2", "pendidikan"], ["#tg3", "persaraan"]].forEach((p, k) => {
          const t = clampBeat(WT(8, p[1], L(8) * (0.55 + 0.15 * k)), 8, 0.4);
          tl.fromTo(p[0], { opacity: 0, x: -60, scale: 0.9 },
            { opacity: 1, x: 0, scale: 1, duration: 0.26, ease: "back.out(2.2)", immediateRender: false }, t);
        });
        tl.to("#tgtSvg", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(8) - 0.27);
        tl.to("#tg1, #tg2, #tg3", { opacity: 0, x: -40, duration: 0.2, ease: "power1.in", stagger: 0.03 }, E(8) - 0.27);

        // ---- beat 9: phone alerts named in words, then frozen and wiped ----
        tl.fromTo("#phone", { opacity: 0, y: 50, scale: 0.95 }, { opacity: 1, y: 0, scale: 1, duration: 0.36, ease: "power3.out", immediateRender: false }, S(9) + 0.05);
        ["panic", "market", "kejar", "berita"].forEach((w, k) => {
          for (let m = 0; m < 2; m++) {
            const idx = k * 2 + m;
            const t = clampBeat(WT(9, w, 0.4 + 0.5 * k), 9, 0.4) + m * 0.12;
            tl.fromTo("#pb" + idx, { opacity: 0, x: 280 }, { opacity: 1, x: 0, duration: 0.24, ease: "power3.out", immediateRender: false }, t);
          }
        });
        const tSweep = clampBeat(WT(9, "perasaan", L(9) * 0.85), 9, 0.55);
        tl.set("#pSweep", { opacity: 1, y: 0 }, tSweep);
        tl.to("#pSweep", { y: 560, duration: 0.32, ease: "power2.inOut" }, tSweep);
        tl.to("#pSweep", { opacity: 0, duration: 0.1 }, tSweep + 0.28);
        tl.to("#pb0, #pb1, #pb2, #pb3, #pb4, #pb5", { opacity: 0.18, duration: 0.18, stagger: 0.02 }, tSweep + 0.16);
        tl.to(".pb", { opacity: 0, duration: 0.18, stagger: 0.02 }, tSweep + 0.42);
        tl.to("#phone", { opacity: 0, duration: 0.22, ease: "power1.in" }, E(9) - 0.27);

        // ---- beat 10: four blocks stack, ticks pop, line draws, motif returns large ----
        for (let k = 0; k < 4; k++) {
          const t = clampBeat(WT(10, "empat", 0.3), 10) + k * 0.1;
          tl.fromTo("#blk" + k, { opacity: 0, y: 26 }, { opacity: 1, y: 0, duration: 0.22, ease: "power3.out", immediateRender: false }, t);
        }
        for (let k = 0; k < 4; k++) {
          const t = clampBeat(WT(10, "konsisten", L(10) * 0.6), 10, 0.4) + k * 0.08;
          tl.fromTo("#bt" + k, { opacity: 0, scale: 0.3 },
            { opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2.6)", immediateRender: false }, t);
        }
        const tLine = clampBeat(WT(10, "bahagian", L(10) * 0.85), 10, 0.35);
        tl.set("#blLine", { opacity: 1, scaleX: 0 }, tLine);
        tl.to("#blLine", { scaleX: 1, duration: 0.3, ease: "power3.out" }, tLine);
        tl.fromTo("#motif2", { opacity: 0, scale: 0.7 },
          { opacity: 1, scale: 1, duration: 0.24, ease: "back.out(2)", immediateRender: false }, tLine + 0.12);

        // ---- beat 11: end card ----
        tl.to(".hd, #hdrL, #hdrR, .blk, .bt, #blLine, #motif2", { opacity: 0, duration: 0.14 }, S(11) - 0.16);
        tl.set("#end", { opacity: 1 }, S(11) + 0.02);
        tl.fromTo("#endBar", { opacity: 1, scaleX: 0 }, { opacity: 1, scaleX: 1, duration: 0.34, ease: "power3.out", immediateRender: false }, S(11) + 0.05);
        const ctaHost = q("#endCta");
        B[11].words.forEach((w, j) => {
          const sp = el("span", "cw", w.w);
          sp.id = "cw" + j;
          ctaHost.appendChild(sp);
          const t0 = S(11) + 0.12 + w.ws, t1 = t0 + w.wd;
          tl.fromTo("#cw" + j, { opacity: 0, y: 18 },
            { opacity: 1, y: 0, duration: 0.16, ease: "power2.out", immediateRender: false }, t0);
          tl.set("#cw" + j, { backgroundColor: INK, color: LIME }, t0);
          tl.set("#cw" + j, { backgroundColor: "rgba(0,0,0,0)", color: INK }, t1);
        });
        const tCard = S(11) + B[11].dur + 0.06;
        tl.fromTo("#endCaps", { opacity: 0 }, { opacity: 1, duration: 0.3 }, tCard);
        tl.fromTo("#endRule", { opacity: 1, scaleX: 0 }, { opacity: 1, scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }, tCard + 0.05);
        tl.fromTo("#endDis", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.35, immediateRender: false }, tCard + 0.2);

        // clock ticks drawn in JS (12 marks)
        const tg = q("#ckTicks");
        for (let k = 0; k < 12; k++) {
          const a = k * Math.PI / 6;
          const r1 = 176, r2 = 194;
          const ln = document.createElementNS("http://www.w3.org/2000/svg", "line");
          ln.setAttribute("x1", (540 + Math.sin(a) * r1).toFixed(1));
          ln.setAttribute("y1", (660 - Math.cos(a) * r1).toFixed(1));
          ln.setAttribute("x2", (540 + Math.sin(a) * r2).toFixed(1));
          ln.setAttribute("y2", (660 - Math.cos(a) * r2).toFixed(1));
          ln.setAttribute("id", "ckTick");
          ln.setAttribute("stroke", "#111111");
          ln.setAttribute("stroke-width", "9");
          ln.setAttribute("stroke-linecap", "round");
          tg.appendChild(ln);
        }

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
