<!-- gf-brief source=859f9613a0beb815bb5167ad65d26534b6413bae3148d62f765be403116d5dfa written=2026-11-27T14:56:26+03:00 -->
# Chikway
## What it is
Chikway is a one-handed timing game. A chicken sits on a wet road, and you hold to build charge, then release so it slides onto the next pad. Each landing continues a chain. A miss ends that chain, and the furthest pad stays saved on this device.

## Launch and onboarding
Cold launch shows the word "ROOST" above two empty placeholder blocks. If loading takes a moment, a spinner appears. There is no other copy on this screen.

The first time the app is opened, four introduction pages follow. Each page shows "Page 1 of 4", "Page 2 of 4", "Page 3 of 4", or "Page 4 of 4", a large word, a picture, and one line:

- "ROOST" — "A chicken on wet asphalt. Land it on the next pad."
- "HOLD" — "Press the road to charge. Release to slide."
- "STORM" — "Rain has three speeds. Faster rain fills the charge sooner."
- "STAY" — "A longer charge makes a longer slide. Miss the pad and the chain ends."

"Skip" and "Next" are on every page except the last, which replaces "Next" with "Start". "Skip" or "Start" finishes the introduction and opens the road. The road does not open until one of those is used. Later launches skip the introduction and open the road.

## Screens
### Road
There is no tab bar. The home screen is the road. The large word changes with the moment: "ROOST" while waiting, "CHARGE" while holding, "SLIDE" while the chicken is in the air, and "MISS" after a miss. Under it is today's date in the device's medium date style.

The road itself is the control. VoiceOver names it with the same sentence shown under the road, hints "Press and hold, then release.", and offers actions named "Charge" and "Release".

Under the road, one of these sentences is shown:

- "Hold the road. Release to land."
- "Charging. Hold longer to leave the pad."
- "In range. Release to land."
- "Past the pad. Release was already too long."
- "Short hold. Still on the pad."
- "Airborne. A second hold is refused."
- "Missed the pad. Roost again to start a new chain."

A status line reads like "Medium  Charge 0  Pad 0  Best 0". The first word is the live rain speed: "Slow", "Medium", or "Dash". Charge is the current hold. Pad is the pad the chicken is on. Best is the furthest pad saved. A charge bar sits under that line. VoiceOver reads it as "Charge" plus the current number.

After a miss, "Roost again" starts a new chain on today's date and returns the word to "ROOST".

A horizontal row of chips:

- "Ledger" with a count of saved attempts. Opens Ledger.
- "Speeds". Opens Speeds.
- "Setup". Opens Setup.

Each of those opens as a sheet with "Close" at the top left, which returns to the road.

If saved attempts cannot be read, the road shows "Saved attempts could not be read. Try again." and "Retry". "Retry" loads them again.

### Ledger
Sheet title "Ledger".

When nothing is saved, the page title is "Clear", with the line "No chain is saved yet. Hold the road to start one." and the button "Hold the road". That button closes the sheet and returns to the road.

When attempts exist, a highlighted block shows "Best pad", the furthest pad number, and today's date. Each attempt is a row: the date, either "Open" or "Ended", and the pad number. Rows are not buttons. The same read-failure line and "Retry" can appear here.

### Speeds
Sheet title "Speeds". The page repeats "Speeds" and the line "Faster rain fills the charge sooner. Compare one hold of the same length."

A highlighted block shows "Now", the selected speed name, and its rate: "Slow" is "0.5", "Medium" is "1", "Dash" is "2". It opens on the speed the road is using.

Three rows compare the same hold length. Tapping a row selects it and updates "Now". Each row shows the speed name, its rate, and a line in the form "Charge 10  Slide 140", "Charge 20  Slide 160", or "Charge 40  Slide 200" for Slow, Medium, and Dash.

### Setup
Sheet title "Setup". The page repeats "Setup".

- "Landing pulse" is a switch. It is on at first. Turning it on makes a short pulse when the chicken lands on a pad.
- A line reads "Reduce Motion. On." or "Reduce Motion. Off." It follows the system Reduce Motion setting and is not a control.
- "Show introduction" closes Setup and shows the four introduction pages again. "Skip" or "Start" returns to the road.
- "Erase saved runs" asks "Erase saved runs?" The message is "Best chain and every saved attempt are removed from this device." "Erase" removes them and turns Landing pulse back on. "Cancel" leaves them. The next cold launch shows the introduction again.
- "Road guide" opens the local instructions for charging, rain speed, and saved runs.
- "Hold the road" closes Setup and returns to the road.

## Features
- Hold the road to charge, then release to slide the chicken toward the next pad.
- Rain cycles through "Slow", "Medium", and "Dash". Faster rain fills the charge sooner. The first stretch is Medium.
- A release under the minimum stays on the pad and shows "Short hold. Still on the pad."
- A release in range of the next pad lands and continues the chain. The pad number increases.
- A release that misses the pad ends the chain, shows "MISS", and keeps the best pad.
- "Roost again" starts a new chain after a miss.
- "Ledger" lists each attempt as "Open" or "Ended" and shows "Best pad".
- "Speeds" compares Slow, Medium, and Dash for one hold length.
- "Landing pulse" can be turned off.
- "Show introduction" plays the four pages again.
- "Erase saved runs" removes the best chain and every saved attempt from this device.
- "Road guide" opens the local instructions for charging, rain speed, and saved runs.

## Behaviours that can look like bugs
- The road stays on the introduction until "Skip" or "Start". "Next" only moves through the four pages.
- While the introduction is saving, "Skip", "Next", and "Start" do not respond.
- A short hold does not leave the pad. The line "Short hold. Still on the pad." clears on its own. Hold longer until the line says "In range. Release to land."
- While the word is "SLIDE", the line says "Airborne. A second hold is refused." Wait until the chicken lands.
- After "MISS", holding the road does nothing until "Roost again".
- "Past the pad. Release was already too long." means the release will miss. Release earlier, while the line says "In range. Release to land."
- The Ledger chip count grows as attempts are saved. "Erase" clears it. An empty Ledger shows "Clear" and "No chain is saved yet. Hold the road to start one." Use "Hold the road" to go back and start a chain.
- An unused roost with no landings, short holds, or misses changes its date to today when the app becomes active again. A chain that has already moved does not.
- Rain keeps cycling among "Slow", "Medium", and "Dash" on its own. The status word changes without a tap.
- "Retry" is unavailable while a reload is in progress. "Erase saved runs" is unavailable while an erase is in progress.
- "Reduce Motion. On." or "Reduce Motion. Off." cannot be changed inside the app.

## Starter content and resume
None on a device. The Ledger starts empty.

An unfinished chain can be resumed. Opening the app again puts the chicken back on that pad, with charge cleared and rain at Medium, and the Ledger row stays "Open". A chain that already ended does not resume. The road starts a new roost, and that attempt stays "Ended". Leaving the app keeps the chain on this device.

## Permissions
None.

## Absent
Login or accounts, in-app purchase, ads, analytics, user-generated content, an account deletion flow, and an App Tracking Transparency prompt are all absent. "Erase saved runs" removes saved play on this device. It is not an account.

## Data and support
Chains, the best pad, and the Landing pulse setting stay on this device. Setup includes an offline road guide.

## Scanning and health
None.

## Platform
English only. Dates use the device's medium date style, and numbers follow the device locale. There is no region lock. The interface is dark. iPhone supports portrait and both landscapes. iPad supports portrait, upside down, and both landscapes, full screen. Minimum iOS version is 17.0.

## Category
Games — Casual.
