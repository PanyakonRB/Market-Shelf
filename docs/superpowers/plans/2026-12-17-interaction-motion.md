# Interaction Motion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Smooth, calm motion on every click: tab switch, filters, year, product dialog, images, pending list.
**Architecture:** CSS inside the existing `@media (prefers-reduced-motion:no-preference)` block plus a small JS block next to `animateView()` in `index.html`. View Transitions API for page swaps, with an instant fallback.
**Tech Stack:** plain HTML/CSS/JS, Playwright for checks.
**Spec:** docs/superpowers/specs/2026-12-17-interaction-motion-design.md

## Global Constraints
- No new libraries or CDN files. Each step ≤ 0.6 s. Nothing moves when `prefers-reduced-motion: reduce`.
- Revert baseline: `main` at 13e8fa9.

## Review Focus
- Fast repeated clicks (tab → tab, open → close → open dialog) must never leave the page or dialog stuck half-faded.
- Dialog closed by Esc, × button or the Edit button must still close (and the Admin page still open).
- Pill indicator must follow window resize and the phone bottom bar.
- Images that fail to load must not stay invisible.
- Reduced motion: everything appears instantly.

### Task 1: Sliding pill for nav and segmented controls
- [ ] `slidePills(root=document)`: for each `nav.tabs` and `.seg`, place one `<i class="ind">` under the item with `aria-current="page"` or `aria-pressed="true"`; first placement has no transition. Re-run on `aria-pressed`/`aria-current` changes (MutationObserver) and on resize.
- [ ] Check in Playwright: after clicking Catalog, `.ind` in `nav.tabs` matches the Catalog link's box.

### Task 2: Page cross-fade
- [ ] In `route()`, render inside `document.startViewTransition` when available, motion allowed and not the first render; header keeps `view-transition-name: hdr` with no cross-fade.
- [ ] Check: switching tabs 5× quickly leaves `#app` with the last tab's content, no errors.

### Task 3: Count-up for content stats
- [ ] Move the count-up into `countUp(b)` and also run it from `tagMotion()` for `.content .stats .stat>b` not yet counted (year switch redraws them).

### Task 4: Dialog grows from the clicked item
- [ ] Remember the last clicked `.card,.titem,.hlcard` rect; wrap `#dlg.showModal`/`close` with Web Animations (open .35 s, close .2 s); `cancel` (Esc) goes through the animated close; backdrop fades in with a 4px blur.
- [ ] Check: open then close via ×, via Esc; `dlg.open` is false afterwards.

### Task 5: Image fade-in and pending-list expand
- [ ] Images in `#app`/`#dlg` not yet complete get `.ld` and fade in on `load` or `error`.
- [ ] "Still to confirm" rows rise in with a 30 ms stagger; `::details-content` height eases where supported.

### Task 6: Verify and ship
- [ ] Playwright run at 1440 and 390, normal and reduced motion, no page errors; commit, push, PR.
