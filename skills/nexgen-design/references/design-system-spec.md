# NexGen Design Specification (Framework- & Tool-Agnostic Reference)

Reference record of CSS tokens, geometric components, scroll math, and performance safeguards for applying NexGen Design across any web project.

---

## 1. Visual Tokens (CSS Custom Properties)

Adapt `--nx-accent` / `--nx-accent-2` to the host brand while keeping the dark/ivory architectural rhythm:

* **Dark Obsidian Surfaces:**
  * `--nx-obsidian: #070D16`
  * `--nx-navy-dark: #0B1420`
  * `--nx-obsidian-2: #0D1624`
  * `--nx-obsidian-card: #101B2D`
* **Light Ivory Surfaces:**
  * `--nx-ivory: #FAF8F3` (optionally paired with a `24px x 24px` subtle dot-grid background)
  * `--nx-cream: #F6F0E2`
* **Hairlines & Sharp Geometry:**
  * `--nx-hairline-dark: rgba(246, 240, 226, 0.14)` / `--nx-hairline-dark-strong: rgba(246, 240, 226, 0.28)`
  * `--nx-hairline-light: rgba(20, 36, 58, 0.14)`
  * `--nx-radius-sm: 4px`, `--nx-radius-md: 4px`, `--nx-radius-lg: 4px`, `--nx-radius-xl: 6px`
* **Typography:**
  * Display: `'Barlow Condensed', sans-serif` (`700`/`800`, uppercase)
  * Mono Telemetry: `'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace` (`400`/`500`/`700`, `0.12em–0.16em` letter spacing)
  * Body: `'Inter'`, `'Poppins'`, or the project's primary grotesk sans (`display=swap`)

---

## 2. Signature Components

* **Dual-Zone Square-Arrow CTA:** Mono uppercase label paired with a separated square arrow box (`overflow: hidden`) wrapping `.is-primary` + `.is-clone` glyphs that glide across on `:hover` (`cubic-bezier(0.625, 0.05, 0, 1)`). Supports right (`→`) and down (`↓`) variants.
* **Architectural Reticle Panel:** Dark card framed by 4 corner ticks (`::before`/`::after` L-brackets), mono pulse telemetry strip (`LIVE` dot + cursor `X / Y` readout), and subtle pointer-reactive 3D perspective tilt.
* **Hairline Architectural Ledgers:** Border-collapsed `1px` structural grid cells with hover accent line sweeps.
* **Interactive Split-Screen Configurator:** Pill selectors grouped by attribute that update a live monospace specification card and prefill form fields seamlessly.

---

## 3. Preloader, Page Transitions & Glowing Pointer

* **LCP-Safe Architectural Preloader:**
  * Full-viewport obsidian `#070D16` twin doors + bracketed mono telemetry card (`00%–100%` counter + progress bar).
  * Keep initial cold-session sweep short (`~280ms`) with immediate `.is-opening` split (`~400ms` door ease) and hard fail-safe (`~950ms`) so automated crawlers and cold visitors hit fast LCP.
  * Reuse `sessionStorage` so intra-session pages sweep in `~180ms`.
  * Intercept eligible same-origin `<a>` clicks (`!_blank`, `!download`, `!mailto:`, `!tel:`, `!#hash`, `!modifierKeys`) for a `~290ms` split-curtain close before navigating.
  * Attach a `pageshow` listener (`is-opening` + `is-done`, strip `is-leaving`) so browser Back/Forward (`bfcache`) never shows a stuck overlay.
* **Glowing Architectural Cursor & Specular Cards (Desktop `>= 1024px`, Fine Pointer):**
  * Two `pointer-events: none` fixed layers: outer radial gold aura (`170px -> 220px`) + crisp hairline reticle ring (`30px -> 44px`) with a center pip.
  * Drive via `rAF` lerp (`0.36` ring, `0.14` aura) that automatically stops when pointer motion settles (`0%` idle CPU).
  * Use pure `transform: translate3d(...)` and soft gradient alpha falloff—avoid `filter: blur(...)` on the moving cursor layer to prevent offscreen compositor repaints.
  * Track `--mx` / `--my` on hovered cards for a subtle radial specular glow without overwriting existing `::before`/`::after` accent bars.

---

## 4. Scroll Choreography & Sticky Formulas

* **Prerequisite:** `html, body { overflow-x: clip; }` across all desktop stylesheets (`>= 1024px`).
* **Smart Auto-Hide Navbar:** On desktop when `scrollY > 140` and scrolling down (no open menu/drawer), translate header cleanly out (`-140%`); reveal immediately on upward scroll.
* **Silky Wheel Inertia:** Desktop non-touch `wheel` lerp (`~0.115` damping) translating horizontal `deltaX` swipes into track progress and skipping internal scrollable overlays (`select`, `textarea`, drawers).
* **Sticky Hero Curtain:** Sticky hero (`z-index: 1`) scales subtly (`1 → 0.88`) and dims (`brightness 1 → 0.42`) as the opaque second chapter (`z-index: 2+`) overlaps it.
* **Pinned Horizontal Track:**
  * Stage height `225vh–240vh`, inner sticky frame `100vh`.
  * Progress: `--p-track = clamp01(stageProgress / 0.88)` so horizontal cards complete sliding cleanly before vertical unpinning.
  * Travel: `--h-travel = Math.max(0, lastCardRect.right - trackRect.left - (window.innerWidth - trackPaddingLeft))`. Recalculate on `load`, `resize`, and `document.fonts.ready`.
* **Twin Split-Door Curtain:**
  * Drive `--p-doors = clamp01((vh * 0.58 - sectionRect.top) / (vh * 0.50))` so doors part as the user reaches the section.
* **Chapter Telemetry HUD & Safe Labels:**
  * Scan tracked chapter elements in forward DOM order (`rect.top <= vh * 0.48`), highlight active tick, and include a `MOTION: ON / PAUSED` toggle button alongside `prefers-reduced-motion: reduce`.
  * Truncate long section headings cleanly at word boundaries (`clean.slice(0, maxLen).replace(/\s+\S*$/, '')`) rather than mid-word character slices, and assign via `textContent`.

---

## 5. Micro-Interactions, Wipes & Metric Count-Up

* **Masked `clip-path` Editorial Wipes:**
  * Animate below-fold display titles and non-door image containers from `clip-path: inset(0 0 100% 0)` -> `inset(0 0 0 0)` (`cubic-bezier(0.77, 0, 0.175, 1)`).
  * **Chromium `clip-path` Rule:** Because `inset(0 0 100% 0)` reduces the clipped intersection height to `0px`, never use `IntersectionObserver` with `threshold > 0`; observe at `threshold: 0` paired with a passive `scroll`/`resize` bounding-box sweep (`rect.top < vh * 0.94 && rect.bottom > 0`), and exempt hero `<h1>` and split-door stage content.
* **Magnetic CTA Pull & Directional Hairlines:**
  * On desktop fine pointers (`>= 1024px`), track cursor offset on primary CTA buttons via `--mag-x` / `--mag-y` (`clamp ±6px / ±5px`), springing back to `0px` on `mouseleave` (`cubic-bezier(0.22, 1, 0.36, 1)`).
  * Render nav/footer link underlines via GPU `transform: scaleX(0 -> 1)` with `transform-origin: right center` (idle) flipping to `left center` on `:hover`.
* **Scroll Metric Count-Up:**
  * Keep real numeric text in HTML for crawlers, apply `font-variant-numeric: tabular-nums`, and ease KPI/step numbers once when entering viewport (`prefers-reduced-motion` safe).
* **Print & CLS Hygiene:**
  * Add `width`/`height` attributes to logo/media `<img>` tags, `<link rel="preconnect">` before stylesheets, a keyboard skip-link, and `@media print` rules hiding fixed chrome/HUDs/preloaders.
