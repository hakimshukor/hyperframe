# K06 Design Rules (ReelForge rebuild)

- Palette: bone #F7F7F2, ink #111111, satu aksen lime #D7FF00. Latar gelap hanya s10 (ink penuh, teks bone).
- Tipografi: grotesk tebal; HERO 900, letter-spacing -0.045em; LABEL kecil tracked 0.16em; tanpa saiz badan pertengahan.
- Grid: margin 8vw; bar 84vw di 46vh; kaunter di atas kiri.
- Kotak/kad/panel/rounded chrome dilarang; hanya garis rambut & plat aksen lime (fungsian: highlight/plat teks).
- Satu lokus aksen per scene; motion masuk siap <0.4s; living loop mesti nampak berubah dalam strip 1fps.
- Determinisme: tiada Math.random/Date.now/fetch.
