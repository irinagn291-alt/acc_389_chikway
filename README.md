# Spatterisle

Spatterisle is a one-gesture rain road for players who want a short offline run. Hold wet asphalt to charge a slide. Release to land the chicken on the next pad. Miss the pad and the chain ends. The best pad stays on the device.

## Architecture

Play is a pure roost fold, not a view full of counters. Three phases (roosted, charging, airborne) are the whole aggregate. The road is that fold applied to persisted attempts. An empty ledger is a clear state, so home never invents a blank score row.

Hold is legal only from roosted: it folds into charging and adds wet charge each frame at `baseRate * rainBandMultiplier`. Release above `minCharge` folds charging into airborne and sets `jumpDistance = baseJump + wetCharge * wetGain`. A pad landing writes a landing mark and folds airborne back to roosted. A miss writes an ending mark and ends the attempt. Release under `minCharge` writes a short mark and returns to roosted without ever entering airborne. Hold or release during airborne is refused, so a second impulse cannot stack.

That shape fits this product because the verb is one hold-release on a storm road. The phase is the rule. The scene draws it. Screens do not recompute slide length on their own.

`HighwayDesk` is the only seam the UI touches. `RunRecordStore` projects the in-memory record onto one JSON file and the `spi.run_record.v1` UserDefaults key. A failed write leaves the desk showing the memory copy.

## Why a player picks this

Charge-then-roost is the reason to play. The chicken does not hop on a tap. Holding on wet asphalt stores charge while rain cycles through slow, medium, and dash. A longer hold makes a longer slide. Releasing too early stays on the pad and records a short mark. Releasing in the air is refused, so a second impulse cannot stack. Landing on the next pad continues the chain. Missing it ends the attempt and keeps the best pad.

An explicit simulator `-ReviewScreen` launch seeds a roosted chicken on the opening pad with the next pad in range and medium rain already active, so the first hold charges immediately. The same seed marks onboarding complete. It never runs on a physical device.

## How this differs

This is a rain road with one gesture, three rain speeds, and puddle reflections. It is not a drill trainer, not a tap-hop roof climb, and not a wagering skin. There is no account, no deposit, and no network catalog. Records, speeds, and setup arrive as sheets over the road. The road does not leave.

## Art

Style: 16 bit pixel art, tactile.

Shared prompt:

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks.
```

`spi_Onboarding1`

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a person or object that is this product in one glance
```

`spi_Onboarding2`

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., the primary action of this product, mid-gesture
```

`spi_Onboarding3`

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a later moment when the product has accumulated meaning
```

`spi_EmptyHome`

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., a solid closed bowl, crate or folded cloth waiting to be used — ceramic, wood or fabric, fully opaque, not glass
```

`spi_TwistHero`

```
16-bit tactile pixel art with crisp dithered surface grain, sharp pixel-grid silhouettes, and storm-slick road reflections. Cutout UI sprites use clean transparent alpha edges and solid pixel-art centers with no anti-aliased halos or glassmorphic frames, while full-bleed backdrops layer pixel-art storm clouds, wet asphalt grain, and diagonal rain streaks., an emblem representing this app's signature feature
```

`spi_ChickenSprite`

```
16-bit tactile pixel art cutout sprite with real PNG transparent alpha corners and a solid subject in the center, showing a compact roadside chicken in a wind-braced roost stance with crisp pixel feather dithering, ready to slide across wet asphalt.
```

## Build

```bash
cd apps/Spatterisle
xcodegen generate
xcodebuild build-for-testing -scheme Spatterisle -destination 'generic/platform=iOS Simulator' -jobs 4 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData' SWIFT_TREAT_WARNINGS_AS_ERRORS=YES
xcodebuild -scheme Spatterisle -destination 'generic/platform=iOS' -jobs 4 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData' SWIFT_TREAT_WARNINGS_AS_ERRORS=YES build
xcodebuild test-without-building -scheme Spatterisle -destination 'platform=iOS Simulator,id=<UDID>' -jobs 4 -derivedDataPath '/Users/belzephyrus/Documents/gambling_factory/.artifacts/genesis/com.spatterisle.highway/DerivedData'
```

Signing flags and the derived-data path stay on the command line. The project does not add a watchOS target.
