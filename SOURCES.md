# Sources and credits

All original code in this repo is Apache License 2.0. The copyright
header inside each file is the authoritative attribution; this table is
a summary so the origin of every patch is easy to check. No original
author, date, or commit message was changed. The only addition is the
credit footer (see the last section), authored by
Raihan Syeka Pramukastie, 2026-12-06.

## frameworks/base — source: ShinkaiProject/shinkai_frameworks_base, branch heptakaideka
Base for the diff: PixelOS-AOSP/android_frameworks_base, branch seventeen

| Patch | Files | Original copyright (from file header) |
| --- | --- | --- |
| `01-trickystore.patch` | `core/java/android/security/trickystore/` — AttestationUtils, CertificateGenerator, CertificateHacker, KeyBoxManager, TrickyStoreService | AxionOS, 2025-2026 |
| `02-play-integrity-spoof-service.patch` | `core/java/android/security/pif/PlayIntegritySpoofService.java` | Shinkai / PixelOS (no copyright header in the file; see the patch meta file) |
| `03-pixelprops-utils.patch` | `core/java/com/android/internal/util/custom/PixelPropsUtils.java`, `PixelDeviceRepository.java` | Pixel Experience Project (2020), StatiXOS (2022), crDroid Android Project (2021-2022), Shinkai |
| `04-axspoof-manager.patch` | `services/core/java/com/android/server/spoof/AxSpoofManager.java`, `IAxSpoofManager.java`, `services/core/java/com/android/server/AxExtServiceFactory.java`, `IAxExtServiceFactory.java`; deletes PixelOS `SpoofManager.java` (replaced by AxSpoofManager) | AxionOS / Shinkai (see file headers) |
| `05-duck-rkp.patch` | `services/core/java/com/android/server/security/rkp/` — DuckRkpManager, DuckRkpCbor, DuckRkpCertificates, DuckRkpNative, DuckRkpV1 | Shinkai / AOSP (see file headers; required by AxSpoofManager) |

## packages/apps/Settings — source: ShinkaiProject/shinkai_packages_apps_Settings, branch heptakaideka
Base for the diff: PixelOS-AOSP/android_packages_apps_Settings, branch seventeen

| Patch | Files | Original copyright (from file header) |
| --- | --- | --- |
| `01-settings-spoofing-ui.patch` | `src/com/android/settings/system/spoofing/` — Spoofing.kt, TrickyStore.kt, TrickyStoreContent.kt, TrickyStoreAppSettings.kt, PlayIntegrityFix.kt, PlayIntegrityFixContent.kt, PixelPropsSettings.kt, UserSelectedAppSpoofSettings.kt, InsetFocusRing.kt; `src/com/android/settings/security/applock/SpoofingSharedUi.kt`; `res/xml/spoofing.xml` | PixelOS 2024-2025 / ShinkaiProject 2026, except TrickyStore.kt (crDroid Android Project), TrickyStoreContent.kt (ShinkaiProject), UserSelectedAppSpoofSettings.kt (kenway214 2026 / ShinkaiProject 2026), InsetFocusRing.kt (AOSP 2024-2025 / ShinkaiProject 2026) |
| `02-settings-dashboard-entry.patch` | `res/xml/system_dashboard_fragment.xml` — only the `spoof_option` entry | PixelOS / ShinkaiProject (same file) |
| `03-settings-spoofing-strings.patch` | `res/values/custom_strings.xml` — only strings referenced by the new Spoofing Kotlin files | PixelOS / ShinkaiProject |
| `04-settings-spoofing-plurals.patch` | `res/values/custom_plurals.xml` — only `ts_added_installed_count` | PixelOS / ShinkaiProject |

## Credit footer — addition only

| Patch | Author | Date | Commit message |
| --- | --- | --- | --- |
| `patches/credit-footer/01-spoofing-credit-footer.patch` | Raihan Syeka Pramukastie <rehaansekap@gmail.com> | 2026-12-06 | `Settings: Add source credit footer to Spoofing pages` |

What it adds, at the bottom of each Spoofing page in Settings
(`Footer(stringResource(R.string.spoofing_credit_*))`):

- Spoofing hub — PixelOS (2024-2025) / Shinkai Project (2026)
- TrickyStore — crDroid / Shinkai Project, in-ROM TrickyStore based on AxionOS (2025-2026), original TrickyStore module by 5ec1cff
- Play Integrity Fix — PixelOS (2024-2025) / Shinkai Project (2026)
- Pixel props — PixelOS / Shinkai Project, PixelPropsUtils: Pixel Experience (2020), StatiXOS, crDroid
- App and game spoofing — kenway214 (2026) / Shinkai Project (2026)
- TrickyStore target apps — PixelOS (2024-2025) / Shinkai Project (2026)

## Not taken from any source

- `ShinkaiProject/android_vendor_shinkai` (`vendor/custom`) — could not be cloned anonymously, likely private. Nothing from it is in this repo.
- No keybox, fingerprint, or `pif.json` is included.
- The keybox fetch URL in the Shinkai code points to Evolution-X (`https://gitea.com/Evolution-X/keybox/raw/branch/main/keybox.xml`); that URL is part of the original Shinkai code and was not changed.
