# Interaction motion (short design)

**Why:** the site already animates on load and on scroll, but every click (tab, filter, year, product) swaps content instantly. The user wants the motion richer and prettier; it should stay calm, research-site tasteful.

**Goals**
1. Tab switch: the active nav pill slides to the new tab; the old page fades out while the new one fades in (View Transitions API, instant fallback).
2. Stat numbers count up from 0 in under 1 s when they first show.
3. Filter / category / packaging / year changes: grid cards and timeline rows stagger in; segmented-control pills slide to the chosen option.
4. Product dialog grows from the card that was clicked, backdrop blurs in; reverses on close.
5. Product images fade in once loaded.
6. "Still to confirm" list eases open.

**Non-goals:** no new libraries, no layout or content changes. **Anti-goals:** anything slow (>0.6 s per step), bouncy or that blocks clicking; anything that runs when the device asks for reduced motion.

**Approaches considered:** (a) plain CSS + small JS in index.html, using View Transitions where the browser has it — chosen: no dependencies, matches the existing motion code; (b) a motion library (GSAP/Motion One) — rejected, adds a CDN dependency the site doesn't need; (c) CSS only — rejected, can't do count-up, sliding pills or dialog-from-card.

**Baseline to revert to:** `main` at 13e8fa9.
