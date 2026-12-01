# CosmoKids — UI Design Specification

**Course:** COMP 4768 — Software Development for Mobile Devices
**Target stack:** Flutter (Dart) + Firebase, Flame for the Universe Builder canvas
**Purpose of this file:** a complete, self-contained design brief. Everything needed to rebuild the UI in Flutter is here — colours, fonts, spacing, every screen's layout, the planet data, and the Firebase data model.

Screenshots of all 8 screens are in `screens/` (one PNG per screen, plus `planet_cards.png` for the planet info cards). The reference implementation the screenshots came from is in `source/` (React + Tailwind — read it for exact values, do not port the framework).

---

## 1. Design tokens

### 1.1 Colours

| Token | Value | Use |
|---|---|---|
| `space.bg` | radial gradient, ellipse at top: `#1a1250` → `#05051a` (55%) | page / app background |
| `space.screen` | radial gradient, ellipse at top: `#2b1b5e` → `#0b0a24` (60%) | inside each phone screen |
| `violet` | `#7c3aed` / `#8b5cf6` | primary buttons, active tab |
| `fuchsia` | `#d946ef` | gradient partner for primary CTA |
| `amber` | `#fbbf24` / `#fcd34d` / `#fde68a` | points, streaks, highlights, fun facts |
| `cyan` | `#22d3ee` / `#7dd3fc` | labels, secondary accent, links |
| `pink` | `#ec4899` / `#f472b6` | avatar gradient, aurora glow |
| `emerald` | `#10b981` | "＋ Planet" action |
| `blue` | `#3b82f6` | "Save" action |
| `orange` | `#f97316` / `#fb923c` | mission progress, "Go", active mission chip |
| `text.primary` | `#FFFFFF` | headings, body |
| `text.muted` | white at 50–60% opacity | captions, subtitles |
| `text.faint` | white at 40% opacity | hints, footnotes |
| `line` | `rgba(255,255,255,.12)` | card borders, dividers |

### 1.2 Typography

- **Display font:** `Fredoka` (rounded, playful) — headings, planet names, big numbers, buttons.
- **Body font:** `Nunito` — everything else.
- In Flutter: `google_fonts: ^6.x`, `Fredoka()` and `Nunito()`.
- Letter-spaced small caps (`tracking-widest`, ~0.15em) is used for section labels such as `PLANET OF THE DAY` and `FLUTTER · FIREBASE · FLAME`.

### 1.3 Shape, glass, elevation

- **Radii:** small chips fully rounded; cards `24`; feature cards `28`; phone body `44`.
- **Glass card** (the repeated surface treatment):
  - border `1px rgba(255,255,255,.12)`
  - fill: linear gradient 135°, `rgba(255,255,255,.12)` → `rgba(255,255,255,.03)`
  - backdrop blur `14`
  - inner top highlight: `inset 0 1px 0 rgba(255,255,255,.15)`
  - In Flutter: `BackdropFilter(ImageFilter.blur(14))` inside a `Container` with the gradient + border + a top `BorderSide` highlight.
- **Phone frame (mockup only):** outline `6px #0f0f1f`, outer ring `7px rgba(167,139,250,.35)`, drop shadow `0 40px 90px -20px rgba(124,58,237,.7)`, cyan glow `0 0 60px -10px rgba(34,211,238,.35)`.
- **Aurora background:** three blurred radial blobs (violet `rgba(168,85,247,.35)`, cyan `rgba(34,211,238,.25)`, pink `rgba(236,72,153,.2)`) drifting slowly behind the content, `blur(40px)`.
- **Star field:** 5 small white radial dots at fixed positions, 70% opacity, behind screen content.

### 1.4 Motion (all optional, all disabled under `prefers-reduced-motion`)

- Phones float vertically ±10px, 6s ease-in-out, each with its own phase offset.
- Orbit rings rotate 360° over 40s, linear.
- Earth's cloud layer drifts horizontally over 30s.
- Aurora blobs drift 18s, alternating.

---

## 2. Planet rendering (the core visual asset)

Every planet is drawn with code — no images. Each is a circle built from four stacked layers:

1. **Base palette** (the planet's own gradient — exact values below).
2. **Texture layer:**
   - `grain` — fractal noise, `mix-blend-mode: overlay`, ~55% opacity. Applied to all planets except banded ones.
   - `bands` — fractal noise stretched vertically (`baseFrequency .004 .09`), rotated −8°, scaled 1.2, overlay blend. Used for Jupiter and Saturn.
   - `clouds` — fractal noise thresholded to white, tiled 200% wide, drifting horizontally. Earth only.
3. **Spherical shading:** `radial-gradient(circle at 30% 28%, rgba(255,255,255,.35), transparent 35%)` for the lit limb, plus `radial-gradient(circle at 75% 75%, rgba(0,0,0,.85), transparent 62%)` for the night side. Skipped for the Sun.
4. **Rim + halo:** inner rim glow in the planet's own colour, plus an outer glow of the same colour. The Sun gets a much stronger corona instead.

### 2.1 Planet palettes (exact CSS, translate to Flutter `RadialGradient` / `LinearGradient`)

```
Sun      radial-gradient(circle at 35% 35%, #fff6b0, #ffb703 45%, #fb5607)
Mercury  radial-gradient(circle at 35% 35%, #e5e5e5, #8d8d8d 60%, #4a4a4a)
Venus    radial-gradient(circle at 35% 35%, #fff1c1, #e9b45a 60%, #8a5a1c)
Earth    radial-gradient(ellipse 30% 22% at 40% 38%, #3f8f3a 60%, transparent 62%),
         radial-gradient(ellipse 18% 26% at 68% 62%, #5a8f3a 60%, transparent 62%),
         radial-gradient(ellipse 22% 12% at 30% 72%, #c2a56a 55%, transparent 60%),
         radial-gradient(circle at 40% 40%, #4aa3f0, #1a5fb4 60%, #0a2a5c)
Mars     radial-gradient(ellipse 30% 10% at 50% 6%, #fff 60%, transparent 70%),
         radial-gradient(ellipse 40% 14% at 45% 55%, #7a2c16 40%, transparent 70%),
         radial-gradient(circle at 40% 40%, #f08a5d, #c1440e 60%, #5a1a08)
Jupiter  linear-gradient(172deg, #e9d3b4 0 12%, #b9794a 12% 18%, #f1dcc0 18% 30%,
         #a86a3e 30% 37%, #e3c7a2 37% 52%, #c18556 52% 60%, #efd8bb 60% 74%,
         #9c6440 74% 80%, #dcbf9a 80%)
Saturn   linear-gradient(172deg, #f5e3b8 0 18%, #d9b27a 18% 26%, #f0d9a6 26% 45%,
         #c99b5f 45% 52%, #ead19c 52% 72%, #b88a52 72% 80%, #e6cc98 80%)
Uranus   radial-gradient(circle at 35% 35%, #d8fbff, #5fd3e6 60%, #1f7f99)
Neptune  radial-gradient(circle at 35% 35%, #a9c8ff, #3a5cff 60%, #16207a)
```

### 2.2 Halo colours

`Sun #ffb703 · Mercury #d4d4d4 · Venus #fde68a · Earth #7dd3fc · Mars #fb923c · Jupiter #fcd9a8 · Saturn #fde68a · Uranus #a5f3fc · Neptune #818cf8`

### 2.3 Special features (drawn on top of the base planet)

- **Jupiter:** a Great Red Spot — ellipse `#b3472a` at 80% opacity, ~22% x 12% of the planet's size, positioned at 55% left / 58% top, slightly blurred.
- **Saturn:** a full ring system. Behind the planet: a very wide flat ellipse (2.1x planet width, 0.55x tall) rotated -18deg, filled with concentric radial-gradient bands — `transparent 55%, #fde68acc 58%, #c9a36a99 66%, transparent 68%, #e8d3a0aa 72%, transparent 78%`. In front of the planet: a bottom arc (a half-ellipse whose `border-bottom` is 5% of the planet size in `#fde68acc`) so the ring visibly passes in front of the body.
- **Uranus:** a thin near-vertical ring — the same wide flat ellipse rotated 75deg, one faint band `#a5f3fc88` at 74% radius.
- **Mercury, Mars, Moon:** craters — four small circles at (25%,55%), (60%,30%), (55%,65%), (35%,25%) of the planet, sized 16%, 10%, 12% and 8% of it, filled with a radial gradient in the crater colour (`#5a5a5a` Mercury, `#6b2a12` Mars, `#666` Moon) plus a 1px inset shadow for depth.
- **Venus:** an extra drifting cloud/haze layer over the base at 60% opacity.
- **Mars:** a white polar cap across the top and dark surface patches.
- **Earth:** green continents, a tan desert patch, and drifting white clouds.
- **Sun:** bright corona, no night side, plus a slowly rotating ray halo — a `repeating-conic-gradient` of `#ffb70355` rays (6deg on / 8deg off), blurred 3px, masked to a ring around the disc.

**Flutter layering (a `Stack` per planet, back to front):** rotating Sun rays -> ring behind -> `PlanetOrb` (base + texture + shading + rim) -> craters -> Venus haze -> ring arc in front.

---

## 3. Screens

Global chrome: a bottom tab bar with 5 tabs — **Home, Explore, Build, Missions, Profile** — as a glass pill (`rounded-3xl`, `border rgba(255,255,255,.1)`, `bg white/5`, backdrop blur). The active tab is a violet pill (`bg-violet-500/40`). A status bar row sits above the content.

### Screen 01 — Home (tab: Home)

- **Top bar:** left = caption "Good evening" (10px, muted) over "Hi, Nova 👋" (display, 18px); right = a glass points chip `⭐ 1,240` and a 36px avatar circle, gradient `#f472b6 → #7c3aed`, with a white 30% ring.
- **Planet of the Day:** a full-width card, 160px tall, radius 28, gradient `135° violet-600 → fuchsia-600 → orange-400`, violet/fuchsia drop shadow. Content: label `PLANET OF THE DAY` (9px, letter-spaced, white 80%), planet name "Jupiter" (display 24px), a one-line fact (10px, white 85%, ~112px wide), and a white pill button "Explore →" with violet text. A 130px Jupiter orb is clipped in the bottom-right corner (offset −32, −32).
- **Shortcut tiles:** a 2-column grid, 8px gap. Left cell is a tall glass tile spanning 2 rows: a 36px rounded icon tile (`🪐`, cyan 25% background), then "Solar System" (14px semibold) and "9 worlds" (10px muted). Right column has two small glass tiles: `✨ Build` and `🏆 Ranks`.
- **Daily missions:** a glass row — a 44px progress ring built from a conic gradient (66% orange, rest white 12%) with an inner 32px dark circle showing `2/3`; then "Daily missions" (12px semibold) and "🔥 3-day streak · 1 left" (10px muted); then an orange pill "Go".
- **Flutter:** `Stack` for the hero card, `GridView`/`Row`+`Column` for tiles, `CircularProgressIndicator` (or a `CustomPainter` arc) for the ring.

### Screen 02 — Solar System (tab: Explore)

- **Header:** back chevron in a white/10 circle, title "Solar System" (display 20px), subtitle "Tap a planet to learn more".
- **Orbit view:** a 250×250 square. Four dashed orbit rings (`border rgba(255,255,255,.15)`, dashed) inset 25/50/75/100px, slowly rotating. The Sun (60px, strong amber corona) sits dead centre. Planets are placed on the rings: Neptune 22px, Saturn 30px, Earth 22px, Mars 16px.
- **Planet strip:** a 4-column grid, 8px gap, one glass tile per planet (24px orb + name at 9px), all eight planets.
- **Flutter:** `CustomPainter` for the rings, or `Transform.rotate` on ring containers; `Positioned` orbs inside a `Stack`.

### Screen 03 — Planet Details (tab: Explore) — the richest screen

- **Top row:** back circle · an amber chip `6th from Sun` (amber 15% background, amber-200 text) · a heart circle.
- **Hero:** a 96px Saturn with its ring, over a 112px amber blur halo.
- **Titles:** "Saturn" (display 24px, centred) · "The Ringed Jewel · Gas Giant" (10px muted).
- **Mode switch:** a pill of `white/10` containing `Junior` (violet, active) and `Explorer` (muted).
- **Six quick facts:** a 3-column grid of glass tiles, 10px, each an emoji icon over a value:
  `⌀ 120,536 km · ☀ 1.4B km · 🌙 146 moons · ⏱ 10.7 h day · 🗓 29.5 yrs · 🌡 −178°C`
- **Composition card (glass):**
  - "Size vs Earth": a 10px Earth and a 40px Saturn on a common baseline, with `9.4×` in display 18px amber on the right.
  - "Made of": a 8px-tall stacked bar — 96% amber (hydrogen), 3% cyan (helium), 1% pink (other) — with the caption `Hydrogen 96% · Helium 3% · Other`.
- **Fun fact card:** glass with an amber tint (`border amber/30`, `bg amber/10`) — `✨ Saturn is so light it could float in a giant bathtub!`
- **Flutter:** `SliverGrid` for facts, `LinearProgressIndicator`-style `Row` of `Expanded` flex children for the composition bar, `Stack` for the ringed hero.

### Screen 04 — Universe Builder (tab: Build)

- **Header:** "Universe Builder", subtitle "Up to 5 planets · 3 added".
- **Canvas:** a 220×220 `Stack` — two solid orbit rings, a 56px Sun with corona centred, and draggable planets: Uranus 26px, Earth 30px, Mars 18px. This is the Flame game surface.
- **Properties card (glass):** a row with `🌍 Aqua Prime` (semibold) and "Edit" (muted); then a "Size" label with a 6px track, 2/3 filled with a cyan→violet gradient; then a colour row of five 20px swatches (`#22d3ee`, `#a78bfa`, `#f472b6`, `#fbbf24`, `#34d399`) each with a white 20% ring.
- **Action row:** three equal rounded buttons — `＋ Planet` (emerald), `▶ Play` (violet), `Save` (blue).
- **Flutter:** a Flame `GameWidget` for the canvas, `Draggable`/`onPanUpdate` for placement, a `Slider` for size, a `Wrap` of swatch circles.

### Screen 05 — My Universes (tab: Build)

- **Header:** "My Universes", subtitle "Your saved creations".
- **Saved list:** three glass rows, each a 56px dark thumbnail holding a 30px orb, then a title (14px semibold) with `N planets · date` (11px muted), then a `⋮` menu.
  - `My First Universe · 4 planets · Nov 30` (Earth)
  - `Colourful System · 5 planets · Nov 28` (Venus)
  - `Ice World · 3 planets · Nov 26` (Uranus)
- **Universe Passport card:** `🛂 Universe Passport` / "Share a colourful summary card".
- **CTA:** a full-width cyan→emerald gradient pill `＋ Create New Universe`.
- **Flutter:** `ListView.separated` of glass tiles, `Share` + `RepaintBoundary` to export the passport card.

### Screen 06 — Space Missions (tab: Missions)

- **Header:** "Space Missions".
- **Category chips:** `Planet Order` (orange, active), `Match`, `Orbit` (white/10, muted).
- **Mission card (glass):** `🚀 Order from the Sun`, subtitle "Drag planets closest → farthest", a 6px progress bar 50% filled orange, then a 4-column grid of drop slots (56px, dashed white 30% border) — slots 1 and 2 filled with Mercury and Venus, slots 3 and 4 showing their numbers.
- **Tray:** two glass tiles with the remaining planets, Mars and Earth.
- **Meta row:** a `Junior · +50 pts` chip (white/10) and a timer `⏱ 0:42` (muted).
- **CTA:** a full-width violet→fuchsia gradient pill `✓ Check Order`.
- **Flutter:** `Draggable` + `DragTarget`, `Stopwatch`/`Timer` for the countdown, points awarded server-side.

### Screen 07 — Leaderboard (tab: Missions)

- **Header:** "Leaderboard", subtitle "Top space explorers this week".
- **Podium:** three centred columns — 2nd `GalaxyFox 2980★` on a 64px slate bar, 1st `StarRider 3250★` on a 96px amber bar, 3rd `AstroBee 2720★` on a 48px orange bar. Names 11px semibold, scores amber.
- **List:** glass rows with rank, name, score — `4 CometDash 2430 ★`, `5 SpaceWhale 2210 ★`, and the signed-in player `12 You · Nova 1240 ★` highlighted with a violet border and violet 20% fill.
- **Footnote:** `Nicknames only · scores verified by server` (10px, faint, centred).
- **Flutter:** a `Row` of `Column`s with fixed heights for the podium, `ListView` for the rest.

### Screen 08 — Adult Sign In (no tab bar)

- **Brand:** "CosmoKids" in display 36px, `Kids` in amber, centred; then "Grown-up sign in" (semibold) and "Save universes and track progress" (12px muted).
- **Fields:** two glass input rows, 48px tall — `✉ Email`, `🔒 Password`.
- **Mode switch:** a full-width pill, `Junior mode` (violet, active) | `Explorer mode`.
- **Buttons:** `Sign In` (violet→fuchsia gradient pill), `Create Account` (outlined, white 20% border).
- **Escape hatch:** `Continue as visitor →` in cyan, centred.
- **Decoration:** a 260px Earth clipped at the bottom edge, centred.
- **Flutter:** `FirebaseAuth` email/password, `signInAnonymously()` for the visitor path, mode stored in `SharedPreferences`.

---

## 4. Planet data (real figures — ship these, not the sample names)

| Planet | Type | Diameter | Year | Moons |
|---|---|---|---|---|
| Mercury | Rocky | 4,879 km | 88 days | 0 |
| Venus | Rocky | 12,104 km | 225 days | 0 |
| Earth | Rocky | 12,742 km | 365 days | 1 |
| Mars | Rocky | 6,779 km | 687 days | 2 |
| Jupiter | Gas giant | 139,820 km | 11.9 yrs | 95 |
| Saturn | Gas giant | 116,460 km | 29.5 yrs | 146 |
| Uranus | Ice giant | 50,724 km | 84 yrs | 28 |
| Neptune | Ice giant | 49,244 km | 165 yrs | 16 |

The planet cards section (`screens/planet_cards.png`) shows each planet as a 280px-wide glass card: a 110px orb clipped in the top-right corner, the type as a letter-spaced cyan caption, the name in display 24px, and a 3-column fact row (`Diameter`, `Year`, `Moons`). Cards lift 4px and gain a violet border on hover.

---

## 5. Firebase data model

```
users/{uid}
  nickname: string          # display name, never a real name
  role: "junior" | "explorer" | "adult"
  points: number
  streakDays: number
  createdAt: timestamp

universes/{uid}
  universes/{universeId}
    name: string
    planets: array<string>  # max 5
    color: string           # hex
    size: number            # 0..1
    createdAt: timestamp

missions/{missionId}
  title: string
  type: "order" | "match" | "orbit"
  difficulty: "junior" | "explorer"
  points: number
  timeLimitSeconds: number

scores/{uid}
  weekly: { weekId: number }
  total: number
```

**Security rules (minimum):**
- `users/{uid}` readable by the signed-in user; nickname readable by others for the leaderboard.
- Writes to `points` and `streakDays` only from a Cloud Function — never from the client.
- `scores` written only by a Cloud Function that validates the mission result server-side.
- `universes/{uid}/**` readable and writable only by that uid.
- Leaderboard served by a Cloud Function that returns ranks, so clients can't forge scores.
- Under-13 handling: no ad SDKs, no third-party analytics, no free-text chat, nicknames only, and a teacher/adult approval gate before an account is created.

---

## 6. Flutter implementation notes

**Packages:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `flame`, `google_fonts`, `shared_preferences`, `fl_chart` (optional), `share_plus`.

**Suggested structure:**

```
lib/
  main.dart
  app.dart                      # MaterialApp, theme, router
  theme/
    cosmo_colors.dart           # every hex from §1.1
    cosmo_text.dart             # Fredoka / Nunito text styles
    cosmo_shape.dart            # radii, glass BoxDecoration, gradients
  widgets/
    glass_card.dart             # the reusable glass surface (§1.3)
    planet_orb.dart             # §2 — takes a planet name + size
    phone_chrome.dart           # status bar + tab bar
    stat_chip.dart, mode_switch.dart, progress_ring.dart
  screens/
    home_screen.dart
    solar_system_screen.dart
    planet_details_screen.dart
    universe_builder_screen.dart
    my_universes_screen.dart
    space_missions_screen.dart
    leaderboard_screen.dart
    adult_sign_in_screen.dart
  models/planet.dart            # §4 as a const list
  services/
    auth_service.dart           # FirebaseAuth wrapper
    universe_service.dart       # Firestore CRUD
    score_service.dart          # Cloud Function calls only
  game/
    universe_game.dart          # Flame Game for the builder canvas
```

**Theme:** `MaterialApp(theme: ThemeData(fontFamily: Nunito, ...))`, dark only, `scaffoldBackgroundColor` = the `space.bg` gradient wrapped in a `DecoratedBox`, `ColorScheme.fromSeed(seedColor: #8b5cf6)`.

**Accessibility:** every planet orb needs a `Semantics` label ("Saturn, gas giant"); keep all text at 10px or larger on a 300px-wide phone mockup, which maps to 14sp+ in real Flutter; respect `MediaQuery.disableAnimations`.

---

## 7. Prompt to paste into ChatGPT

> Build a Flutter (Dart) app for a children's space-learning product called CosmoKids, backed by Firebase. The attached `DESIGN_SPEC.md` is the full design brief and `screens/` has a screenshot of every screen — match them. Create the theme, the reusable `GlassCard` and `PlanetOrb` widgets, then all 8 screens from §3, the `planet.dart` data model from §4, and the Firestore structure and security rules from §5. Use Flame for the Universe Builder canvas. Start with the theme and `PlanetOrb`, since everything else depends on them.
