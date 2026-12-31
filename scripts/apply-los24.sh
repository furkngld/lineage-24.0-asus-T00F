#!/usr/bin/env bash
# Apply vendored LineageOS 24.0 (Android 17) legacy-device patch set.
# Usage: apply-los24.sh <lineage-24.0-source-root>
set -uo pipefail

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <lineage-24.0-source-root>" >&2
    exit 1
fi

ROOT="$1"
REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PATCHES="$REPO_ROOT/patches/los24"

declare -A PATCH_MAP=(
    ["art"]="art"
    ["bionic"]="bionic"
    ["bootable_recovery"]="bootable/recovery"
    ["build_make"]="build/make"
    ["build_soong"]="build/soong"
    ["device_lineage_sepolicy"]="device/lineage/sepolicy"
    ["external_erofs-utils"]="external/erofs-utils"
    ["external_perfetto"]="external/perfetto"
    ["frameworks_av"]="frameworks/av"
    ["frameworks_base"]="frameworks/base"
    ["frameworks_native"]="frameworks/native"
    ["frameworks_opt_telephony"]="frameworks/opt/telephony"
    ["hardware_libhardware_legacy"]="hardware/libhardware_legacy"
    ["hardware_lineage_interfaces"]="hardware/lineage/interfaces"
    ["hardware_ril"]="hardware/ril"
    ["packages_apps_FMRadio"]="packages/apps/FMRadio"
    ["packages_apps_Messaging"]="packages/apps/Messaging"
    ["packages_apps_Settings"]="packages/apps/Settings"
    ["packages_apps_SetupWizard"]="packages/apps/SetupWizard"
    ["packages_apps_Updater"]="packages/apps/Updater"
    ["packages_modules_adb"]="packages/modules/adb"
    ["packages_modules_Connectivity"]="packages/modules/Connectivity"
    ["packages_modules_DnsResolver"]="packages/modules/DnsResolver"
    ["packages_modules_NetworkStack"]="packages/modules/NetworkStack"
    ["packages_modules_Wifi"]="packages/modules/Wifi"
    ["rigaz_egl"]="frameworks/native"
    ["system_bpf"]="system/bpf"
    ["system_core"]="system/core"
    ["system_libhwbinder"]="system/libhwbinder"
    ["system_linkerconfig"]="system/linkerconfig"
    ["system_memory_lmkd"]="system/memory/lmkd"
    ["system_netd"]="system/netd"
    ["system_sepolicy"]="system/sepolicy"
    ["system_vold"]="system/vold"
    ["system_zygote"]="system/zygote"
    ["vendor_lineage"]="vendor/lineage"
)

FAILED=0
APPLIED=0
LOG_DIR="$(mktemp -d)"
for dir in $(printf '%s\n' "${!PATCH_MAP[@]}" | sort); do
    patch_dir="$PATCHES/$dir"
    target="$ROOT/${PATCH_MAP[$dir]}"
    mapfile -t patches < <(find "$patch_dir" -maxdepth 1 -type f -name '*.patch' 2>/dev/null | sort)
    if [ "${#patches[@]}" -eq 0 ]; then
        continue
    fi
    if [ ! -d "$target" ]; then
        echo "SKIP ${PATCH_MAP[$dir]}: directory not found"
        continue
    fi
    log="$LOG_DIR/${dir}.log"
    if git -C "$target" am --3way "${patches[@]}" >"$log" 2>&1; then
        echo "OK   ${PATCH_MAP[$dir]} (${#patches[@]} patches)"
        APPLIED=$((APPLIED + ${#patches[@]}))
    else
        echo "FAIL ${PATCH_MAP[$dir]} (${#patches[@]} patches):"
        grep -m1 '^Patch failed at' "$log" || tail -5 "$log"
        FAILED=1
    fi
done
rm -rf "$LOG_DIR"
echo "Applied $APPLIED vendored LOS 24.0 patches"
exit "$FAILED"
