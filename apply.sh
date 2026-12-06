#!/bin/bash
# Shinkai Spoofing patches - apply script
# Usage: ./apply.sh [ROM_ROOT] [--dry-run | -n]
#        ./apply.sh --help
# ROM_ROOT defaults to the parent directory of this script (the ROM root).
# Patches are applied in order: frameworks/base, then packages/apps/Settings,
# then the credit-footer addition (authored by Raihan Syeka Pramukastie, 2026-12-06).
# Dry-run applies the patches in order to a temporary copy of the two repos,
# so the credit-footer patch (which depends on the Settings patches) is
# checked correctly, and nothing in your ROM is touched.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$SCRIPT_DIR/.."
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=1 ;;
        -h|--help)
            echo "Usage: $0 [ROM_ROOT] [--dry-run | -n]"
            echo "  ROM_ROOT defaults to the parent directory of this script."
            echo "  --dry-run only checks that every patch applies cleanly, it changes nothing."
            exit 0 ;;
        *) ROM_ROOT="$arg" ;;
    esac
done

echo "=============================================="
echo " Shinkai Spoofing patches"
echo " ROM root: $ROM_ROOT"
echo " Dry run:  $DRY_RUN"
echo "=============================================="

if [ "$DRY_RUN" = "1" ]; then
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    mkdir -p "$TMP/frameworks" "$TMP/packages/apps"
    cp -a "$ROM_ROOT/frameworks/base" "$TMP/frameworks/base" 2>/dev/null || echo "WARN: frameworks/base not found in $ROM_ROOT"
    cp -a "$ROM_ROOT/packages/apps/Settings" "$TMP/packages/apps/Settings" 2>/dev/null || echo "WARN: packages/apps/Settings not found in $ROM_ROOT"
    ROM_ROOT="$TMP"
    echo "Dry run: testing in a temporary copy, your ROM is untouched."
fi

FAIL=0
apply_patch() {
    local repo="$1"
    local patchfile="$2"
    local target="$ROM_ROOT/$repo"
    if [ ! -f "$patchfile" ]; then echo "SKIP: patch file not found: $patchfile"; return; fi
    if [ ! -d "$target" ]; then echo "SKIP: repo not found: $target"; FAIL=1; return; fi
    echo "--- $repo : $(basename "$patchfile")"
    if (cd "$target" && git apply --3way "$patchfile" 2>/dev/null); then
        echo "  OK"
    elif (cd "$target" && git apply "$patchfile" 2>/dev/null); then
        echo "  OK"
    elif (cd "$target" && patch -p1 -F3 < "$patchfile" >/dev/null 2>&1); then
        echo "  OK (patch fallback)"
    else
        echo "  FAILED: $patchfile"
        FAIL=1
    fi
}

P="$SCRIPT_DIR/patches"
apply_patch "frameworks/base"        "$P/frameworks_base/01-trickystore.patch"
apply_patch "frameworks/base"        "$P/frameworks_base/02-play-integrity-spoof-service.patch"
apply_patch "frameworks/base"        "$P/frameworks_base/03-pixelprops-utils.patch"
apply_patch "frameworks/base"        "$P/frameworks_base/04-axspoof-manager.patch"
apply_patch "frameworks/base"        "$P/frameworks_base/05-duck-rkp.patch"
apply_patch "packages/apps/Settings" "$P/packages_apps_Settings/01-settings-spoofing-ui.patch"
apply_patch "packages/apps/Settings" "$P/packages_apps_Settings/02-settings-dashboard-entry.patch"
apply_patch "packages/apps/Settings" "$P/packages_apps_Settings/03-settings-spoofing-strings.patch"
apply_patch "packages/apps/Settings" "$P/packages_apps_Settings/04-settings-spoofing-plurals.patch"
apply_patch "packages/apps/Settings" "$P/credit-footer/01-spoofing-credit-footer.patch"

if [ "$FAIL" = "1" ]; then
    if [ "$DRY_RUN" = "1" ]; then echo "Result: DRY-RUN FAILED - some patches do not apply cleanly (see above)."; else echo "Result: some patches FAILED (see above). Nothing was force-applied."; fi
    exit 1
fi
if [ "$DRY_RUN" = "1" ]; then echo "Result: DRY-RUN PASSED - all patches apply cleanly in order."; else echo "Result: all patches applied."; echo "Next: build the ROM on your build server and test Spoofing in Settings."; fi
