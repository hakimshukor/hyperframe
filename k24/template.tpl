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

      .card { position: absolute; background: #FFFFFF; border: 5px solid #111111; border-radius: 18px; box-shadow: 0 22px 0 rgba(17,17,17,0.10); }
      .illus { position: absolute; background: #D7FF00; border: 2px solid #111111; border-radius: 6px; padding: 4px 12px 5px; font-size: 19px; font-weight: 900; letter-spacing: 0.1em; }
      .ctitle { position: absolute; font-size: 21px; font-weight: 900; letter-spacing: 0.16em; }

      /* factsheet card */
      #ghostSheet { position: absolute; left: 116px; top: 288px; width: 780px; height: 700px; background: #FFFFFF; border: 5px solid #111111; border-radius: 20px; z-index: 3; opacity: 0; }
      #sheet { position: absolute; left: 150px; top: 260px; width: 780px; height: 700px; z-index: 4; opacity: 0; }
      #sheet .sTitle { left: 28px; top: 26px; }
      #sheet .illus { right: 26px; top: 24px; }
      .srow { position: absolute; left: 64px; right: 28px; height: 44px; display: flex; align-items: center; gap: 18px; }
      .srow .lab { width: 176px; height: 14px; border-radius: 4px; background: rgba(17,17,17,0.26); }
      .srow .bar { flex: 1; height: 14px; border-radius: 4px; background: rgba(17,17,17,0.14); }
      .srow .chip { position: absolute; left: -54px; top: 0; width: 44px; height: 44px; border-radius: 50%; background: #D7FF00; border: 4px solid #111111; display: flex; align-items: center; justify-content: center; font-size: 24px; font-weight: 900; opacity: 0; }
      .srow.hot .lab { background: #111111; }
      .stamp { position: absolute; left: auto; right: 26px; width: 86px; text-align: center; font-size: 15px; font-weight: 900; letter-spacing: 0.08em; background: #111111; color: #FFFFFF; padding: 4px 0 5px; border-radius: 4px; opacity: 0; }
      #sFoot1 { position: absolute; left: 28px; bottom: 82px; width: 420px; height: 11px; border-radius: 4px; background: rgba(17,17,17,0.16); }
      #sFoot2 { position: absolute; left: 28px; bottom: 54px; width: 300px; height: 11px; border-radius: 4px; background: rgba(17,17,17,0.10); }

      /* ruler */
      #ruler { position: absolute; left: 72px; top: 470px; width: 936px; height: 320px; z-index: 5; opacity: 0; transform-origin: left center; }
      #ruler .ctitle { left: 28px; top: 22px; }
      #ruler .illus { right: 24px; top: 20px; }
      #rulerSvg { position: absolute; left: 0; top: 60px; width: 936px; height: 170px; }
      #strike1 { position: absolute; left: 20px; top: 190px; width: 84px; height: 7px; background: #111111; transform-origin: left center; }
      .rtag { position: absolute; top: 250px; opacity: 0; font-size: 22px; font-weight: 900; letter-spacing: 0.06em; border: 3px solid #111111; border-radius: 8px; padding: 10px 16px 11px; background: #FFFFFF; }
      #tagTotal { left: 28px; background: #D7FF00; }
      #tagAnnual { left: 330px; }

      /* fees */
      #fees { position: absolute; left: 72px; top: 440px; width: 936px; height: 360px; z-index: 6; opacity: 0; }
      #fees .illus { right: 24px; top: 22px; }
      .fee { position: absolute; left: 0; right: 0; height: 84px; display: flex; align-items: center; justify-content: space-between; padding: 0 28px; background: #FFFFFF; border: 5px solid #111111; border-radius: 14px; box-shadow: 0 12px 0 rgba(17,17,17,0.08); }
      .fee .flab { font-size: 32px; font-weight: 900; letter-spacing: 0.02em; }
      .fee .fbar { width: 190px; height: 12px; border-radius: 4px; background: rgba(17,17,17,0.16); }

      /* footnote */
      #footnote { position: absolute; left: 72px; top: 440px; width: 936px; height: 360px; z-index: 6; opacity: 0; }
      #footnote .ctitle { left: 28px; top: 22px; }
      #footnote .illus { right: 24px; top: 20px; }
      .frow { position: absolute; left: 28px; right: 28px; height: 70px; display: flex; align-items: center; gap: 18px; }
      .frow .fline { flex: 1; height: 12px; border-radius: 4px; background: rgba(17,17,17,0.16); }
      .pill { font-size: 21px; font-weight: 900; letter-spacing: 0.05em; border: 3px solid #111111; border-radius: 999px; padding: 8px 16px; white-space: nowrap; background: #FFFFFF; }
      .pill.solid { background: #D7FF00; }
      #fnLine { position: absolute; left: 28px; bottom: 54px; width: 520px; height: 6px; background: #D7FF00; transform-origin: left center; }

      /* benchmark */
      #bench { position: absolute; left: 72px; top: 420px; width: 936px; height: 420px; z-index: 6; opacity: 0; }
      #benchMini { position: absolute; inset: 0; }
      .miniChart { position: absolute; top: 0; width: 442px; height: 400px; }
      #miniFund { left: 0; }
      #miniBench { left: 494px; }
      .miniChart .ctitle { left: 22px; top: 20px; }
      .miniChart .illus { right: 18px; top: 18px; }
      .miniChart svg { position: absolute; left: 12px; top: 84px; width: 418px; height: 290px; }
      #benchOverlay { position: absolute; left: 0; top: 0; width: 936px; height: 420px; opacity: 0; }
      #benchOverlay .ctitle { left: 26px; top: 20px; }
      #benchOverlay .illus { right: 22px; top: 18px; }
      #benchOverlay svg { position: absolute; left: 16px; top: 76px; width: 900px; height: 300px; }
      #badAxes { position: absolute; right: 26px; top: 62px; font-size: 20px; font-weight: 900; letter-spacing: 0.08em; color: #111111; background: #EDEDE4; border: 3px solid #111111; border-radius: 6px; padding: 6px 12px; opacity: 0; }
      #xMark { position: absolute; left: 438px; top: 130px; width: 120px; height: 120px; opacity: 0; }
      #sameTag { position: absolute; left: 50%; top: 352px; transform: translateX(-50%); font-size: 30px; font-weight: 900; letter-spacing: 0.04em; background: #D7FF00; border: 4px solid #111111; border-radius: 10px; padding: 12px 22px 13px; white-space: nowrap; opacity: 0; }

      /* holdings + gauge */
      #holdings { position: absolute; left: 72px; top: 360px; width: 936px; height: 560px; z-index: 6; opacity: 0; }
      #gridBox { position: absolute; left: 0; top: 56px; width: 540px; height: 540px; }
      .tile { position: absolute; width: 114px; height: 114px; background: #FFFFFF; border: 4px solid #111111; border-radius: 10px; }
      #topLab { position: absolute; left: 0; top: 0; font-size: 24px; font-weight: 900; letter-spacing: 0.14em; opacity: 0; }
      #gaugeBox { position: absolute; right: 0; top: 0; width: 360px; height: 560px; }
      #gaugeBox .ctitle { left: 6px; top: 0; }
      #gaugeBox .illus { right: 0; top: -4px; }
      #gaugeSvg { position: absolute; left: 0; top: 60px; width: 360px; height: 300px; }
      .glabs { position: absolute; left: 0; top: 356px; width: 360px; display: flex; justify-content: space-between; }
      .glabs span { text-align: center; font-size: 19px; font-weight: 900; font-stretch: 80%; letter-spacing: 0.01em; line-height: 1.05; }
      #g3 { position: absolute; left: 116px; top: 410px; width: 128px; text-align: center; font-size: 22px; font-weight: 900; background: #111111; color: #FFFFFF; border-radius: 8px; padding: 8px 0 9px; opacity: 0; }

      /* snapshot 4-up */
      #snap { position: absolute; left: 72px; top: 360px; width: 936px; height: 600px; z-index: 7; opacity: 0; }
      .snapP { position: absolute; width: 448px; height: 280px; background: #FFFFFF; border: 5px solid #111111; border-radius: 14px; box-shadow: 0 14px 0 rgba(17,17,17,0.08); }
      .snapP .slab { position: absolute; left: 18px; top: 16px; font-size: 22px; font-weight: 900; letter-spacing: 0.12em; }
      .snapP .illus { right: 14px; top: 12px; font-size: 14px; padding: 2px 8px 3px; }
      #snapP1 { left: 0; top: 0; }
      #snapP2 { left: 468px; top: 0; }
      #snapP3 { left: 0; top: 300px; }
      #snapP4 { left: 468px; top: 300px; }
      #snapFrame { position: absolute; left: -14px; top: -14px; width: 964px; height: 628px; border: 8px solid #D7FF00; border-radius: 22px; opacity: 0; }
      .spBar { position: absolute; height: 14px; border-radius: 4px; background: rgba(17,17,17,0.28); }
      .tbar { position: absolute; left: 18px; bottom: 18px; width: 50px; height: 10px; border-radius: 3px; background: rgba(17,17,17,0.22); }

      /* headlines */
      #heads .head { position: absolute; left: 72px; top: 1196px; width: 936px; opacity: 0; font-weight: 900; line-height: 0.99; letter-spacing: -0.03em; z-index: 12; }
      #heads .head .sm { font-size: 44px; letter-spacing: 0.0em; }
      #heads .head .hl { background: #D7FF00; padding: 0 12px 6px; border-radius: 6px; }

      /* end card */
      #end { position: absolute; inset: 0; z-index: 15; opacity: 0; background: #F7F7F2; }
      #endKicker { position: absolute; left: 72px; top: 200px; font-size: 26px; font-weight: 800; letter-spacing: 0.24em; color: rgba(17,17,17,0.55); }
      #endHead { position: absolute; left: 72px; top: 300px; width: 936px; font-size: 122px; font-weight: 900; line-height: 0.98; letter-spacing: -0.05em; }
      #endHead .cta { display: inline-block; background: #D7FF00; padding: 8px 18px 16px; margin-top: 16px; border-radius: 6px; }
      #endCta { position: absolute; left: 72px; top: 760px; font-size: 44px; font-weight: 900; letter-spacing: 0.02em; background: #111111; color: #FFFFFF; border-radius: 10px; padding: 16px 22px 18px; opacity: 0; }
      #endRule { position: absolute; left: 72px; top: 950px; width: 936px; height: 4px; background: #111111; transform-origin: left center; }
      #endDis { position: absolute; left: 72px; top: 1010px; width: 936px; font-size: 27px; font-weight: 600; line-height: 1.36; color: rgba(17,17,17,0.72); }
      #endNote { position: absolute; left: 72px; bottom: 120px; font-size: 22px; font-weight: 700; letter-spacing: 0.14em; color: rgba(17,17,17,0.45); }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="60.00" data-width="1080" data-height="1920">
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
      <div class="hdr" id="hdrL">FACTSHEET</div>
      <div class="hdr" id="hdrR">K24 · BM</div>

      <div id="ghostSheet"></div>

      <div id="sheet" class="card">
        <div class="ctitle sTitle">FUND FACTSHEET</div>
        <div class="illus">ILUSTRASI</div>
        <div class="srow" style="top:104px"><div class="lab"></div><div class="bar"></div></div>
        <div class="srow hot" data-n="1" style="top:162px"><div class="chip">1</div><div class="lab"></div><div class="bar"></div></div>
        <div class="srow" style="top:220px"><div class="lab"></div><div class="bar"></div></div>
        <div class="srow hot" data-n="2" style="top:278px"><div class="chip">2</div><div class="lab"></div><div class="bar"></div></div>
        <div class="srow" style="top:336px"><div class="lab"></div><div class="bar"></div></div>
        <div class="srow hot" data-n="3" style="top:394px"><div class="chip">3</div><div class="lab"></div><div class="bar"></div></div>
        <div class="srow" style="top:452px"><div class="lab"></div><div class="bar"></div></div>
        <div class="srow hot" data-n="4" style="top:510px"><div class="chip">4</div><div class="lab"></div><div class="bar"></div></div>
        <div id="sFoot1"></div>
        <div id="sFoot2"></div>
        <div class="stamp" style="top:164px">TARIKH</div>
        <div class="stamp" style="top:280px">TARIKH</div>
        <div class="stamp" style="top:396px">TARIKH</div>
        <div class="stamp" style="top:512px">TARIKH</div>
      </div>

      <div id="ruler" class="card">
        <div class="ctitle">PULANGAN IKUT TEMPOH</div>
        <div class="illus">ILUSTRASI</div>
        <svg id="rulerSvg" viewBox="0 0 936 170" xmlns="http://www.w3.org/2000/svg">
          <line x1="40" y1="60" x2="896" y2="60" stroke="#111111" stroke-width="5"/>
          <g stroke="#111111" stroke-width="5">
            <line x1="60" y1="60" x2="60" y2="92"/>
            <line x1="230" y1="60" x2="230" y2="92"/>
            <line x1="400" y1="60" x2="400" y2="92"/>
            <line x1="570" y1="60" x2="570" y2="92"/>
            <line x1="760" y1="60" x2="760" y2="92"/>
          </g>
          <g font-family="Archivo, sans-serif" font-weight="900" font-size="24" fill="#111111" text-anchor="middle">
            <text x="60" y="138">1Y</text>
            <text x="230" y="138">3Y</text>
            <text x="400" y="138">5Y</text>
            <text x="570" y="138">10Y</text>
            <text x="760" y="138">SINCE</text>
          </g>
          <g id="tickDots" stroke="#111111" stroke-width="5">
            <circle id="t1" cx="60" cy="60" r="14" fill="#FFFFFF"/>
            <circle id="t2" cx="230" cy="60" r="14" fill="#FFFFFF"/>
            <circle id="t3" cx="400" cy="60" r="14" fill="#FFFFFF"/>
            <circle id="t4" cx="570" cy="60" r="14" fill="#FFFFFF"/>
            <circle id="t5" cx="760" cy="60" r="14" fill="#FFFFFF"/>
          </g>
        </svg>
        <div id="strike1"></div>
        <div class="rtag" id="tagTotal">TOTAL RETURN</div>
        <div class="rtag" id="tagAnnual">ANNUALISED RETURN</div>
      </div>

      <div id="fees">
        <div class="ctitle" style="left:24px;top:22px">FEES</div>
        <div class="fee" style="top:74px"><div class="flab">SALES CHARGE</div><div class="fbar"></div></div>
        <div class="fee" style="top:174px"><div class="flab">MANAGEMENT FEE</div><div class="fbar"></div></div>
        <div class="fee" style="top:274px"><div class="flab">TRUSTEE FEE</div><div class="fbar"></div></div>
        <div class="illus">ILUSTRASI</div>
      </div>

      <div id="footnote" class="card">
        <div class="ctitle">NOTA KAKI</div>
        <div class="illus">ILUSTRASI</div>
        <div class="frow" style="top:96px"><div class="fline"></div><div class="pill solid">DAH DITOLAK</div></div>
        <div class="frow" style="top:180px"><div class="fline"></div><div class="pill">BAYAR DEPAN</div></div>
        <div class="frow" style="top:264px"><div class="fline" style="max-width:520px"></div></div>
        <div id="fnLine"></div>
      </div>

      <div id="bench">
        <div id="benchMini">
          <div class="miniChart card" id="miniFund">
            <div class="ctitle">FUND</div>
            <div class="illus">ILUSTRASI</div>
            <svg viewBox="0 0 400 260" xmlns="http://www.w3.org/2000/svg">
              <line x1="16" y1="236" x2="384" y2="236" stroke="#111111" stroke-width="3"/>
              <path id="pFundMini" d="M 24 206 C 74 196, 96 158, 136 164 S 196 190, 236 140 S 304 110, 346 128 S 372 118, 382 100" fill="none" stroke="#111111" stroke-width="9" stroke-linecap="round"/>
            </svg>
          </div>
          <div class="miniChart card" id="miniBench">
            <div class="ctitle">BENCHMARK</div>
            <div class="illus">ILUSTRASI</div>
            <svg viewBox="0 0 400 260" xmlns="http://www.w3.org/2000/svg">
              <line x1="16" y1="236" x2="384" y2="236" stroke="#111111" stroke-width="3"/>
              <path id="pBenchMini" d="M 24 188 C 74 170, 98 128, 136 144 S 186 166, 226 170 S 286 122, 334 116 S 370 102, 382 92" fill="none" stroke="#111111" stroke-width="9" stroke-linecap="round" stroke-dasharray="1 0"/>
            </svg>
          </div>
        </div>
        <div id="benchOverlay" class="card">
          <div class="ctitle">FUND vs BENCHMARK</div>
          <div class="illus">ILUSTRASI</div>
          <svg viewBox="0 0 900 300" xmlns="http://www.w3.org/2000/svg">
            <line x1="18" y1="270" x2="884" y2="270" stroke="#111111" stroke-width="3"/>
            <path id="pFundOverlay" d="M 24 252 C 120 232, 162 182, 250 192 S 380 222, 470 162 S 604 122, 704 152 S 826 142, 858 100" fill="none" stroke="#111111" stroke-width="10" stroke-linecap="round"/>
            <path id="pBenchOverlay" d="M 24 236 C 120 212, 172 150, 262 160 S 392 182, 482 136 S 614 96, 714 122 S 826 106, 858 76" fill="none" stroke="#111111" stroke-width="8" stroke-linecap="round" stroke-dasharray="16 12"/>
          </svg>
          <div id="badAxes">PAKSI TAK PADAN</div>
          <svg id="xMark" viewBox="0 0 120 120" xmlns="http://www.w3.org/2000/svg">
            <line x1="18" y1="18" x2="102" y2="102" stroke="#111111" stroke-width="14" stroke-linecap="round"/>
            <line x1="102" y1="18" x2="18" y2="102" stroke="#111111" stroke-width="14" stroke-linecap="round"/>
          </svg>
          <div id="sameTag">TEMPOH SAMA · PASARAN SAMA</div>
        </div>
      </div>

      <div id="holdings">
        <div id="topLab">TOP HOLDINGS</div>
        <div id="gridBox"></div>
        <div id="gaugeBox">
          <div class="ctitle">VOLATILITI</div>
          <div class="illus">ILUSTRASI</div>
          <svg id="gaugeSvg" viewBox="0 0 360 300" xmlns="http://www.w3.org/2000/svg"></svg>
          <div class="glabs">
            <span>VERY<br>LOW</span><span>LOW</span><span>MODERATE</span><span>HIGH</span><span>VERY<br>HIGH</span>
          </div>
          <div id="g3">3 TAHUN</div>
        </div>
      </div>

      <div id="snap">
        <div class="snapP" id="snapP1">
          <div class="slab">PULANGAN</div><div class="illus">ILUSTRASI</div>
          <svg viewBox="0 0 420 170" style="position:absolute;left:12px;top:86px;width:420px;height:170px" xmlns="http://www.w3.org/2000/svg">
            <line x1="16" y1="92" x2="402" y2="92" stroke="#111111" stroke-width="5"/>
            <circle cx="56" cy="92" r="10" fill="#D7FF00" stroke="#111111" stroke-width="4"/>
            <circle cx="156" cy="92" r="10" fill="#D7FF00" stroke="#111111" stroke-width="4"/>
            <circle cx="256" cy="92" r="10" fill="#D7FF00" stroke="#111111" stroke-width="4"/>
            <circle cx="356" cy="92" r="10" fill="#111111"/>
          </svg>
        </div>
        <div class="snapP" id="snapP2">
          <div class="slab">FEES</div><div class="illus">ILUSTRASI</div>
          <div class="spBar" style="left:18px;top:96px;width:330px"></div>
          <div class="spBar" style="left:18px;top:140px;width:250px"></div>
          <div class="spBar" style="left:18px;top:184px;width:300px"></div>
        </div>
        <div class="snapP" id="snapP3">
          <div class="slab">BENCHMARK</div><div class="illus">ILUSTRASI</div>
          <svg viewBox="0 0 420 170" style="position:absolute;left:12px;top:80px;width:420px;height:170px" xmlns="http://www.w3.org/2000/svg">
            <line x1="14" y1="144" x2="406" y2="144" stroke="#111111" stroke-width="3"/>
            <path d="M 22 128 C 90 112, 120 76, 180 86 S 270 112, 320 74 S 378 64, 402 48" fill="none" stroke="#111111" stroke-width="8" stroke-linecap="round"/>
          </svg>
        </div>
        <div class="snapP" id="snapP4">
          <div class="slab" style="font-size:19px">PEGANGAN + RISIKO</div><div class="illus">ILUSTRASI</div>
          <div id="miniTiles" style="position:absolute;left:18px;top:96px;width:220px;height:150px"></div>
          <svg viewBox="0 0 160 120" style="position:absolute;right:14px;top:104px;width:150px;height:108px" xmlns="http://www.w3.org/2000/svg">
            <path d="M 18 96 A 62 62 0 0 1 142 96" fill="none" stroke="#111111" stroke-width="14"/>
            <line x1="80" y1="96" x2="80" y2="52" stroke="#D7FF00" stroke-width="8" stroke-linecap="round"/>
          </svg>
        </div>
        <div id="snapFrame"></div>
      </div>

      <div id="heads">
        <div class="head" id="h1" style="font-size:112px"><span class="hl">BANYAK</span> NOMBOR<br>TERUS TUTUP</div>
        <div class="head" id="h2" style="font-size:98px"><span class="hl">EMPAT</span> NOMBOR JE</div>
        <div class="head" id="h3" style="font-size:88px">1 · PULANGAN<br>IKUT TEMPOH<br>JANGAN <span class="hl">1 TAHUN</span> JE</div>
        <div class="head" id="h4" style="font-size:82px">1 · 3 · 5 TAHUN<br>+ SEJAK MULA<br>TOTAL vs ANNUALISED</div>
        <div class="head" id="h5" style="font-size:104px">2 · FEES<br><span class="sm">SALES CHARGE · MANAGEMENT FEE · TRUSTEE FEE</span></div>
        <div class="head" id="h6" style="font-size:92px">BACA NOTA KAKI<br><span class="hl">DAH DITOLAK</span> vs BAYAR DEPAN</div>
        <div class="head" id="h7" style="font-size:92px">3 · BENCHMARK<br>TAK COMPARE,<br><span class="hl">TAK BERMAKNA</span></div>
        <div class="head" id="h8" style="font-size:88px">TEMPOH SAMA · PASARAN SAMA</div>
        <div class="head" id="h9" style="font-size:88px">4 · PEGANGAN TERATAS<br>+ RATING VOLATILITI</div>
        <div class="head" id="h10" style="font-size:90px">DUIT FUND<br>DUDUK MANA<br><span class="hl">AYUNAN 3 TAHUN</span></div>
        <div class="head" id="h11" style="font-size:86px">SEMUA ANGKA ADA TARIKH<br>LEPAS TU BOLEH BERUBAH</div>
        <div class="head" id="h12" style="font-size:104px">GAMBAR SATU MASA<br><span class="hl">BUKAN JANJI</span></div>
      </div>

      <div id="end">
        <div id="endKicker">EDUKASI UNIT TRUST</div>
        <div id="endHead">FACTSHEET:<br><span class="cta" style="letter-spacing:0.01em">4&nbsp;NOMBOR</span></div>
        <div id="endCta">LIKE · COMMENT · SHARE · FOLLOW</div>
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
        const TIMING = /*__TIMING__*/null;
        const B = TIMING.beats;
        const S = i => B[i].s;
        const L = i => B[i].L;
        const E = i => B[i].s + B[i].L;
        const q = s => document.querySelector(s);
        const qa = s => Array.from(document.querySelectorAll(s));
        const tl = gsap.timeline({ paused: true });

        // --- generated holdings tiles -------------------------------------
        const gridBox = q("#gridBox");
        for (let i = 0; i < 16; i++) {
          const t = document.createElement("div");
          t.className = "tile";
          const col = i % 4, row = Math.floor(i / 4);
          t.style.left = (col * 134) + "px";
          t.style.top = (row * 134) + "px";
          t.dataset.row = row;
          const tb = document.createElement("div");
          tb.className = "tbar";
          t.appendChild(tb);
          gridBox.appendChild(t);
        }
        const miniTiles = q("#miniTiles");
        for (let i = 0; i < 12; i++) {
          const m = document.createElement("div");
          m.style.position = "absolute";
          m.style.width = "62px";
          m.style.height = "40px";
          m.style.left = ((i % 3) * 74) + "px";
          m.style.top = (Math.floor(i / 3) * 48) + "px";
          m.style.background = i < 3 ? "#D7FF00" : "#FFFFFF";
          m.style.border = "3px solid #111111";
          m.style.borderRadius = "5px";
          miniTiles.appendChild(m);
        }

        // --- generated gauge ----------------------------------------------
        const gsvg = q("#gaugeSvg");
        const cx = 180, cy = 216, gr = 138;
        const pt = deg => {
          const a = deg * Math.PI / 180;
          return [cx + gr * Math.cos(a), cy + gr * Math.sin(a)];
        };
        const segColors = ["#ECECE3", "#DEDED3", "#CFCFC2", "#B6B6A8", "#111111"];
        for (let k = 0; k < 5; k++) {
          const a0 = 180 + k * 36 + 1.6;
          const a1 = 180 + (k + 1) * 36 - 1.6;
          const p0 = pt(a0), p1 = pt(a1);
          const path = document.createElementNS("http://www.w3.org/2000/svg", "path");
          path.setAttribute("d", `M ${p0[0].toFixed(1)} ${p0[1].toFixed(1)} A ${gr} ${gr} 0 0 1 ${p1[0].toFixed(1)} ${p1[1].toFixed(1)}`);
          path.setAttribute("fill", "none");
          path.setAttribute("stroke", segColors[k]);
          path.setAttribute("stroke-width", "30");
          gsvg.appendChild(path);
        }
        const needle = document.createElementNS("http://www.w3.org/2000/svg", "g");
        needle.setAttribute("id", "needle");
        const nline = document.createElementNS("http://www.w3.org/2000/svg", "line");
        nline.setAttribute("x1", cx); nline.setAttribute("y1", cy);
        nline.setAttribute("x2", cx); nline.setAttribute("y2", cy - gr + 38);
        nline.setAttribute("stroke", "#111111");
        nline.setAttribute("stroke-width", "9");
        nline.setAttribute("stroke-linecap", "round");
        needle.appendChild(nline);
        const hub = document.createElementNS("http://www.w3.org/2000/svg", "circle");
        hub.setAttribute("cx", cx); hub.setAttribute("cy", cy); hub.setAttribute("r", "15");
        hub.setAttribute("fill", "#D7FF00"); hub.setAttribute("stroke", "#111111"); hub.setAttribute("stroke-width", "5");
        gsvg.appendChild(needle);
        gsvg.appendChild(hub);
        gsap.set("#needle", { rotation: -80, svgOrigin: `${cx} ${cy}` });

        // --- progress bar --------------------------------------------------
        tl.fromTo("#progressFill", { scaleX: 0 }, { scaleX: 1, duration: TIMING.total, ease: "none" }, 0);

        // --- headlines -----------------------------------------------------
        for (let i = 0; i < 12; i++) {
          const h = q("#h" + (i + 1));
          tl.fromTo(h, { opacity: 0, y: 46 }, { opacity: 1, y: 0, duration: 0.4, ease: "power3.out", immediateRender: false }, S(i) + 0.02);
          tl.set(h, { opacity: 0 }, E(i) - 0.12);
        }

        // --- draw helper ---------------------------------------------------
        function prepDraw(sel) {
          const p = q(sel);
          const len = p.getTotalLength();
          p.style.strokeDasharray = len + "px";
          p.style.strokeDashoffset = len + "px";
          return p;
        }
        const drawIds = ["#pFundMini", "#pBenchMini", "#pFundOverlay", "#pBenchOverlay"].map(prepDraw);
        function draw(p, at, dur) {
          const len = p.getTotalLength();
          tl.to(p, { strokeDashoffset: 0, duration: dur, ease: "power2.out" }, at);
        }

        // --- 1: factsheet enters, slams shut -------------------------------
        tl.set("#sheet", { opacity: 1, scale: 0.86, scaleY: 1 }, S(0));
        tl.to("#sheet", { scale: 1, duration: 0.5, ease: "back.out(1.5)" }, S(0) + 0.04);
        tl.to("#sheet", { scaleY: 0.02, scale: 0.96, duration: 0.26, ease: "power2.in" }, S(0) + L(0) * 0.6);

        // --- 2: card reopens, four numbers light up ------------------------
        tl.to("#sheet", { scaleY: 1, scale: 1, duration: 0.45, ease: "back.out(1.6)" }, S(1) + 0.02);
        qa("#sheet .chip").forEach((c, i) => {
          tl.fromTo(c, { scale: 0, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.28, ease: "back.out(2)", immediateRender: false }, S(1) + 0.32 + i * 0.12);
        });
        tl.to("#sheet .hot .bar", { backgroundColor: "#D7FF00", duration: 0.25 }, S(1) + 0.25);
        tl.to("#sheet .srow:not(.hot)", { opacity: 0.32, duration: 0.3 }, S(1) + 0.3);
        tl.to("#sheet", { opacity: 0, duration: 0.18 }, S(2) - 0.16);

        // --- 3-4: period ruler ---------------------------------------------
        tl.set("#ruler", { opacity: 1, scaleX: 0.25 }, S(2) - 0.05);
        tl.to("#ruler", { scaleX: 1, duration: 0.45, ease: "power3.out" }, S(2));
        tl.fromTo("#strike1", { scaleX: 0 }, { scaleX: 1, duration: 0.3, ease: "power2.out", immediateRender: false }, S(2) + L(2) * 0.55);
        ["#t1", "#t2", "#t3", "#t5"].forEach((id, i) => {
          tl.to(id, { attr: { fill: "#D7FF00" }, duration: 0.2 }, S(3) + 0.16 + i * 0.26);
        });
        tl.fromTo("#tagTotal, #tagAnnual", { opacity: 0, y: -14 }, { opacity: 1, y: 0, duration: 0.32, stagger: 0.1, ease: "power2.out", immediateRender: false }, S(3) + L(3) * 0.5);
        tl.to("#ruler", { opacity: 0, duration: 0.18 }, S(4) - 0.16);

        // --- 5: fee strips --------------------------------------------------
        tl.set("#fees", { opacity: 1 }, S(4));
        qa("#fees .fee").forEach((el, i) => {
          tl.fromTo(el, { opacity: 0, y: 40 }, { opacity: 1, y: 0, duration: 0.36, ease: "back.out(1.6)", immediateRender: false }, S(4) + 0.15 + i * 0.13);
        });
        tl.to("#fees", { opacity: 0, duration: 0.18 }, S(5) + 0.02);

        // --- 6: footnote ----------------------------------------------------
        tl.set("#footnote", { opacity: 1 }, S(5) + 0.14);
        qa("#footnote .frow").forEach((el, i) => {
          tl.fromTo(el, { opacity: 0, y: 24 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, S(5) + 0.18 + i * 0.12);
        });
        tl.fromTo("#fnLine", { scaleX: 0 }, { scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }, S(5) + L(5) * 0.45);
        tl.fromTo("#footnote .pill", { scale: 0.8, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.3, stagger: 0.1, ease: "back.out(2)", immediateRender: false }, S(5) + L(5) * 0.52);
        tl.to("#footnote", { opacity: 0, duration: 0.18 }, S(6) - 0.16);

        // --- 7-8: benchmark -------------------------------------------------
        tl.set("#bench", { opacity: 1 }, S(6));
        tl.fromTo("#benchMini", { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.4, ease: "power2.out", immediateRender: false }, S(6) + 0.1);
        draw(drawIds[0], S(6) + 0.3, 0.9);
        draw(drawIds[1], S(6) + 0.45, 0.9);
        tl.to("#benchMini", { opacity: 0, duration: 0.18 }, S(7) + 0.04);

        tl.set("#benchOverlay", { opacity: 1 }, S(7) + 0.14);
        draw(drawIds[2], S(7) + 0.28, 1.0);
        draw(drawIds[3], S(7) + 0.4, 1.02);
        tl.fromTo("#badAxes", { opacity: 0 }, { opacity: 1, duration: 0.15, immediateRender: false }, S(7) + 0.78);
        tl.fromTo("#xMark", { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2)", immediateRender: false }, S(7) + 0.84);
        tl.to("#xMark", { opacity: 0, duration: 0.15 }, S(7) + 1.36);
        tl.to("#badAxes", { opacity: 0, duration: 0.2 }, S(7) + 1.36);
        tl.fromTo("#sameTag", { opacity: 0, scale: 0.82 }, { opacity: 1, scale: 1, duration: 0.35, ease: "back.out(1.8)", immediateRender: false }, S(7) + L(7) * 0.62);
        tl.to("#benchOverlay", { opacity: 0, duration: 0.18 }, S(8) - 0.16);

        // --- 9: holdings grid + gauge --------------------------------------
        tl.set("#holdings", { opacity: 1 }, S(8));
        qa("#gridBox .tile").forEach((t, i) => {
          tl.fromTo(t, { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.26, ease: "back.out(1.8)", immediateRender: false }, S(8) + 0.08 + i * 0.025);
        });
        tl.fromTo("#gaugeBox", { opacity: 0, x: 30 }, { opacity: 1, x: 0, duration: 0.45, ease: "power2.out", immediateRender: false }, S(8) + 0.15);

        // --- 10: top holdings lift, needle settles -------------------------
        tl.fromTo("#topLab", { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.3, ease: "power2.out", immediateRender: false }, S(9) + 0.18);
        qa('#gridBox .tile[data-row="0"]').forEach((t, i) => {
          tl.to(t, { y: -26, backgroundColor: "#D7FF00", duration: 0.34, ease: "power2.out" }, S(9) + 0.24 + i * 0.05);
        });
        tl.to("#needle", { rotation: 0, duration: 0.85, ease: "power2.out" }, S(9) + 0.25);
        tl.fromTo("#g3", { opacity: 0, scale: 0.8 }, { opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)", immediateRender: false }, S(9) + 0.8);
        tl.to("#holdings", { opacity: 0, duration: 0.18 }, S(10) - 0.16);

        // --- 11: dated sheet returns ---------------------------------------
        tl.set("#sheet", { opacity: 1, scale: 1, scaleY: 1 }, S(10));
        tl.set("#sheet .chip", { opacity: 0 }, S(10));
        tl.set("#sheet .hot .bar", { backgroundColor: "rgba(17,17,17,0.14)" }, S(10));
        tl.set("#sheet .srow:not(.hot)", { opacity: 1 }, S(10));
        tl.set("#ghostSheet", { opacity: 1 }, S(10) + 0.5);
        qa("#sheet .stamp").forEach((s, i) => {
          tl.fromTo(s, { opacity: 0, scale: 1.6 }, { opacity: 1, scale: 1, duration: 0.26, ease: "back.out(1.8)", immediateRender: false }, S(10) + 0.55 + i * 0.11);
        });
        tl.to("#sheet", { opacity: 0, duration: 0.18 }, S(11) - 0.16);
        tl.to("#ghostSheet", { opacity: 0, duration: 0.18 }, S(11) - 0.16);

        // --- 12: 4-up snapshot grid ----------------------------------------
        tl.set("#snap", { opacity: 1 }, S(11));
        qa("#snap .snapP").forEach((p, i) => {
          tl.fromTo(p, { opacity: 0, scale: 0.7 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.6)", immediateRender: false }, S(11) + 0.15 + i * 0.12);
        });
        tl.fromTo("#snapFrame", { opacity: 0, scale: 0.94 }, { opacity: 1, scale: 1, duration: 0.45, ease: "power2.out", immediateRender: false }, S(11) + L(11) * 0.7);
        tl.to("#snap", { opacity: 0, duration: 0.22 }, S(12) - 0.18);

        // --- 13: end card ---------------------------------------------------
        tl.set("#end", { opacity: 1 }, S(12));
        tl.fromTo("#endCta", { scale: 0.9, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.45, ease: "back.out(1.7)", immediateRender: false }, S(12) + 0.12);
        tl.fromTo("#endRule", { scaleX: 0 }, { scaleX: 1, duration: 0.5, ease: "power2.out", immediateRender: false }, S(12) + 0.3);
        tl.fromTo("#endDis, #endNote", { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.4, stagger: 0.1, ease: "power2.out", immediateRender: false }, S(12) + 0.45);

        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
