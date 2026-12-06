#!/bin/bash
# Shinkai Spoofing patches - revert script
# Usage: ./revert.sh [ROM_ROOT] [--dry-run | -n]
# Reverts in reverse order: credit footer first, then Settings, then frameworks/base.
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="${1:-$SCRIPT_DIR/..}"
DRY_RUN=0
for arg in "$@"; do case "$arg" in --dry-run|-n) DRY_RUN=1 ;; *) ROM_ROOT="$arg" ;; esac; done
echo "Reverting Shinkai Spoofing patches in $ROM_ROOT (dry-run=$DRY_RUN)"
FAIL=0
revert_patch() {
    local repo="$1"; local patchfile="$2"
    if [ ! -f "$patchfile" ] || [ ! -d "$ROM_ROOT/$repo" ]; then echo "SKIP: $repo $(basename "$patchfile")"; return; fi
    echo "--- $repo : $(basename "$patchfile")"
    if [ "$DRY_RUN" = "1" ]; then
        (cd "$ROM_ROOT/$repo" && git apply --check --reverse "$patchfile" 2>/dev/null) && echo "  OK (dry-run)" || { echo "  WARN: reverse check failed"; FAIL=1; }
        return
    fi
    (cd "$ROM_ROOT/$repo" && git apply --reverse "$patchfile" 2>/dev/null) && echo "  OK" || { echo "  FAILED"; FAIL=1; }
}
P="$SCRIPT_DIR/patches"
revert_patch "packages/apps/Settings" "$P/credit-footer/01-spoofing-credit-footer.patch"
revert_patch "packages/apps/Settings" "$P/packages_apps_Settings/04-settings-spoofing-plurals.patch"
revert_patch "packages/apps/Settings" "$P/packages_apps_Settings/03-settings-spoofing-strings.patch"
revert_patch "packages/apps/Settings" "$P/packages_apps_Settings/02-settings-dashboard-entry.patch"
revert_patch "packages/apps/Settings" "$P/packages_apps_Settings/01-settings-spoofing-ui.patch"
revert_patch "frameworks/base"        "$P/frameworks_base/05-duck-rkp.patch"
revert_patch "frameworks/base"        "$P/frameworks_base/04-axspoof-manager.patch"
revert_patch "frameworks/base"        "$P/frameworks_base/03-pixelprops-utils.patch"
revert_patch "frameworks/base"        "$P/frameworks_base/02-play-integrity-spoof-service.patch"
revert_patch "frameworks/base"        "$P/frameworks_base/01-trickystore.patch"
[ "$FAIL" = "1" ] && exit 1
echo "Result: all patches reverted."
