# Dominic Obeng Koranteng — Portfolio

Static portfolio site. No build step, no framework, no dependencies beyond
Google Fonts. Drop the files in the repo root and GitHub Pages serves them as-is.

## Files

| File | Purpose |
|---|---|
| `index.html` | All page content |
| `styles.css` | Design system + layout |
| `script.js` | Theme toggle, mobile nav, scroll reveals, active-section tracking |

## Images the page expects

Keep these in the repo root (they're the filenames already in use):

- `nana.jpg` — portrait, best at 4:5 or square, ≥800px wide
- `THESIS.jpg` — mathematics performance project
- `PoultryTech.jpg` — poultry monitoring project
- `africare.jpg` — Africare chatbot

## Deploy

```bash
git add index.html styles.css script.js
git commit -m "Redesign portfolio"
git push origin main
```

Then: **Settings → Pages → Source: Deploy from a branch → `main` / `root`.**

## Design system

Colours and type live as CSS custom properties at the top of `styles.css`.

- Forest green `#1E5945` — primary accent, links, buttons
- Gold `#9A6B12` — reserved for award markers only, deliberately rare
- Bone `#F3F3EE` paper, near-black-green `#12150F` ink
- Instrument Serif (display) / IBM Plex Sans (body) / IBM Plex Mono (labels)

Dark theme is a separate token block under `[data-theme="dark"]`. It follows the
visitor's OS setting until they click the toggle, after which their choice sticks.

## To fill in later

- Add `Dominic_Resume.pdf` to the repo, then add a CV button to `.hero-actions`:
  `<a class="button button-quiet" href="Dominic_Resume.pdf" download>Download CV</a>`
- Timeline in the hero lists only dated milestones. Add your MSc year and the
  InnovAIMS Bootcamp year as extra `<li class="timeline-point">` entries when
  you have the exact dates.
