# Shinkai Spoofing patches

Patch repo that adds Shinkai Project's Spoofing feature (TrickyStore,
Play Integrity Fix, Pixel props, app & game spoofing) to a ROM that does
not already have it.

## Target / base

- **Target: Android 17, AOSP `android-17.0.0_r1`, PixelOS `seventeen`.**
  That is the base Shinkai `heptakaideka` tracks.
- **Not for Android 13 / ArrowOS 13.** The in-ROM `android.security.trickystore`
  stack in this repo needs the Android 17 framework. Do not apply these
  patches to an A13 tree.
- No device tree / vendor tree changes are included, and none are needed
  for the patches themselves. Do not put these files into a DT/VT.

## What is in this repo

| Folder | What it does |
| --- | --- |
| `patches/frameworks_base/` | TrickyStore stack, Play Integrity spoof service, PixelPropsUtils, AxSpoofManager (replaces PixelOS SpoofManager), Duck RKP |
| `patches/packages_apps_Settings/` | Spoofing Settings UI (new files), dashboard entry, spoofing-only strings and plurals |
| `patches/credit-footer/` | **Addition only, see below.** A source credit line at the bottom of every Spoofing page |
| `apply.sh` | Applies all patches in order |
| `check.sh` | Verifies the repos exist and every patch applies cleanly |
| `revert.sh` | Reverts all patches in reverse order |
| `SOURCES.md` | Per-file source, original copyright, and license — read this first for copyright |
| `LICENSE` | Apache License 2.0 (the license of the original files) |

## Sources

All patches in this repo are verbatim diffs between the Shinkai files
below and the PixelOS `seventeen` files below. The full per-file credit
table is in `SOURCES.md`.

- Shinkai Project, frameworks/base, branch `heptakaideka`:
  [ShinkaiProject/shinkai_frameworks_base](https://github.com/ShinkaiProject/shinkai_frameworks_base)
- Shinkai Project, Settings, branch `heptakaideka`:
  [ShinkaiProject/shinkai_packages_apps_Settings](https://github.com/ShinkaiProject/shinkai_packages_apps_Settings)
- Shinkai Project, manifest, branch `heptakaideka`:
  [ShinkaiProject/shinkai_manifest](https://github.com/ShinkaiProject/shinkai_manifest)
- Shinkai Project, about the ROM:
  [Shinkai Project: Pure PixelOS AOSP with Hardware-Backed Attestation](https://hafidz.eu.org/blog/shinkai-project-pixelos-aosp)
- PixelOS, frameworks/base, branch `seventeen` (base for the diff):
  [PixelOS-AOSP/android_frameworks_base](https://github.com/PixelOS-AOSP/android_frameworks_base)
- PixelOS, Settings, branch `seventeen` (base for the diff):
  [PixelOS-AOSP/android_packages_apps_Settings](https://github.com/PixelOS-AOSP/android_packages_apps_Settings)
- AxionOS, origin of the in-ROM TrickyStore stack
  (`android.security.trickystore`, AxionOS 2025-2026):
  [AxionAOSP](https://github.com/AxionAOSP)
- TrickyStore, the original module by 5ec1cff:
  [5ec1cff/TrickyStore](https://github.com/5ec1cff/TrickyStore)
- crDroid, origin of parts of the Spoofing UI and PixelPropsUtils:
  [crdroidandroid/android_frameworks_base](https://github.com/crdroidandroid/android_frameworks_base)
- Evolution-X keybox, the keybox fetch URL used by the original Shinkai
  code (the URL itself was not changed):
  [Evolution-X/keybox](https://gitea.com/Evolution-X/keybox)
- Shinkai Project, vendor/custom — **not used**, could not be cloned
  anonymously (likely private):
  [ShinkaiProject/android_vendor_shinkai](https://github.com/ShinkaiProject/android_vendor_shinkai)

## Usage

Copy this folder into the ROM root, then:

```bash
cd <rom-root>/spoofing-patches   # or wherever you copied this folder
./check.sh
./apply.sh --dry-run
./apply.sh
```

`apply.sh` takes an optional ROM root as the first argument:
`./apply.sh /path/to/rom-root`. The default is the parent directory of
this folder.

To undo everything: `./revert.sh`.

## Authorship — original code is unchanged

- Every patch in `patches/frameworks_base/` and
  `patches/packages_apps_Settings/` is a **verbatim diff between the
  Shinkai file and the PixelOS `seventeen` file**. The original author,
  date, and commit message were **not** changed, and the original
  copyright header inside each file is preserved. See the `.patch.meta`
  file next to each patch for the source repo, branch, and original
  copyright.
- The **only** addition made for this repo is in
  `patches/credit-footer/01-spoofing-credit-footer.patch`:
  - Author: **Raihan Syeka Pramukastie <rehaansekap@gmail.com>**
  - Date: **2026-12-06**
  - Commit message: `Settings: Add source credit footer to Spoofing pages`
  - It only adds `Footer(stringResource(R.string.spoofing_credit_*))`
    at the bottom of each Spoofing page, plus the `spoofing_credit_*`
    strings. It does not change any original code, author, or date.

## Source credit in the Settings UI

After applying, the bottom of every Spoofing page in Settings shows a
credit line with the source of that page, for example:

- Spoofing hub: `Source: PixelOS (2024-2025) / Shinkai Project (2026)`
- TrickyStore: `Source: crDroid / Shinkai Project - in-ROM TrickyStore based on AxionOS (2025-2026), original TrickyStore module by 5ec1cff`
- Play Integrity Fix: `Source: PixelOS (2024-2025) / Shinkai Project (2026)`
- Pixel props: `Source: PixelOS (2024-2025) / Shinkai Project (2026) - PixelPropsUtils: Pixel Experience (2020), StatiXOS, crDroid`
- App and game spoofing: `Source: kenway214 (2026) / Shinkai Project (2026)`
- TrickyStore target apps: `Source: PixelOS (2024-2025) / Shinkai Project (2026)`

The full per-file credit table is in `SOURCES.md`.

## What is deliberately NOT included

- `vendor/custom` (`ShinkaiProject/android_vendor_shinkai`) could not be
  cloned anonymously (likely private), so nothing was taken from it.
- The unrelated `additional_settings` dashboard entry from the same
  Shinkai hunk was removed from the dashboard patch.
- App Lock, private DNS, and other unrelated Shinkai string changes were
  removed from the strings patch. Only strings referenced by the new
  Spoofing Kotlin files are included.
- The keystore2 hooks (`AndroidKeyStoreSpi`,
  `AndroidKeyStoreKeyPairGeneratorSpi`) are already present and identical
  in PixelOS `seventeen`, so no patch is needed for them on a PixelOS base.
- No keybox, fingerprint, or `pif.json` is included. Those are data that
  expire and get revoked; they must be fetched or imported by the user in
  the ROM, not baked into a patch.

## Risks — read before building

- Keystore / bootloop risk: the TrickyStore hook runs inside key
  generation. A bad keybox or a TEE that does not behave as expected can
  break key generation for banking, WhatsApp, and Wallet apps.
- Integrity is not guaranteed: keyboxes are leaked OEM keys that Google
  revokes in waves, and fingerprints get banned within weeks. A working
  fetch/import flow matters more than a static fingerprint.
- No Strong Integrity guarantee on sweet2 or any other device.
- The patches in this repo were verified with `git apply --check`
  against PixelOS `seventeen` clones (see `check.sh`). They have **not**
  been build-tested on a full ROM in this environment. Build on your
  build server and test Spoofing in Settings before shipping a ROM.

## License

Apache License 2.0. See `LICENSE`. Each original file keeps its own
copyright header, which is the authoritative attribution.
