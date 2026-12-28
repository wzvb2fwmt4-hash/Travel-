# The Gilded Atlas — SwiftUI travel journal & city-collection app

An original premium travel passport for iPhone and iPad: collect illustrated
city stamps, keep a travel journal, build a wishlist, watch your world map
fill in, and export shareable posters.

- **App name (original):** The Gilded Atlas — branding, UI and artwork were
  created for this project. It is inspired only by the general concept of a
  city-collection travel passport; no third-party branding, UI, artwork or
  text is copied.
- **Bundle ID (placeholder, changeable):** `com.angelo.traveljournal`
- **Deployment target:** iOS 17.0 — so it runs happily on iOS 27 devices,
  and on older iPhones too. No iOS 27-only APIs are used.
- **Signing:** Automatic, **no team hardcoded**, no entitlements required.
  The app is fully functional with local storage under free-account
  sideload signing.

> **Honest status:** this code was written on Linux, where Xcode is not
> available, so it has **not yet been compiled**. The first GitHub Actions
> run (below) is the first real compile. If it reports errors, paste the
> log back to Minka and they'll be fixed — that's a normal part of this
> workflow, not a dead end.

---

## Fastest route: phone-only, no computer (recommended for Angelo)

You need: your iPhone (iOS 27 is fine), a free Apple ID, a free GitHub
account, and SideStore. The app is compiled for you in the cloud.

### Step 1 — Put this project on GitHub (from your iPhone)

1. Unzip `travel-journal-swiftui.zip` in the **Files** app.
2. In Safari, go to **github.com**, sign in, and create a **new repository**
   (e.g. `gilded-atlas`). Public or private — see the minutes note below.
3. Upload the **contents** of the unzipped folder (not the zip itself, and
   not an extra wrapping folder) so that `GildedAtlas.xcodeproj`,
   `GildedAtlas/`, `.github/` and this README sit at the **root** of the
   repo: repo page → **Add file → Upload files**. If Safari's file picker
   makes the folder structure awkward, a Git client app such as Working
   Copy makes this much easier — or ask Minka to help you get it pushed.
4. **Important:** the `.github/workflows/build-ipa.yml` file must be in the
   repo, or there will be no cloud build. If the upload skipped the hidden
   `.github` folder, create that file manually in GitHub's web editor
   (Add file → Create new file, type the path
   `.github/workflows/build-ipa.yml`, paste the contents).

**Public vs private repo:** macOS build minutes are **free and unlimited
for public repos**, but anyone can see your code. Private repos use your
account's included Actions minutes (macOS minutes are billed at a
multiplier), which is plenty for occasional builds of a small app. Either
works; public is simplest and free.

### Step 2 — Build the IPA in the cloud

1. In your repo, open the **Actions** tab → **Build unsigned IPA** →
   **Run workflow** (it also runs automatically on pushes to `main` and on
   `v*` tags).
2. Wait for the green tick (a few minutes). The workflow compiles the app
   on a macOS runner with signing disabled, packages `Payload/` into
   `GildedAtlas-unsigned.ipa`, uploads it as a workflow **artifact**, and
   publishes it as a **Release asset** under the `latest` release (or the
   tag's release for `v*` tags).
3. On your iPhone, open the repo's **Releases** page and download
   `GildedAtlas-unsigned.ipa` into Files. That's your sideloadable app.

### Step 3 — Install SideStore on-device (one time)

SideStore is what re-signs and installs the IPA with your free Apple ID,
and refreshes it before it expires.

> ⚠️ **Safety first.** Sideloading tools ask for your Apple ID, which makes
> them a prime target for lookalike scam sites. Only ever download
> SideStore and its installers from the official sources:
> **sidestore.io** (and its docs at **docs.sidestore.io**) and the official
> **github.com/SideStore** organisation. The official on-device installer
> route is documented there (SideInstaller / siboot); the official
> computer-based installer is **iloader**, linked from the SideStore docs.
> Never enter your Apple ID password into any other site or app that
> claims to install SideStore/AltStore, and be suspicious of search ads
> and social-media links. If a page asks for payment to sideload, it's a
> scam — SideStore and AltStore Classic are free.

Follow the official SideStore installation guide for the current on-device
method — the steps change as iOS evolves, and the guide is kept up to
date. In outline, you will:

1. Run the official on-device installer and sign in with your Apple ID
   **inside that official tool only**. Consider using a secondary Apple ID
   for sideloading if you'd rather keep your main account separate.
2. Enable **Developer Mode**: Settings → Privacy & Security → Developer
   Mode → on, then restart and confirm. (Required for sideloaded apps on
   modern iOS, including iOS 27.)
3. **Trust the developer profile**: Settings → General → VPN & Device
   Management → your Apple ID profile → Trust.
4. Complete SideStore's **self-pairing** step as the guide describes
   (pairing file / LocalDevVPN as prompted). SideStore uses a local VPN
   connection to talk to your own phone for refreshing — that's expected;
   keep it enabled when refreshing.
5. Open SideStore, sign in with the same Apple ID, and let it finish its
   first refresh.

> **AltStore PAL cannot do this.** In the EU, AltStore PAL is an
> alternative app marketplace — it installs apps from its own catalogue
> and **cannot install arbitrary IPA files** like this one. The routes
> that work are **SideStore** (recommended) or **AltStore Classic**
> (altstore.io — needs a computer for setup and periodic refresh).

### Step 4 — Install The Gilded Atlas

1. Open **SideStore → My Apps → +** and pick
   `GildedAtlas-unsigned.ipa` from Files.
2. SideStore re-signs it with your Apple ID and installs it. Trust the
   profile again if iOS asks (Step 3.3).
3. Open the app — sample stamps, trips and wishlist places are seeded on
   first launch so you can explore immediately. Delete them from
   Profile → Delete all passport data when you're ready to start your own
   collection (note: after deleting, the sample data does not come back).

### Step 5 — The 7-day refresh routine (free Apple ID limits)

Free-account sideloading has hard limits set by Apple:

- **Apps expire after 7 days.** Refresh in SideStore (My Apps → Refresh
  All) before then — ideally every few days, on Wi-Fi with SideStore's
  local VPN connected. SideStore can also refresh in the background when
  set up as its guide describes.
- **Maximum 3 active sideloaded apps** at once — and SideStore itself
  counts as one, leaving room for this app plus one more.
- If an app does expire, it won't open until refreshed/reinstalled, but
  **your data stays on the phone** as long as you don't delete the app.
  Refreshing (or reinstalling the same bundle ID with the same Apple ID)
  keeps your passport intact. Deleting the app deletes its data — use
  Profile → Export JSON for backups before risky changes.

---

## Fallback routes

### Borrow a computer once (SideStore / AltStore Classic setup)

If the on-device SideStore setup proves fiddly, borrow any Windows, Mac or
Linux computer for ~15 minutes: install SideStore via the official
**iloader** (linked from docs.sidestore.io) or AltStore Classic from
altstore.io, then continue phone-only from Step 4. SideStore then
refreshes on-device; AltStore Classic needs the computer (or its Wi-Fi
server) again for refreshes, which is why SideStore is recommended.

### Build and install directly from Xcode (borrowed Mac)

1. Open `GildedAtlas.xcodeproj` in Xcode 16 or later.
2. Select the **GildedAtlas** target → Signing & Capabilities → tick
   **Automatically manage signing** and choose your free Apple ID team
   (Xcode → Settings → Accounts → add your Apple ID first).
3. Plug in your iPhone, select it as the run destination, press **Run**.
   Enable Developer Mode and trust the profile as in Step 3 above.
4. Same free-account limits: 7-day expiry, 3 sideloaded apps.

### Paid Apple Developer Program + TestFlight

For ~US$99/year, a paid developer account removes the 7-day/3-app limits,
enables iCloud/CloudKit sync, push notifications and TestFlight
distribution (installs last 90 days per build), and is the path to the
App Store. Worth it only if you decide to publish or want sync.

---

## Changing the bundle ID

The placeholder is `com.angelo.traveljournal`. To change it, update **all**
of these so they stay consistent:

- `GildedAtlas.xcodeproj/project.pbxproj` — `PRODUCT_BUNDLE_IDENTIFIER`
  (Debug and Release).
- `project.yml` — `PRODUCT_BUNDLE_IDENTIFIER` (XcodeGen fallback).
- `GildedAtlas/Persistence/PersistenceController.swift` —
  `cloudKitContainerID` (only relevant if you later enable CloudKit).

In Xcode it's easier: target → Signing & Capabilities / General → Bundle
Identifier. **Warning:** a different bundle ID is a different app to iOS —
installing under a new ID starts with empty data (export JSON from the old
install and import it into the new one). SideStore may also append a
suffix to bundle IDs when re-signing; that's normal.

## What does NOT work under free sideload signing

These need paid-account entitlements, so they are **off by design** and the
app degrades gracefully without them:

| Feature | Free sideload | In this app |
|---|---|---|
| iCloud / CloudKit sync | ❌ | Local SwiftData store; CloudKit is an opt-in flag (below) |
| Push notifications | ❌ | Not used |
| App Groups / widgets sharing data | ❌ | Not used |
| Sign in with Apple, associated domains | ❌ | No accounts at all |
| MapKit, PhotosPicker, share sheet, file export/import | ✅ | All work offline, no entitlements needed |
| Local persistence, offline use | ✅ | SwiftData on-device store, works fully offline |

To enable CloudKit later (paid account): add the iCloud capability with
CloudKit in Xcode, create the container in the CloudKit dashboard, then
set `PersistenceController.useCloudKit = true`. The schema is already
CloudKit-compatible (all properties have defaults, no unique constraints),
and if container creation fails the app falls back to the local store
instead of crashing.

---

## What's in the app

Five tabs, all wired to real data (SwiftData, seeded with sample content):

- **Explore** — MapKit world map (muted, flat, editorial styling) with
  green markers for visited cities and terracotta sparkles for wishlist
  places, region jump buttons, wishlist toggle, travel ledger (countries,
  cities, continents, trips, % of world explored), passport progress bar,
  and a horizontal rail of recent stamps.
- **Collection** — searchable city stamp cards and country passport pages.
  City detail: original generated skyline artwork, rotating passport stamp,
  editable date/visits/rating/notes/favourite places, PhotosPicker photo,
  mini map, delete. Country page: flag, stamp, completion % against the
  catalogue, collected cities, still-to-collect cities, memories.
- **Journal** — trips with cover photo (PhotosPicker), route map with a
  dashed MapKit polyline, day-by-day timeline, add/edit/delete trips and
  entries, add past trips manually.
- **Wishlist** — cities/countries/landmarks grouped by continent with
  priority, wishlist map, add from catalogue or custom, edit, delete, and
  **Mark visited** (creates the stamp in your collection).
- **Profile** — totals, most-visited city/country, cities-by-year chart,
  countries per continent, full timeline, achievements (milestones +
  continent badges), shareable posters, JSON export/import, settings,
  delete-all.

**Posters:** six designs (World Map, Countries, Cities, Travel Year,
Bucket List, Personal Passport) rendered with `ImageRenderer` at 3×
(1920×2460 PNG) and as PDF via `UIGraphicsPDFRenderer`, shared through the
system share sheet.

**Catalogue:** 74 seed cities across all inhabited continents in
`CityCatalog.swift` — plain data, searchable by city/country/landmark/
continent, structured to scale to thousands (swap the array for a bundled
JSON decode when it outgrows a Swift file). Custom places are supported
everywhere the catalogue is used.

**Artwork:** every city's illustration and stamp is generated in SwiftUI
from a per-city seed (deterministic skyline, sun, hills, lit windows;
double-ring stamp with rotation) — original, asset-free, and consistent.
The app icon (compass rose over a globe inside a perforated stamp ring,
in the app palette) is a single 1024×1024 marketing icon in
`Assets.xcassets/AppIcon.appiconset`, which Xcode scales for all sizes.

**Design:** cream/ivory paper, dark forest green, muted terracotta, gold
accents; serif display type with letterspaced eyebrows; generous
whitespace; adaptive grids for iPhone and iPad.

## Architecture

```
GildedAtlas.xcodeproj/        Xcode 16 project (synchronised folder group)
GildedAtlas/
  App/                        @main entry, five-tab RootView
  DesignSystem/               Palette, typography, cards, shared controls
  Models/                     SwiftData models, catalogue, statistics
  Persistence/                ModelContainer, seed data, JSON export/import
  Components/                 Generated artwork, stamps, city cards
  Features/
    Explore/  Collection/  Journal/  Wishlist/  Profile/  Posters/
  Assets.xcassets/            AppIcon (1024) + AccentColor
.github/workflows/build-ipa.yml   Cloud build → unsigned IPA → Release
project.yml                   XcodeGen fallback spec (same names/settings)
```

The Xcode project uses a **file-system synchronised group** (Xcode 16+):
every file under `GildedAtlas/` is automatically part of the target, so
adding files needs no project edits. The shared scheme is
`GildedAtlas` and the target is `GildedAtlas` — the CI workflow uses
exactly those names. If you ever need to regenerate the project (older
Xcode, corrupted project), install XcodeGen and run `xcodegen generate`
using the included `project.yml`.

## Building locally (with a Mac)

Open `GildedAtlas.xcodeproj`, pick an iPhone/iPad simulator or your
device, Run. No packages, no CocoaPods, no setup. Deployment target
iOS 17.0, Swift 5 language mode, iPhone + iPad (`TARGETED_DEVICE_FAMILY
1,2`).

## Honest next steps

1. **First compile:** run the GitHub workflow; fix any compiler errors it
   surfaces (send Minka the log). Then a quick on-device smoke test of
   each tab, photo picking, poster export and JSON round-trip.
2. **Your real data:** replace the seeded sample collection with your own
   cities/trips; export a JSON backup regularly while sideloading.
3. **Catalogue growth:** expand `CityCatalog` (or move it to bundled JSON)
   toward hundreds/thousands of cities; add country artwork variety.
4. **Sync & accounts (paid account):** enable CloudKit as described above;
   add Sign in with Apple only if you ever need cross-user features.
5. **App Store:** paid developer account, App Store Connect listing,
   privacy policy (easy — data is on-device), screenshots from the poster
   generator, TestFlight beta, then review. Note the 7-day sideload build
   and an App Store build are separate installs with separate data;
   JSON export/import bridges them.
