#!/bin/bash
# Shinkai Spoofing patches - check script
# Usage: ./check.sh [ROM_ROOT]
# Checks: required repos exist, spoofing is not already present, and every
# patch applies cleanly in order. The credit-footer patch depends on the
# Settings patches, so it is checked after them, in a temporary copy.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="${1:-$SCRIPT_DIR/..}"

echo "=============================================="
echo " Shinkai Spoofing patches - check"
echo " ROM root: $ROM_ROOT"
echo "=============================================="

FAIL=0
check_repo() {
    if [ -d "$ROM_ROOT/$1" ]; then echo "OK:   repo present: $1"; else echo "MISS: repo missing: $1"; FAIL=1; fi
}
check_repo "frameworks/base"
check_repo "packages/apps/Settings"

echo "--- Already present? (a hit means the patch may already be applied)"
for f in \
  "frameworks/base/core/java/android/security/trickystore/TrickyStoreService.java" \
  "frameworks/base/services/core/java/com/android/server/spoof/AxSpoofManager.java" \
  "packages/apps/Settings/src/com/android/settings/system/spoofing/Spoofing.kt" \
  "packages/apps/Settings/src/com/android/settings/system/spoofing/TrickyStoreContent.kt" \
  ; do
    if [ -f "$ROM_ROOT/$f" ]; then echo "  PRESENT: $f"; else echo "  absent:  $f"; fi
done

echo "--- Patch check: applying in order to a temporary copy"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/frameworks" "$TMP/packages/apps"
cp -a "$ROM_ROOT/frameworks/base" "$TMP/frameworks/base" 2>/dev/null
cp -a "$ROM_ROOT/packages/apps/Settings" "$TMP/packages/apps/Settings" 2>/dev/null

check_patch() {
    local repo="$1"; local patchfile="$2"
    if [ ! -f "$patchfile" ]; then echo "SKIP: $patchfile (no such file)"; return; fi
    if [ ! -d "$TMP/$repo" ]; then echo "SKIP: $repo (no such repo)"; FAIL=1; return; fi
    if (cd "$TMP/$repo" && git apply --check "$patchfile" 2>/dev/null); then
        echo "OK:   $repo : $(basename "$patchfile")"
        (cd "$TMP/$repo" && git apply "$patchfile" 2>/dev/null)
    elif (cd "$TMP/$repo" && git apply --check --reverse "$patchfile" 2>/dev/null); then
        echo "DONE: $repo : $(basename "$patchfile") (already applied)"
    else
        echo "FAIL: $repo : $(basename "$patchfile") (does not apply cleanly)"
        FAIL=1
    fi
}
P="$SCRIPT_DIR/patches"
check_patch "frameworks/base"        "$P/frameworks_base/01-trickystore.patch"
check_patch "frameworks/base"        "$P/frameworks_base/02-play-integrity-spoof-service.patch"
check_patch "frameworks/base"        "$P/frameworks_base/03-pixelprops-utils.patch"
check_patch "frameworks/base"        "$P/frameworks_base/04-axspoof-manager.patch"
check_patch "frameworks/base"        "$P/frameworks_base/05-duck-rkp.patch"
check_patch "packages/apps/Settings" "$P/packages_apps_Settings/01-settings-spoofing-ui.patch"
check_patch "packages/apps/Settings" "$P/packages_apps_Settings/02-settings-dashboard-entry.patch"
check_patch "packages/apps/Settings" "$P/packages_apps_Settings/03-settings-spoofing-strings.patch"
check_patch "packages/apps/Settings" "$P/packages_apps_Settings/04-settings-spoofing-plurals.patch"
check_patch "packages/apps/Settings" "$P/credit-footer/01-spoofing-credit-footer.patch"

if [ "$FAIL" = "1" ]; then echo "Result: CHECK FAILED - fix the items above before running ./apply.sh"; exit 1; fi
echo "Result: CHECK PASSED - all patches apply cleanly in order (or are already applied)."
