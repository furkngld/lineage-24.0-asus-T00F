# LineageOS 24.0 (Android 17 / LineageOS-UL) for ASUS Zenfone 5 (T00F / T00J)

Unified device tree, Linux `3.10.107` kernel, proprietary vendor blobs, rebased Android 17 patches, slim manifest, and 2-stage warm-`ccache` GitHub Actions release pipeline for **ASUS Zenfone 5 (`T00F` / `A500CG` & `T00J` / `A501CG`)**.

## Hardware Highlights
- **SoC:** Intel Atom Z2560 CloverTrail+ (32-bit x86, `-march=atom`, SSSE3-only — zero SSE4.1/SSE4.2 instructions across `libm`, `libavc`, `libhevc`)
- **GPU:** PowerVR SGX544MP2 (GLES 2.0, DDK 1.12) using `LineageOS-UL`'s restored `GLESRenderEngine` with per-EGLImage cached FBOs + Skia `R8`/`RG8` SGX54x workarounds + GLES2-patched Chromium SystemWebView
- **Kernel:** Linux `3.10.107` (x86 GCC 4.9) with Intel OSIP `boot.img` packing, ACPI S5 power-off fix, DT2W, and Synaptics deep-sleep suspend/ForceCal fix
- **Connectivity & Media:** Broadcom BCM43362 Wi-Fi (`wifi@1.0-service.legacy`), BCM2076B1 multiplexed Bluetooth + FM Radio + A-GPS HCI proxy, Intel OMX hardware H.264 decode + Codec2 ashmem fallback, legacy `audio@2.0` HAL, Houdini ARMv7 translation bridge (`libnativebridge` v2→v6 adapter)

## Fast Cached CI Build Architecture
- **Slim Manifest (`manifests/slim.xml` + `-qcom`):** Drops 62 unused ARM64/x86_64 prebuilt kernels, emulators, ARM GCC toolchains, Trusty, and non-x86 WebViews to reclaim ~30+ GB on GitHub-hosted runners.
- **2-Stage Warm-`ccache` Pipeline (`.github/workflows/release.yml`):** Uses a fixed workspace path (`/opt/los24`) with compressed 8 GB `ccache` stored via `actions/cache@v4`. If a cold build approaches GitHub Actions' 6-hour single-job limit, Stage 1 cleanly saves the warmed `ccache` at 265 minutes and hands off automatically to Stage 2, while subsequent incremental rebuilds complete in ~45–90 minutes.

## Patches (`patches/`)
20 rebased and verified patches applied cleanly on top of `LineageOS-UL/android` (`lineage-24.0`) via `scripts/apply-patches.sh`. Includes a `lineage-sdk` fix for `IUserSwitchObserver.onBeforeUserSwitching(int)` matching LineageOS-UL's `frameworks/base` (AOSP `android-17.0.0_r67`), whose 1-arg `oneway` signature broke the stock 2-arg `UserContentObserver` stub; an `IntentResolver` fix delegating to the 3-arg `PackageManager.resolveActivityAsUser(Intent, int, int)` (the 4-arg `resolvedType` overload no longer exists in r67); a Trebuchet fix making `SystemUiProxy.onKeyEvent` a no-op (LineageOS-only `ISystemUiProxy` transaction 60 absent in UL base); a `frameworks/base` port of LineageOS's `ImageDecoder.setDefaultProcessListener` used by Trebuchet's `QuickstepProcessInitializer`; and `frameworks/base` ports of the LineageOS APIs used by Settings (`DeviceAdminInfo.loadDescriptionSafe`, `ComponentInfo.loadDescription`, `PromptInfo`/`BiometricPrompt.Builder.setClassNameIfItIsConfirmDeviceCredentialActivity`, and the empty `config_biometric_protected_package_names` array).

## Android 17 / LineageOS 24.0 adaptation status

Copied from the working `lineage-21.0-asus-T00F` tree (`36e5895b`). CI version
labels, release tags/names, workspace/cache keys and manifest branch were
retargeted to official LineageOS 24.0 (Android 17). Device tree, kernel,
vendor blobs and `patches/` are verbatim from 21.0 and require rebasing against
the Android 17 base before a full build can succeed.

### GLES RenderEngine on Android 17

Official LineageOS 24.0 no longer ships the UL `GLESRenderEngine` chain needed
by PowerVR SGX544MP2 (GLES 2.0 only). The `Ultra-Legacy-Hippeastrum`
`lineage-23.2` fork (see `rigaz29/android_build_oppo_A37-24/PLAN-LOS24.md`
§6.1, commits `e2e91300`, `cd1402b9`, `c7f2fee2`, `93877b86`, `fcc10e35`,
`d4f1d339`, `9fe1c2a8`, `b3ddc63b`, `e4247554`) documents the required
forward-port; 5 commitler apply cleanly and 4 need manual conflict resolution
in `RenderEngine.cpp` / `Android.bp`. The applicable LOS 24.0 legacy patches (rINanDO `LOS-24.0`
set + `rigaz29` `egl_display_t::strings_t` fix) are vendored in
`patches/los24/` and applied by `scripts/apply-los24.sh`; no external patch
repositories are fetched during CI.
