---
name: nexgen-design
description: >-
  Optional experimental "NexGen Design" preset (architectural editorial dark/ivory theme,
  sticky overlap curtain transitions, pinned horizontal card track, twin split-door wipe,
  silky wheel inertia, LCP-safe architectural preloader & page-transition curtain, GPU
  glowing cursor with card specular sheen, double arrow-swap buttons, and chapter telemetry
  HUD). Use ONLY when the user explicitly asks to apply, update, or reference NexGen Design
  (not mandatory for standard project updates). Compatible with Claude Code, VS Code Copilot,
  Cursor, Codex, Gemini CLI, and Open Agent Skills runners.
---

# NexGen Design (Optional Architectural Editorial Preset)

> **Optional / Non-Mandatory:** Apply or reference this design system **only when explicitly requested** ("apply NexGen Design", "use NexGen transitions", etc.), never automatically over a project's existing design system unless asked.

For exact CSS tokens, motion math formulas, and component templates across any stack (HTML/CSS/JS, WordPress, React, Next.js, Vue, Astro), read [references/design-system-spec.md](./references/design-system-spec.md).

## Core Design Philosophy

1. **Color & Surface Rhythm:** Pair deep obsidian/navy (`#070D16`, `#0B1420`, `#0D1624`) with warm ivory dot-grid interludes (`#FAF8F3`), restrained warm brass/gold (`#C49A43`) or crimson accent mapped to the target brand palette, and sharp `1px` hairline borders (`4px–6px` radii).
2. **Typography Trio:**
   - **Display:** `Barlow Condensed` (`700`/`800`, uppercase, tight `0.92–0.98` line-height) for hero and section statement titles.
   - **UI & Telemetry:** `JetBrains Mono` (`0.12em–0.16em` tracking, uppercase) for chapter bars (`01 / 07`), square-arrow buttons, eyebrows, breadcrumbs, and HUD readouts.
   - **Body:** High-readability sans (`Inter` / `Poppins`) for body copy and forms.
   - **Font Loading:** Always place `<link rel="preconnect">` for external font hosts before stylesheets and use `display=swap`.
3. **Overlap Curtain Transitions (Zero Blank Gaps):**
   - Keep hero backdrops `position: sticky; top: 0; z-index: 1` receding (`scale` + `brightness`) behind ascending `z-index: 2+` opaque curtains with a subtle `2px` accent top border and deep shadow.
   - Give all lower sections and `<footer>` explicit `position: relative; z-index: 3–6` and opaque backgrounds so sticky heroes never bleed through.
4. **Critical Sticky & Scroll Engineering Rules:**
   - `html, body` **must** use `overflow-x: clip;` (never `overflow-x: hidden;`) across all breakpoints so `position: sticky` never breaks.
   - Drive pinned horizontal tracks to finish at `88%` of stage scroll, compute `--h-travel` from `lastCard.right - trackRect.left - (innerWidth - padL)` on `load`, `resize`, and `document.fonts.ready`, and provide `←`/`→` buttons plus horizontal `deltaX` wheel mapping.
   - Open Twin Split Doors across `58% → 8%` of the viewport (`--p-doors`) so doors part naturally as the user scrolls into the section.
   - Update bottom-left Chapter HUDs in forward DOM order using `rect.top <= vh * 0.48` and match ticks by index; scroll sticky-hero tick clicks straight to `0`. Trim long chapter bar / HUD labels on word boundaries (never slice mid-word) and render via `textContent`.
5. **Preloader, Page Transitions & GPU Glowing Cursor:**
   - Keep any cold-load split-curtain preloader fast (`~280ms` sweep + `390ms` split open, `~950ms` fail-safe, faster `~180ms` intra-session, and `pageshow` `bfcache` restoration) so Lighthouse LCP stays fast.
   - On desktop fine pointers (`>= 1024px`), render a pure GPU-composited cursor aura + hairline reticle ring (`translate3d` without heavy `filter: blur` repaints), sleeping when idle and updating `--mx`/`--my` specular card highlights without clobbering existing border `::before`/`::after` pseudo-elements.
   - Wrap button glyphs (`→` / `↓`) with stacked primary + clone spans inside `overflow: hidden` for double arrow-swap hovers, and pair with subtle magnetic cursor pull (`--mag-x` / `--mag-y` clamped `±6px` on desktop fine pointers) plus directional GPU `scaleX` link underlines (`transform-origin: right -> left`).
   - Animate below-fold section headlines and portrait frames with masked `clip-path: inset(0 0 100% 0 -> 0 0 0 0)` wipes (`cubic-bezier(0.77, 0, 0.175, 1)`) using `IntersectionObserver` `threshold: 0` plus a passive scroll bounding-box fallback sweep—always exempt top-hero `<h1>` (for LCP) and split-door elements.
   - Animate KPI/step metric counters once in view with `font-variant-numeric: tabular-nums` while preserving static HTML numbers for SEO.
6. **SEO, Accessibility, Print & Asset Safeguards:**
   - Never split a multi-line brand lockup across separate heading tags—keep stacked lines inside a single semantic heading (`<h1>` / `<h3>` with `display: block` spans).
   - Include a focus-visible skip-to-content link, `@media print` cleanup hiding HUDs/cursors/preloaders, explicit `width`/`height` on logos (`CLS = 0`), compressed logo assets, and `prefers-reduced-motion` / `MOTION: PAUSED` overrides.
   - Flatten pinned stages below `1024px` and never hide interactive `<form>` elements or long legal prose behind scroll-reveal opacity.

## Workflow When Invoked

1. **Adapt to Target Brand & Stack:** Keep the target project's domain copy, logo colors, structured data, and functional routes intact—map NexGen tokens onto CSS variables rather than overwriting brand identity.
2. **Verify Before Finishing:**
   - Confirm sticky stages work (`overflow-x: clip` everywhere on `html, body`).
   - Confirm keyboard navigation, form submission, mobile viewports (`320px–1024px`), reduced motion, and `bfcache` back-button restoration.
   - Confirm `<meta>` SEO tags, single `<h1>` per page, intact multi-word headings, and fast cold-load paint.
