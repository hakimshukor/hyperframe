# hyperframe

Video compositions built with [Hyperframes](https://hyperframes.heygen.com) — HTML + GSAP timeline rendered to MP4 by the Hyperframes CLI (`hyperframes@0.10.65`).

Scaffolded with `hyperframes init hyperframe --resolution portrait` (1080x1920).

## Files

- `index.html` — the composition (timeline, clips, styling)
- `hyperframes.json` — project paths / media settings
- `package.json` — scripts: `dev`, `check`, `render`

## Local use

```bash
npm run dev     # start the Hyperframes Studio preview
npm run check   # lint + runtime validation
npm run render  # render index.html to MP4
```

## Render pipeline (planned)

GitHub Actions renders the composition on a standard runner, uploads the MP4 to Google Drive, and the runner discards its temp files when the job ends.
