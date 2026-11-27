# Spatterisle — Build Specification

> Portfolio app 241, batch pending. This document is the complete brief for
> building this application. Read all of it before writing any code. Anything
> not specified here is your decision, but must stay consistent with section 3.

**One-line positioning:** Hold the wet road to charge a slide, then release to hop the chicken to the next island.

| Field | Value |
| --- | --- |
| Product name | Spatterisle |
| Bundle identifier | `com.spatterisle.highway` |
| Domain | https://spatterisle-highway.pro |
| Contact URL | https://spatterisle-highway.pro/contact-us |
| Deployment target | iOS 17.0 |
| Swift version | 6.2, strict concurrency `complete` |
| Devices | iPhone (portrait, landscape left, landscape right) and iPad (all orientations) |
| Interface style | Dark |
| Asset prefix | `spi_` |
| User-Agent | `Spatterisle/1.0 (iOS; +https://spatterisle-highway.pro)` |

---

## 1. Non-negotiable constraints

1. **No CocoaPods.** Dependencies come from Swift Package Manager, a local
   in-repo package, a vendored source folder, or nothing at all — per section 3.
2. **No shared code with other portfolio apps.** Business rules are re-implemented
   here under this app's own type names.
3. **All code, identifiers, comments, UI copy and the README are in English.**
4. **No launch gate, no WebView shell, no remote configuration, no analytics.**
   Guideline 4.2 (Minimum Functionality): this is a native SwiftUI product, not
   a web browsing experience. WKWebView / SFSafariViewController as UI is a
   reject. Push notifications, Core Location, and sharing do not make a
   browser or a thin catalog into an App Store app.
5. **Guideline 5.1.1 (Privacy):** never direct the user to grant camera access.
   A pre-permission screen may exist; the proceed button is **Continue** or
   **Next**, never "Allow camera", "Enable camera", "Grant camera", or a bare
   Allow/Enable that triggers `requestAccess`. The system alert is the only Allow.
6. **No CI files.** No `bitrise.yml`, no `Scripts/`, no `metadata/` folder.
7. **Assets are AI-generated.** No stock photography. SF Symbols may support
   small affordances but must never be the primary iconography.
8. **The app must build clean** with
   `xcodegen generate && xcodebuild -scheme Spatterisle -destination 'generic/platform=iOS' build`.
9. **Nothing may echo another app in this batch** in naming, layout or visuals.
10. **This is not a calorie meal-slot tracker** unless family is `food_tracker`.
   Do not invent food logging to fill the brief.

---

## 2. Product core

The product is offline-first. No account, no sign-in, no ads, no in-app purchase,
no analytics SDK, no remote config. All user data stays on the device.

A player holds the wet highway to slide a chicken onto the next rain-slick island and keep the run alive.

### 2.1 User flow

1. Press and hold the road to charge the slide toward the next island while rain speeds shift.
2. Release on the island pad to land, write a HopMark, and spawn the next island ahead.
3. Miss the pad and watch the run end with a PlungeMark and the best chain saved.
4. Open Records from the toolbar sheet to read island chains and wet-streak bests.
5. Open Settings to reset bests or read rain-band legend copy.

### 2.2 Essential behaviour

- Single hold-release gesture driving 60 fps SpriteKit motion with SwiftUI chrome
- Three parallax depth layers: grey sky, wet asphalt lane, foreground rain streaks
- Wet asphalt charge curve that lengthens jump distance while holding
- Three rain speed bands that multiply charge rate and animate streak density
- Puddle tiles that mirror the chicken sprite on the road surface
- Persisted RunRecord with best islandIndex and last HopMarks via UserDefaults+Codable
- Offline play with no IAP, ads, wallet, or network calls

---

## 3. Uniqueness assignment for Spatterisle

| Axis | Assigned value |
| --- | --- |
| Architecture | **Roost ADT fold (Roosted | Charging | Airborne); the highway is a fold over Runs; Hold accumulates wetCharge and folds Roosted to Charging; Release applies jumpDistance and folds Charging to Airborne; a pad hit writes HopMark and folds Airborne to Roosted; a miss writes PlungeMark; Hold on Airborne is refused; Release below minCharge writes ShortMark and folds Charging back to Roosted without Airborne; empty run writes Fog** |
| UI approach | **SwiftUI CoreImage filters · material** |
| Naming convention | **Spatterisle / wet-highway lexicon (Highway, Island, HopMark, PlungeMark, ShortMark, WetCharge, RainBand, PuddleTile, RunRecord, Fog)** |
| File organization | **By spatterisle role (Highway, Island, Run, HopMark, PlungeMark, ShortMark, WetCharge, RainBand, PuddleTile, RunRecord)** |
| Dependency strategy | **None (zero external dependencies) · no SPM entry, no CocoaPods, no vendored source; UIKit, Core Graphics, AVFoundation and URLSession only** |
| Design direction | **paper · terminal · branded** |
| Typography | **SF Pro Rounded** |
| Navigation pattern | **Highway-locked chrome (the SpriteKit highway never leaves; Records and Settings arrive as sheets; hold and release fuse on Run; no tab bar)** |
| AI art style | **16 bit pixel art · tactile** |
| Functional twist | **Charge-then-roost (Hold charges wet asphalt; Release commits jump; Hold during Airborne refused; ShortMark on under-charged Release)** |
| Persistence | **UserDefaults+Codable · one RunRecord root holding runs, HopMarks, PlungeMarks, best islandIndex, encoded under a single key with debounced save after each mark** |
| Screen composition | see 3.6 |

### 3.0 Product concept

This is the product the contracts below are assigned to. Do not substitute another.

**Family** — novel

**Core** — A player holds the wet highway to slide a chicken onto the next rain-slick island and keep the run alive.

**Audience** — Players who want a one-gesture offline arcade run on a grey storm road—not a drill radar trainer, not a tap-hop roof climber, and not a gambling skin.

**User flow**

1. Press and hold the road to charge the slide toward the next island while rain speeds shift.
2. Release on the island pad to land, write a HopMark, and spawn the next island ahead.
3. Miss the pad and watch the run end with a PlungeMark and the best chain saved.
4. Open Records from the toolbar sheet to read island chains and wet-streak bests.
5. Open Settings to reset bests or read rain-band legend copy.

**Essential features**

- Single hold-release gesture driving 60 fps SpriteKit motion with SwiftUI chrome
- Three parallax depth layers: grey sky, wet asphalt lane, foreground rain streaks
- Wet asphalt charge curve that lengthens jump distance while holding
- Three rain speed bands that multiply charge rate and animate streak density
- Puddle tiles that mirror the chicken sprite on the road surface
- Persisted RunRecord with best islandIndex and last HopMarks via UserDefaults+Codable
- Offline play with no IAP, ads, wallet, or network calls

**Twist** — Charge-then-roost fold (Roosted | Charging | Airborne). Home is the highway. Hold while Roosted folds to Charging and accumulates wetCharge on asphalt; Release while Charging folds to Airborne and applies jumpDistance = baseJump + wetCharge × wetGain. A legal landing on the next Island pad writes HopMark, clears wetCharge, and folds Airborne back to Roosted. Release that misses the pad writes PlungeMark and ends the run. Hold while Airborne is refused (second impulse blocked—unit tests must reject). Release with wetCharge below minCharge writes ShortMark and keeps Roosted without leaving the pad. Simulator seed places the chicken Roosted on island 0 with island 1 already generated in range and rain band Medium active, so the first Hold is live before frame one. Home verb: roost-the-next-island—not echo-a-drill and not tap-hop roofs.

**Why this is not a repeat** — This is the mandated Rain Highway chicken game from the Make-a-game brief: one hold-release verb on wet asphalt with three rain speeds and puddle reflections, implemented as SwiftUI plus SpriteKit at 60 fps—not the skill_drills radar trainer (Quintain), not the rainbet tap-roof hop variant, not a crash-tower score chase, and not a metric_capacity or food_tracker clone. family=novel because the catalog has no family whose screens and flows are hold-charge island hopping on a storm road; craft states the testable wet-charge invariant explicitly.

### 3.0a Craft from the shipped portfolio

Full craft is in KNOWLEDGE.md. Follow it. Do not copy type names or layouts.
- Home: Full-bleed grey-storm highway: SwiftUI hosts one edge-to-edge SpriteKit scene (sky band, wet road band, foreground rain). The chicken stands on the current Island pad; the next Island is visible ahead. One gesture: press-and-hold anywhere on the road charges slide distance on wet asphalt; release sends the chicken along the lane toward the targeted pad.
- Invariant: While Roosted, Hold accumulates wetCharge per frame at rate baseRate × rainBandMultiplier (rainBand cycles Slow | Medium | Dash on a seeded three-speed schedule). On Release, jumpDistance = baseJump + wetCharge × wetGain (wet asphalt lengthens the jump). Landing succeeds iff the chicken centroid enters the next Island hit rect and vertical speed is below landCap; success appends HopMark, increments islandIndex, resets wetCharge. Miss (water or overshoot) appends PlungeMark and ends the run. Best islandIndex persists. Unit tests must assert: (1) longer hold on wet road → longer jump given same release timing, (2) rainBandMultiplier changes wetCharge slope, (3) Release while phase is Airborne is refused (no-op, no second impulse).
- Never: Wagering, deposits, loot boxes, casino branding, camera permission, barcode scan, remote catalog search, WKWebView/Safari shell, or a decorative mini-game tab that is not the highway.
- Desk `watch_rate`: OLS s/day vs day; R²; DU/DD/CU/CL/CD spread; COSC |dev|≤4.
- Taste DNA is section 7.6. Do not invent a second look.
- A TabView with exactly three tabs is the factory stamp — use two or four-to-five destinations, or a different chrome. `-ReviewScreen today|log|goals` are launch keys, not tabs.

### 3.1 Architecture contract

Spatterisle models play as a pure Roost ADT fold across three aggregate phases (`Roosted | Charging | Airborne`), where the highway is a deterministic fold over persisted `Run` values and an empty ledger yields `Fog`. On the root `Highway`, the home verb is `roostNextIsland`: holding while `Roosted` folds the phase to `Charging` and accumulates `WetCharge` per frame at `baseRate * rainBandMultiplier`, while releasing above `minCharge` folds `Charging` to `Airborne` with `jumpDistance = baseJump + wetCharge * wetGain`. Entering the next `Island` hit rectangle with vertical speed below `landCap` appends a `HopMark`, increments `islandIndex`, resets `WetCharge`, and folds `Airborne` back to `Roosted`, whereas missing the pad appends a `PlungeMark` and ends the run. Releasing below `minCharge` appends a `ShortMark` and folds `Charging` directly back to `Roosted` without entering `Airborne`, and any hold or release impulse attempted while `Airborne` is strictly refused as a no-op that unit tests must reject. Under `#if targetEnvironment(simulator)`, `spi.demo.v1` seeds `Roosted` on island 0 with island 1 generated in range, `RainBand.medium` active, and prior run history loaded so the primary hold-to-charge verb is immediately live on frame one.

Put a short comment block at the top of each principal type stating the role it
plays in this architecture. The README must justify the pattern for this product.

### 3.2 UI contract

SwiftUI hosts an edge-to-edge 60 fps SpriteKit highway scene layered with CoreImage filter treatments and subtle material HUD strips along the top and bottom safe edges. Three parallax depth bands render the storm sky, the wet asphalt lane with `PuddleTile` vertical reflections of the chicken sprite, and foreground rain streaks whose angle and density shift across `Slow`, `Medium`, and `Dash` bands. Tactical status readouts sit on flat paper-inspired terminal rules with a single bright cursor indicator, keeping the full-bleed road unobstructed and honoring `@Environment(\.accessibilityReduceMotion)` by replacing sheet travel and streak parallax surges with clean opacity fades.

### 3.3 Naming contract

Convention: Spatterisle / wet-highway lexicon (Highway, Island, HopMark, PlungeMark, ShortMark, WetCharge, RainBand, PuddleTile, RunRecord, Fog).

Examples to follow: `HighwaySceneController`, `RoostPhase`, `WetChargeAccumulator`, `RainBandSchedule`, `PuddleTileNode`, `HopMark`, `PlungeMark`, `ShortMark`, `RunRecordStore`

### 3.4 Dependency contract

Zero external dependencies with no Swift Package Manager entries, no CocoaPods, and no vendored third-party source. The binary imports only Apple system frameworks: SwiftUI, SpriteKit, CoreImage, CoreGraphics, UIKit, and Foundation. Because `scanner` is `no scanner` and `search_api` is `none`, the target never imports AVFoundation or Vision for capture and makes zero `URLSession` or network calls.

### 3.5 Navigation contract

Navigation uses highway-locked chrome with no `TabView` and no root back button. The full-bleed `Highway` playfield never leaves the root window; pressing and holding anywhere on the asphalt charges and releases the jump directly on the canvas. Top-rail 44pt minimum hit targets with `.contentShape(Rectangle())` open `Records`, `RainBand` cadence guide, and `Settings` as modal sheets that scale from 0.96 to 1.0 with fade and dismiss via a dedicated `Close` action.

### 3.6 Screen composition contract

Run-root highway (Run is the hold-release playfield; Records and Settings arrive as sheets; no tab bar)

1. `Highway` (`-ReviewScreen today`): full-bleed SpriteKit storm road with live `Roosted | Charging | Airborne` chicken, puddle reflections, terminal HUD strip showing current island chain, active `RainBand` (`Slow | Medium | Dash`), and live `WetCharge` gauge. 2. `Records` sheet (`-ReviewScreen log`, `-ReviewScreen history`): terminal-ruled ledger of persisted runs, best island chains, `HopMark` streaks, `ShortMark` counts, and `PlungeMark` endings, plus a full-page `Fog` empty state when cleared. 3. `Bands` sheet (`-ReviewScreen goals`, `-ReviewScreen bands`): rain-band multiplier breakdown (`Slow`, `Medium`, `Dash`), charge slope comparison, and wet-asphalt jump distance table. 4. `Settings` sheet (`-ReviewScreen settings`): haptic commit toggle, Reduce Motion status, destructive confirmation to reset `RunRecord` bests, and a tappable support Contact URL.

Section 5 lists the logical functions that must exist. This section decides how
they are grouped into actual screens. Where the two disagree, this section wins.

A TabView with exactly three tabs is the factory stamp — use two or four-to-five destinations, or a different chrome. `-ReviewScreen today|log|goals` are launch keys, not tabs.

---

## 4. Target file organization

Scheme: **By spatterisle role (Highway, Island, Run, HopMark, PlungeMark, ShortMark, WetCharge, RainBand, PuddleTile, RunRecord)**

```
Spatterisle/
  Spatterisle/
  App/
    SpatterisleApp.swift
    ReviewScreenRouter.swift
  Highway/
    HighwayView.swift
    HighwayScene.swift
    PuddleTileNode.swift
  Island/
    IslandGenerator.swift
    IslandPad.swift
  Run/
    RoostPhase.swift
    RunFold.swift
  WetCharge/
    WetChargeCurve.swift
  RainBand/
    RainBand.swift
    RainBandSchedule.swift
  Marks/
    HopMark.swift
    PlungeMark.swift
    ShortMark.swift
  RunRecord/
    RunRecord.swift
    RunRecordStore.swift
    SimulatorSeed.swift
  Sheets/
    RecordsSheetView.swift
    BandsSheetView.swift
    SettingsSheetView.swift
    FogEmptyStateView.swift
  Design/
    Tokens.swift
  Assets.xcassets/
```

Adapt the leaf files to the architecture, but the top-level shape is fixed. Do
not create a `Utils/` or `Helpers/` dumping ground.

---

## 5. Screens

Build the screens named in section 3.6. The labels below are logical;
actual type names follow this app's naming convention.

### 5.1 Onboarding
Three to four pages. Explains the product, writes initial settings, sets a
completion flag. Skip still writes sensible defaults. Re-runnable from Settings.

### 5.2 Single hold-release gesture driving 60 fps SpriteKit motion with SwiftUI chrome
A first-class screen for **Single hold-release gesture driving 60 fps SpriteKit motion with SwiftUI chrome**. Must render empty, populated and error states.

### 5.3 Three parallax depth layers: grey sky, wet asphalt lane, foreground rain streaks
A first-class screen for **Three parallax depth layers: grey sky, wet asphalt lane, foreground rain streaks**. Must render empty, populated and error states.

### 5.4 Wet asphalt charge curve that lengthens jump distance while holding
A first-class screen for **Wet asphalt charge curve that lengthens jump distance while holding**. Must render empty, populated and error states.

### 5.5 Three rain speed bands that multiply charge rate and animate streak density
A first-class screen for **Three rain speed bands that multiply charge rate and animate streak density**. Must render empty, populated and error states.

### 5.6 Puddle tiles that mirror the chicken sprite on the road surface
A first-class screen for **Puddle tiles that mirror the chicken sprite on the road surface**. Must render empty, populated and error states.

### 5.7 Persisted RunRecord with best islandIndex and last HopMarks via UserDefaults+Codable
A first-class screen for **Persisted RunRecord with best islandIndex and last HopMarks via UserDefaults+Codable**. Must render empty, populated and error states.

### 5.8 Offline play with no IAP, ads, wallet, or network calls
A first-class screen for **Offline play with no IAP, ads, wallet, or network calls**. Must render empty, populated and error states.

### 5.9 Settings
Holds: re-run onboarding, reset all data (confirmed), and the contact link to
the domain contact-us URL.

### 5.10 Twist screen
See section 12. The twist needs at least one screen of its own plus a surface on the home screen.


---

## 6. Domain model

Minimum entities, named per this app's convention:

- **Single hold-release gesture driving 60 fps SpriteKit motion with SwiftUI chrome** — named per this app's convention.
- **Three parallax depth layers: grey sky, wet asphalt lane, foreground rain streaks** — named per this app's convention.
- **Wet asphalt charge curve that lengthens jump distance while holding** — named per this app's convention.
- **Three rain speed bands that multiply charge rate and animate streak density** — named per this app's convention.
- Plus whatever the twist in section 12 requires.


---

## 7. Design system

Direction: **paper · terminal · branded**

### 7.1 Palette

| Token | Hex | Use |
| --- | --- | --- |
| `background` | `#111111` | Screen background |
| `surface` | `#2D2D2D` | Cards, rows, sheets |
| `ink` | `#FFFFFF` | Primary text and icons |
| `accent` | `#D97706` | Primary action, key figure, progress fill |
| `muted` | `#ABABAB` | Secondary text, dividers, disabled |

The scaffold already wrote these exact values to `Spatterisle/DesignTokens.swift`
(`DesignTokens.bg`, `.surface`, `.ink`, `.accent`, `.muted`, plus
`DesignTokens.fontFamily`). Reach every colour through `DesignTokens` — a
typed accessor on top of it is fine. Keep the file and its hex values; do not
move them into `Assets.xcassets` and never hard-code a hex string anywhere else.

### 7.2 Typography

Family: **SF Pro Rounded**

Uses SF Pro Rounded for oversized single-word display headers and primary island counters paired with monospaced tabular digits for terminal status rails, `WetCharge` readouts, and `YYYYMMDD` day keys. Display titles stay short and wide (1 to 2 lines with `.fixedSize(horizontal: false, vertical: true)`) so flexible siblings never clip headlines, while body copy sits at comfortable ~17pt editorial measure and scales cleanly through AX5 Dynamic Type via `@ScaledMetric`.

Define a type scale of at most six steps behind one accessor and use only those
steps. Text stays legible at the largest Dynamic Type size.

### 7.3 Layout

- One base spacing unit (4 or 8 pt); only multiples of it.
- Corner radius and elevation are fixed by section 7.4, not chosen per screen.
- Every interactive element is at least 44x44 pt.

### 7.4 Component contract

Corner radius: **4pt** for cards, sheets and primary surfaces; **2pt** for chips, badges and small controls. Reach both through one accessor. Never a bare literal number, and never zero — a hard edge is not this app's design direction.

Elevation: **hairline+fill** — a 1pt hairline border plus a flat fill tint, reused everywhere a surface sits above another.

Primary control: **soft card** — primary actions live inside a rounded card using the radius below, not a flat row with no fill.

This is arithmetic, not a suggestion: every card, sheet, chip and button in this app uses these two radii and this elevation style. Do not introduce a second radius or a second elevation style.

### 7.5 Custom rendering scope

This app's `ui` axis is **SwiftUI CoreImage filters · material**.

If that approach uses anything beyond stock SwiftUI/UIKit controls — `Canvas`, `CALayer`, Metal, SceneKit, SpriteKit, RealityKit, a hand-drawn `UIViewRepresentable`, or any other pixel-level custom rendering — confine it to exactly one hero surface on one screen (the mechanic's home view, or the one screen this axis exists to showcase). Every other screen — every list, every settings screen, every sheet, every secondary surface — is built from stock components: `List`, `Form`, `NavigationStack`, `TabView`, `Button`, `.sheet`, native `Text`/`Image`. A second custom-rendered surface elsewhere in the app is a defect, not a stylistic choice.

If **SwiftUI CoreImage filters · material** is already fully native (no custom drawing layer), this section is satisfied automatically — there is nothing to confine.

The `ui` axis value is an implementation choice. It must never appear as a user-visible section title or label.

### 7.6 Taste DNA

Aesthetic: **editorial** (Editorial: measure, rules, type hierarchy, almost no boxes.)

Reference system: **paper** — steal rhythm and restraint, not their colours or logos.

Mood: **Paper-textured, print-inspired design with minimal colors, clean serif/sans typography, and tactile surface qualities.**.

Home rhythm (`terminal`, comfortable): Monospace rail, status first, one bright cursor. No cards.

Editorial: measure, rules, type hierarchy, almost no boxes. Layout `terminal`, density comfortable. Kit 4/2, hairline+fill, soft card. Palette recipe `branded`. Press scale 0.97, 140-180ms ease-out. Sheets scale 0.96 to 1 plus fade. Reduce Motion: opacity only. Reduce Motion: fade only. Do not invent a second radius or a second accent.

Type move: Oversized single word, then silence. Reference type feel: editorial.

Motion (`snap`): Press scale 0.97, 140-180ms ease-out. Sheets scale 0.96 to 1 plus fade. Reduce Motion: opacity only.

Voice (`tactical`): Status-first. Noun plus state. 'Scan failed. Try again.'

Anti-slop from KNOWLEDGE.md applies. Taste never overrides contrast, 44pt hits, VoiceOver labels, or Reduce Motion.

---

## 8. UI and UX quality bar

Every item here is a defect if it is missing. Do not treat this as advice.

**Layout**

- Respect safe areas on every screen. Nothing sits under the notch, the Dynamic
  Island or the home indicator.
- iPhone allows portrait, landscape left, and landscape right. iPad allows all
  four orientations. Keep both lists in the Info settings, and let a rotated
  screen scroll instead of clipping.
- No layout shift when asynchronous data arrives. Reserve the final size up
  front, or use a redacted placeholder of the same dimensions.
- Long product names must truncate gracefully, never push a number off screen.
  Numbers win; names truncate.
- Sibling cards, images and titles never overlap. Each cell owns its frame;
  `scaledToFill` is clipped to that cell. A chopped headline or two canvases
  in one slot is a defect, not a collage.
- Every headline, amount, and button title is fully visible. Do not give display
  type a fixed height shorter than the font, and do not let a sibling with
  `maxHeight: .infinity` compress it. When the column is taller than the screen,
  scroll it. `.clipped()` frames an image cell; it never wraps text.
- Minimum tap target 44x44 pt for every interactive element, including small
  icon buttons and list accessories.
- Pick one base spacing unit and use only multiples of it. No arbitrary values.

**Keyboard**

- The grams field uses `.decimalPad`, and the decimal separator matches the
  user's locale.
- Content scrolls out from under the keyboard. The focused field is always
  visible.
- Tapping outside the field, or scrolling, dismisses the keyboard.
- Validate on the fly: reject negative and non-numeric input rather than
  crashing the parser later.

**Loading and state**

- Every asynchronous operation has a visible loading state.
- Guard against the spinner flash: if the work finishes in under 150 ms, do not
  show a spinner at all.
- Every list has a designed empty state containing a primary action, not just a
  sentence of text.
- Every error state offers a retry, and states plainly what failed.
- Disable the primary button while its action is in flight so it cannot be
  double-tapped into a double push or a duplicate entry.

**Typography and accessibility**

- All text scales with Dynamic Type. Verify at the largest accessibility size:
  nothing may clip or overlap.
- Every icon-only control has an `accessibilityLabel`. Decorative images are
  marked as decorative so VoiceOver skips them.
- Colour is never the only signal. Pair it with a label, a shape or an icon.
- Honour Reduce Motion: replace movement-heavy transitions with a fade.
- Meet contrast requirements against the palette in section 7. Check the muted
  colour against the background specifically; that is where these palettes fail.

**Formatting**

- Format every number with `NumberFormatter`, never string interpolation. Group
  separators and decimal separators must follow the locale.
- Energy is shown as a whole number of kcal. Macros are shown with at most one
  decimal place.
- Round only at the point of display. Stored values keep full precision.
- Day boundaries use `Calendar.current.startOfDay(for:)` in the user's current
  time zone. Handle the day changing while the app is open, and handle the
  short and long days that daylight saving produces.
- Unknown macro values render as a dash or the word "unknown", never as 0.

**Motion and feedback**

- One haptic on a successful commit (a food logged, a target saved). No haptic
  on navigation.
- Animations are short (0.2 to 0.35 s) and use a single shared easing curve.
- Nothing animates on first appearance of a screen except an intentional entry
  transition.

**Navigation**

- The root screen has no back button. `.navigationTitle` is a screen name, never
  the product name. A back control titled with the app name is a defect: it
  reads as a button that returns to this same app.
- A sheet dismisses with Close and owns its stack. Do not push it onto a stack
  whose title is the product name.
- Back always works and never loses entered data without asking.
- A destructive action (delete a log row, reset all data) is confirmed.
- Modal sheets can always be dismissed; there is no dead end.
- Deep state is restorable: relaunching returns the user to a sane screen.


Every item here is a defect if it is missing. Section 7.4 fixed the numbers —
this is where they have to show up on screen.

**Hierarchy and density**

- Every screen has exactly one dominant element (a hero number, a canvas, a
  primary card) that the eye lands on first. A screen where every element has
  equal weight reads as a spreadsheet, not a product.
- Related content is grouped into a card or a section with the elevation
  style from 7.4, not left floating on the bare background.
- Unused flat background is not "minimal" — see the density rule in
  `KNOWLEDGE.md`. If a screen has room left after the mechanic and the
  content, add a secondary surface (a stat strip, a recent-activity card, a
  related-item row), not a `Spacer`.

**Components**

- Every card, sheet, chip, row and button in the app uses the corner radius
  and elevation from section 7.4. No screen introduces its own radius or its
  own shadow value "just for this one card".
- Buttons have a pressed state (`ButtonStyle` with a scale or opacity change
  on `isPressed`) and a disabled state that is visibly different, not just
  non-interactive.
- Chips and badges are pill or rounded-rect shaped per 7.4, never a bare
  `Text` with no background sitting where a control is expected.
- A functional control (add, filter, sort, close, more, share, delete) is an
  SF Symbol inside a properly hit-targeted `Button`. SF Symbols are fine and
  expected here — section 16 only bans them as the app's primary brand
  iconography (app icon, empty-state hero, onboarding art), which is what the
  generated assets in section 13 are for.

**Depth and material**

- At least one surface in the app (a sheet, a modal, a floating toolbar) uses
  the elevation style from 7.4 to visibly sit above the content behind it.
  A flat app with no depth anywhere reads as a wireframe.
- Icons and generated art sit on the surface colour from 7.1, never directly
  on a colour that makes their edges disappear.

**Motion as feedback, not decoration**

- The one dominant element in a screen (7.4's primary control, the mechanic's
  hero) responds visibly to touch: a scale, a colour shift, a haptic — pick
  at least one. A control that looks identical pressed and unpressed reads as
  broken, not calm.

**Taste DNA (section 7.6)**

- Home uses the assigned layout family and density. Three identical equal-weight
  cards, a leftover bento hole, or a second column structure copied down the
  page is a defect.
- Copy follows the assigned voice. No em-dash, no elevate/unlock/seamless, no
  emoji, no SECTION 01 labels.
- Motion follows the assigned personality and honours Reduce Motion with a fade.
  One signature motion per view. No glow stacked on glass stacked on spring.
- Tokens by intent: the live verb wears accent; delete does not wear primary.


---

## 9. Concurrency

The target builds with Swift 6.2 and `SWIFT_STRICT_CONCURRENCY = complete`. It
must compile with **zero concurrency warnings**. Warnings here become crashes
later, so they are not negotiable.

- All UI types are `@MainActor`. Annotate the type, not individual methods.
- Any value crossing an actor boundary is `Sendable`. Prefer immutable structs
  of primitives.
- Do not use `@unchecked Sendable`. If it is genuinely unavoidable, it needs a
  comment explaining what guarantees the safety.
- No mutable global state. No `static var` that is written after launch.
- Networking and storage APIs are `async` and honour cancellation. When the
  search query changes, cancel the in-flight task; do not let a stale response
  overwrite fresh results.
- Use structured concurrency. Avoid `Task.detached` unless there is a stated
  reason. Never fire a `Task` that outlives the view without owning it.
- Never use `DispatchQueue.main.asyncAfter` to paper over an ordering problem.
  Fix the ordering.
- `Timer` and notification observers are invalidated in `deinit` or on
  disappear.


---

## 10. Persistence engineering

Chosen technology: **UserDefaults+Codable · one RunRecord root holding runs, HopMarks, PlungeMarks, best islandIndex, encoded under a single key with debounced save after each mark**

Persists a single `Codable` root `RunRecord` struct inside `UserDefaults` under key `spi.run_record.v1`, storing completed runs, `HopMark` chains, `PlungeMark` terminal events, `ShortMark` under-charges, and the all-time best `islandIndex` keyed by integer day in `YYYYMMDD` form. Writes are debounced right after each mark commit, and Simulator launches seed initial realistic chains once behind `spi.demo.v1` inside `#if targetEnvironment(simulator)`.

This app persists to **files on disk**. The following are mandatory.

- Write atomically. Either `Data.write(to:options: .atomic)` or write to a
  temporary file and `FileManager.replaceItemAt`. A non-atomic write that is
  interrupted leaves a truncated file and the app will not launch.
- Create the containing directory with
  `withIntermediateDirectories: true` before the first write.
- Every document carries a `schemaVersion` field from version 1, and the decoder
  switches on it.
- Decoding failure must be recoverable: keep the previous good file as a
  `.backup`, fall back to it, and if that also fails start from empty state and
  tell the user. Never crash on a corrupt file.
- All file IO happens off the main thread. The main thread never blocks on disk.
- Debounce writes during rapid edits, but force a flush when `scenePhase`
  becomes `.inactive` or `.background`, and after any destructive action.
- Exclude caches from backup with `URLResourceValues.isExcludedFromBackup` where
  appropriate; user data belongs in Application Support and should be backed up.
- Keep an explicit in-memory source of truth and treat the file as a projection
  of it, so a failed write never leaves the UI showing data that does not exist.


Regardless of technology:

- One seam between domain logic and storage; the UI never touches storage types.
- Writes survive a force-quit. Do not rely on `applicationWillTerminate`.
- Provide `resetAllData()`, used by tests and reachable from Settings.

---

## 11. Networking

- One client type owns both Open Food Facts endpoints.
- Set `User-Agent` on every request. Open Food Facts throttles clients that do
  not identify themselves.
- 15 second timeout. One retry on a transient transport failure, then a typed
  error. Do not retry a 404.
- Cancel the in-flight search when the query changes. Debounce input by roughly
  300 ms.
- Decode into DTO types that mirror the JSON exactly, then map to domain types.
  Never decode straight into your domain model.
- Dedicated `JSONDecoder` with `.useDefaultKeys`. Never `convertFromSnakeCase` —
  Open Food Facts keys like `energy-kcal_100g` break snake_case conversion.
- Resolve a scanned code with `GET /api/v2/product/<barcode>.json`, not a search.
- Open Food Facts data is user-contributed and frequently incomplete. Every
  numeric field is optional. A product with no energy value is a normal case
  that the UI must present, not an error.
- Some numeric fields arrive as strings. The decoder must accept both a number
  and a numeric string for every nutriment.
- `status` of `0` in the product response means not found. Map it to a distinct
  error case so the UI can offer manual entry.
- Never crash on malformed JSON. A decoding failure is a handled error.
- Cache every resolved product locally on success, so the app degrades to a
  working offline catalogue.


Set `User-Agent: Spatterisle/1.0 (iOS; +https://spatterisle-highway.pro)` on every request. Never reuse another app's string.
No required remote catalog. Network only if this product actually needs it.
No scanner and no remote catalog in this product. Do not import AVFoundation or Vision for capture, do not add a camera usage description, and do not call a search endpoint. Ignore a leftover scanner or search axis.


---

## 11b. App Store readiness

The app must be submittable without further work.

- `PrivacyInfo.xcprivacy` in the target, declaring the UserDefaults access API
  reason `CA92.1` and the file timestamp reason `C617.1`, with
  `NSPrivacyTracking` false and no collected data types.
- `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO` in the pbxproj so TestFlight
  does not sit on Missing Compliance.
- `NSCameraUsageDescription` written specifically for this app. Generic strings
  get rejected.
- `LSApplicationCategoryType` of `public.app-category.healthcare-fitness`.
- iPhone: portrait, landscape left, landscape right. iPad: all four orientations (`TARGETED_DEVICE_FAMILY = "1,2"`).
- No account, no sign-in, no delete-account flow, no in-app purchase, no ads, no
  user-generated content, and therefore no report or block UI.
- App Tracking Transparency is never invoked.
- The camera is the only sensitive permission requested.
- Guideline 5.1.1 (Privacy): do not encourage or direct the user to grant camera
  access. A pre-permission screen may exist, but the proceed button must be
  **Continue** or **Next** — never "Allow camera", "Enable camera",
  "Grant camera", or a bare Allow/Enable that calls `requestAccess`. The
  system dialog is the only Allow. Denied/restricted offers Open Settings.
- The app must not present itself as a clinician or as medical advice.
- Guideline 4.2 (Design — Minimum Functionality): the binary must be a native
  product, not a web browsing experience. No WKWebView / SFSafariViewController
  / UIWebView as home, a tab, or the primary UX. A content catalog, article
  reader, or site wrapper that could be a website is a reject. Push
  notifications, Core Location, and sharing do not make that acceptable.
- Guideline 1.4.1 (Safety — Physical Harm): if the binary shows health or
  medical recommendations, body-based targets, dosages, "you should" guidance,
  or product health claims (food, drink, supplement, remedy), put citations
  in the app. Tappable links to the sources, easy to find: same screen as the
  claim, or a Sources row one tap from Settings. Name the source (Open Food
  Facts, USDA FoodData Central, WHO, NIH MedlinePlus, …) and link it. A
  "not medical advice" footer without sources is a reject. A personal log
  that never advises does not invent claims to cite.
- Nutrition catalog data is credited to the database this app actually uses
  (Open Food Facts unless the spec names another). Credit is a tappable link,
  not a dead "OpenFoodFacts" label.


### First minute on a clean install (Guideline 2.1)

A reviewer judges completeness (Guideline 2.1) in the first minute on a clean
install. The loop must finish there without knowing the app's rules. Long form:
`docs/REVIEW-LESSONS-2026-09-25.md`.

- The home verb writes a visible object on the first tap of a clean install:
  a row, a card, a mark on the dial. No second screen needed to see it.
- Never leave the home control disabled until an unexplained condition holds
  ("two links first", "long press first", "add a volume first"). Accept the
  first input with sane defaults and show the rule afterwards.
- The twist fires after a successful write, as a visible consequence (a highlight,
  a caption, a next step), never instead of the write.
- A refusal is allowed only after the first success, and it must name the next
  tap that works.
- Nothing in the first session waits for midnight, a second day, a second item or
  a streak. A screen that can only fill later shows its action, not a wait.
- Every empty state names one action, and that action completes on the spot.
- Next to home there is at least one more screen that works on a clean install.
- The subtitle and the first description line name an everyday action a stranger
  understands. Coined words may decorate labels; each primary button still says
  what it does.
- A failed network lookup falls back to local data or typed input with a message;
  the loop still finishes offline.


Ignore the food-log and Open Food Facts lines above when they conflict with this
family. Category for this app is `public.app-category.lifestyle`. Camera permission only if the
product actually captures.

Project settings that follow from the above:

```yaml
INFOPLIST_KEY_UIUserInterfaceStyle: Dark
INFOPLIST_KEY_UISupportedInterfaceOrientations: UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight
INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad: UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight
INFOPLIST_KEY_UIRequiresFullScreen: YES
INFOPLIST_KEY_ITSAppUsesNonExemptEncryption: NO
INFOPLIST_KEY_LSApplicationCategoryType: public.app-category.lifestyle
TARGETED_DEVICE_FAMILY: "1,2"
SWIFT_STRICT_CONCURRENCY: complete
```

---

## 12. Functional twist: Charge-then-roost (Hold charges wet asphalt; Release commits jump; Hold during Airborne refused; ShortMark on under-charged Release)

The Charge-then-roost mechanic binds a single hold-release gesture on wet asphalt to the `Roosted | Charging | Airborne` state machine and the `roostNextIsland` home verb. Holding while `Roosted` transitions to `Charging` and integrates `WetCharge` at `baseRate * rainBandMultiplier` as the storm cycles through `Slow`, `Medium`, and `Dash` bands; releasing commits `jumpDistance = baseJump + wetCharge * wetGain` and transitions to `Airborne`. If the release occurs before `WetCharge` reaches `minCharge`, the fold records a `ShortMark` and returns immediately from `Charging` to `Roosted` without leaving the pad. While `Airborne`, any second hold or release gesture is strictly refused by the reducer so mid-air double impulses are impossible, which unit tests verify alongside charge-duration distance scaling and `RainBand` slope multiplication. On Simulator, `spi.demo.v1` seeds the chicken in `Roosted` on island 0 with island 1 in range and `RainBand.medium` active so the first hold gesture charges immediately.

This is the app's marketed differentiator. It must be:

- visible on the home screen, not buried in settings;
- backed by real persisted data, not a cosmetic flourish;
- covered by at least one unit test;
- described in the README as the reason a user would pick this app.

---

## 13. AI-generated assets

Art style: **16 bit pixel art · tactile**


Base prompt, reused and extended for every asset:

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks.
```

All 6 images below are required. Generate each one, export
as PNG, and add it to `Assets.xcassets` as its own image set named exactly as
given. Every name carries the `spi_` prefix.

### 13.1 App icon

Do not generate an app icon. Do not create an AppIcon image set and do not
paint icon artwork. The factory installs the icon later. Leave the empty
AppIcon.appiconset from the scaffold untouched.

### 13.2 Full asset list

| # | Image set | Size (px) | Alpha | Purpose |
| --- | --- | --- | --- | --- |
| 1 | `spi_Onboarding1` | 1024x1536 | **required cutout** | Onboarding page 1 illustration: what the app is for. |
| 2 | `spi_Onboarding2` | 1024x1536 | **required cutout** | Onboarding page 2 illustration: the main verb. |
| 3 | `spi_Onboarding3` | 1024x1536 | **required cutout** | Onboarding page 3 illustration: why they stay. |
| 4 | `spi_EmptyHome` | 1024x1024 | **required cutout** | Empty state: the home screen has nothing yet. Calm and inviting, never sad. |
| 5 | `spi_TwistHero` | 1024x1024 | **required cutout** | Hero art for the 'Charge-then-roost (Hold charges wet asphalt; Release commits jump; Hold during Airborne refused; ShortMark on under-charged Release)' feature screen. |
| 6 | `spi_ChickenSprite` | 1024x1024 | **required cutout** | 16-bit tactile pixel art cutout sprite with real PNG transparent alpha corners and a solid subject in the center, showing a compact roadside chicken in a wind-braced roost stance with crisp pixel feather dithering, ready to slide across wet asphalt. |

### Prompt per asset

**`spi_Onboarding1`** — 1024x1536

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a person or object that is this product in one glance

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```

**`spi_Onboarding2`** — 1024x1536

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., the primary action of this product, mid-gesture

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```

**`spi_Onboarding3`** — 1024x1536

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a later moment when the product has accumulated meaning

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```

**`spi_EmptyHome`** — 1024x1024

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a solid closed bowl, crate or folded cloth waiting to be used — ceramic, wood or fabric, fully opaque, not glass

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```

**`spi_TwistHero`** — 1024x1024

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., an emblem representing this app's signature feature

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```

**`spi_ChickenSprite`** — 1024x1024

```
16-bit tactile pixel art cutout sprite with real PNG transparent alpha corners and a solid subject in the center, showing a compact roadside chicken in a wind-braced roost stance with crisp pixel feather dithering, ready to slide across wet asphalt.

HARD CUTOUT: isolated SOLID opaque subject on a fully transparent background, occupying the center of the canvas. Real PNG alpha channel. All four corners fully transparent. No square plate, no painted backdrop, no opaque box, no drop shadow that fills the canvas. Not glass, not a hollow frame, not a wire outline, not an empty vitrine — rembg punches through those and the cutout is empty. GenerateImage writes opaque RGB — after copy, convert the PNG to RGBA in place; do not generate it again for alpha.
```


### 13.3 Asset rules

- Cut-outs (everything except AppIcon, Splash, CardBackdrop): isolated subject,
  real PNG alpha, all four corners transparent. No square plate.
- Assets must be semantically different from each other.
- Record the exact prompt used for every asset in the README.
- SF Symbols are permitted only for close, chevron, share and similar system
  affordances.

Scanner frames, reticles, and seamless tiles are drawn in SwiftUI via `Path` or `Shape`. GenerateImage is not used for those. Every other in-app graphic (except AppIcon, Splash, CardBackdrop) is a **cutout**: isolated SOLID opaque subject in the center, real PNG alpha, all four corners transparent. An opaque square plate inside a circle or pentagon is a fail. A hollow glass box or wire frame with a transparent center is a fail.

---

## 14. Demo data

Seed a small local demo dataset for this family's entities so Simulator
screenshots are not empty. The same seed must mark onboarding complete and
fill the primary surface — otherwise `-ReviewScreen` never fires. Never seed
on a physical device. Guard with `#if targetEnvironment(simulator)` and
`spi.demo.v1`.

Seed the happy path: the home primary verb is enabled. The blocked / gated /
error state is a unit-test fixture, not Simulator home. Home chrome names the
job and the next tap in words a stranger knows. Axis values (`ui`, `naming`,
`architecture`) never become user-visible titles. A card that looks tappable
is a `Button`. A readout does not use button chrome.

---

## 16. Anti-patterns

The following will fail review:

- `try!`, `as!`, or force-unwrapping anything derived from the network, the
  database or a file.
- `fatalError` anywhere reachable at runtime. It is acceptable only for a
  programmer error in an initialiser that cannot fail in practice, and needs a
  comment.
- Swallowing an error with an empty `catch`.
- `print` used as production logging.
- A hard-coded hex colour outside the single colour accessor.
- A hard-coded font name outside the single typography accessor.
- An SF Symbol used as the app's brand iconography — the app icon, the
  empty-state hero, or onboarding art. Those come from section 13. SF Symbols
  are the right choice for every functional control (add, filter, sort,
  close, share, delete) — leaving those as bare text instead of a symbol is
  also a defect.
- Storing a value that can be computed (day totals, remaining budget, macro
  percentages).
- Blocking the main thread on disk or network work.
- `UIScreen.main` for sizing. Use the geometry the layout system gives you.
- Index positions used as list identity. Identity is a stable identifier.
- A view that reaches into the persistence layer directly, bypassing the
  architecture's designated seam.
- Business logic inside a `View` body or a `UIViewController` method, when the
  assigned architecture places it elsewhere.
- Copying a source file from another app in this batch.
- A `TabView` with exactly three tabs. That is the factory stamp — two or
  four-to-five destinations, or a different chrome. ReviewScreen keys are
  not tabs.


---

## 17. Tests

Add a unit test target `SpatterisleTests` covering at minimum:

1. The core domain invariant of this family (the thing that would be wrong if
   the calculator, decay, crate, or log lied).
2. Empty, populated and invalid input paths for the primary verb.
3. The section 12 twist logic.
4. One architecture-specific test proving the pattern holds.
5. A persistence round-trip: write, relaunch-equivalent reload, verify.
6. `Spatterisle/ReviewLaunch.swift` (scaffold, keep it) parses `ProcessInfo.processInfo.arguments`.
   Read `ReviewLaunch.screen` once after onboarding:
   `-ReviewScreen today|log|goals` switches the running app's live navigation. Extra cover slugs open those screens.
   Cover that parser with a unit test. Do not host a `View` in the test.

---

## 18. README.md

Write `README.md` at the app folder root covering:

1. What the app does and who it is for.
2. The architecture used and **why** it suits this product.
3. The unique feature added and how it works.
4. The AI art style and the exact prompt used for every asset.
5. How this app differs from others in the batch.
6. Build instructions.

---

## 19. Definition of done

**Build**
- [ ] `xcodegen generate` succeeds.
- [ ] `xcodebuild -scheme Spatterisle -destination 'generic/platform=iOS' build` succeeds.
- [ ] Zero new compiler warnings.
- [ ] Strict concurrency `complete` compiles clean.
- [ ] Test target passes.

**Function**
- [ ] Onboarding to first successful primary action works on a clean install.
- [ ] Every screen in section 3.6 exists and handles empty / filled / error.
- [ ] Reset and contact link live in Settings.
- [ ] Force-quitting immediately after a write loses nothing.
- [ ] Seeded home names the job and next tap; primary verb enabled.
- [ ] App reads `-ReviewScreen today|log|goals` after onboarding.
- [ ] Do not add a watchOS app target. Apple Watch store images are fitted from the iPhone screenshots.

**Uniqueness**
- [ ] Architecture matches **Roost ADT fold (Roosted | Charging | Airborne); the highway is a fold over Runs; Hold accumulates wetCharge and folds Roosted to Charging; Release applies jumpDistance and folds Charging to Airborne; a pad hit writes HopMark and folds Airborne to Roosted; a miss writes PlungeMark; Hold on Airborne is refused; Release below minCharge writes ShortMark and folds Charging back to Roosted without Airborne; empty run writes Fog** with no leakage across layers.
- [ ] UI approach matches **SwiftUI CoreImage filters · material**.
- [ ] Custom rendering, if any, is confined to one hero surface (section 7.5).
- [ ] Navigation matches **Highway-locked chrome (the SpriteKit highway never leaves; Records and Settings arrive as sheets; hold and release fuse on Run; no tab bar)**.
- [ ] Screen composition follows section 3.6.
- [ ] Typography uses **SF Pro Rounded** and nothing else.
- [ ] Palette matches section 7.1 exactly.
- [ ] Home rhythm and motion match section 7.6. No second look.

**Quality**
- [ ] Section 8 UI/UX bar satisfied end to end.
- [ ] Contact link present.
- [ ] `PrivacyInfo.xcprivacy` present and correct.
- [ ] README complete.

---

## 20. Build commands

```bash
cd Spatterisle
xcodegen generate
xcodebuild build-for-testing -scheme Spatterisle -destination 'generic/platform=iOS Simulator' -jobs 4 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData' SWIFT_TREAT_WARNINGS_AS_ERRORS=YES
xcodebuild -scheme Spatterisle -destination 'generic/platform=iOS' -jobs 4 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData' SWIFT_TREAT_WARNINGS_AS_ERRORS=YES build
xcrun simctl list devices available
xcodebuild test-without-building -scheme Spatterisle -destination 'platform=iOS Simulator,id=<UDID>' -jobs 4 -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData'
```

Signing is off only on that command line. Do not put CODE_SIGNING_ALLOWED, CODE_SIGNING_REQUIRED, CODE_SIGN_IDENTITY, DEVELOPMENT_TEAM, SWIFT_TREAT_WARNINGS_AS_ERRORS or -derivedDataPath in project.yml — they are command-line only. CI signs the archive. Leave CODE_SIGN_STYLE: Automatic as the scaffold set it. The exact simulator does not matter — use any available UDID from the list.
