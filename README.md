# OrangeFox Recovery — Samsung Galaxy J4+ (`j4primelte`) **with WiFi**

OrangeFox Recovery (fox_16.0) device tree for the **Samsung Galaxy J4+ (2018)**
with the **OrangeFox WLAN feature enabled** (`OF_ENABLE_WLAN`): a WiFi page in
the recovery GUI, a `fox wlan` CLI, and `wpa_supplicant`/`wpa_cli`/DHCP wired
into the recovery ramdisk.

| | |
|---|---|
| Device | Samsung Galaxy J4+ (2018) |
| Models | SM-J415F / SM-J415FM / SM-J415DS / SM-J415GN |
| Codename | `j4primelte` |
| SoC | Qualcomm Snapdragon 425 (MSM8937), Adreno 308 |
| Kernel | prebuilt gzip `Image` (prima/WCNSS WLAN driver **built in**) |
| WiFi | Qualcomm WCNSS + **prima** driver, firmware loaded at runtime from the stock `/vendor` + modem partitions |
| Base | OrangeFox `fox_16.0` + recovery source branch `fox_16.0_wifidev` (WiFi) |

## Building

### GitHub Actions (recommended)

Open the **Actions** tab → *🦊 OrangeFox Recovery - Galaxy J4+ (j4primelte)* →
**Run workflow**. Defaults are already set for this device:

- `MANIFEST_BRANCH`: `16.0`
- `ENABLE_WIFI`: `true` (switches `bootable/recovery` to `fox_16.0_wifidev`)
- `DEVICE_TREE` / `DEVICE_TREE_BRANCH`: this repo / `main`
- `BUILD_TARGET`: `recovery`

The workflow syncs the OrangeFox source, builds `recoveryimage`, checks that
the image fits the device's **32 MB** `BOOT`/`RECOVERY` partitions, and uploads
the `OrangeFox-*.img`/`.zip` to a GitHub Release. If the build fails, the tail
of the build log is pushed to the `ci-debug` branch.

> Testing this branch before it is merged to `main`? Set
> `DEVICE_TREE_BRANCH` to your branch name when dispatching.

### Locally

```bash
repo init -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
mkdir -p .repo/local_manifests && cp fox_16.0_wifi.xml .repo/local_manifests/
repo sync
git clone https://github.com/ilovelinux774/j4-recovery device/samsung/j4primelte
export FOX_BUILD_DEVICE=j4primelte
. build/envsetup.sh && lunch twrp_j4primelte-eng && mka recoveryimage
```

## Flashing

Flash the built `OrangeFox-*.img` to the **`RECOVERY`** partition with your
usual flashing tool — both `BOOT` and `RECOVERY` boot custom images on this
device (verified on hardware).

- Flashing **`RECOVERY` only** is the standard approach and leaves the ROM's
  `boot.img` in `BOOT`, so Android keeps booting normally.
- If a unit ignores `RECOVERY` (one widely-cited report for this model claims
  the bootloader only loads `BOOT`), flash `BOOT` as well — but remember that
  replaces the ROM's boot image, so booting Android afterwards requires
  restoring the ROM's `boot.img` (or re-running the ROM installer).
- You can also flash the OrangeFox `.zip` from an existing custom recovery.

> If you flash through download mode with a CLI tool rather than your usual
> one: Samsung's download mode accepts only one command sequence per entry —
> write every partition in a single invocation and pass `--no-reboot`
> (details in the [krumjahn install kit](https://github.com/krumjahn/lineageos-j4plus-install-kit)).

Then reboot to recovery (Vol Up + Vol Down + Power, release Down when the
screen goes off, keep Vol Up + Power).

## Using WiFi

1. Boot OrangeFox, open the **WLAN page** (or run `fox wlan enable` over adb).
2. The GUI sets `sys.fox.wlan.up=1`; init starts `wifi-prepare`
   (`recovery/root/system/bin/wifi-start.sh`), which:
   - mounts the stock `/vendor`, modem (`/firmware`) and `/efs` partitions
     read-only — **no firmware blobs are stored in this repo**;
   - populates `/system/etc/firmware` with symlinks to the stock WCNSS
     firmware (`wcnss.mdt…` from the modem partition) and the prima
     config/NV (`/vendor/firmware/wlan/prima/…`);
   - points `firmware_class.path` at that directory, waits for `wlan0`, then
     starts the `wpa_supplicant` init service.
3. Pick your network in the GUI, or from adb:

```bash
adb shell wpa_cli -i wlan0 -p /tmp/recovery/sockets scan
adb shell wpa_cli -i wlan0 -p /tmp/recovery/sockets scan_results
adb shell wpa_cli -i wlan0 -p /tmp/recovery/sockets status
```

### Debugging

Everything the bring-up script does is logged:

```bash
adb shell cat /tmp/wifi-start.log     # script log incl. dmesg excerpts
adb shell dmesg | grep -iE 'wcnss|wlan|prima|firmware'
adb shell ls /sys/class/net/
adb shell ls /vendor/firmware/wlan/prima/   # prima config + NV present?
adb shell ls /firmware/image/ | grep wcnss  # WCNSS core firmware present?
```

The `wlan0 did not appear` case usually means the WCNSS core firmware was not
found in time — check the three listings above first.

## Notes & limitations

- **32 MB limit.** `BOOT`/`RECOVERY` are 33 554 432 bytes (read from the
  device's PIT). The CI step *Check image fits the 32 MB BOOT partition*
  warns if the built image is larger; an oversized image will not flash.
- **Firmware comes from the device.** The tree ships no WiFi blobs; the
  stock partitions must be intact (a full-wipe ROM install that removes
  `/vendor` WiFi files would break recovery WiFi).
- **Kernel.** The prebuilt `Image` is the gzip kernel from the official
  TWRP 3.7.0 tree for this device (TeamWin/android_device_samsung_j4primelte,
  `android-9.0` branch) — string inspection confirms `cfg80211`, `wlan_hdd`,
  `prima` and the WCNSS core are all built in.
- **Decryption.** FDE (`encryptable`/`forceencrypt` footer) via
  `TW_INCLUDE_CRYPTO`; this tree has not yet been validated on a locked/encrypted
  data partition — report issues if `adb` shows decryption failures.
- This is the **first OrangeFox tree for `j4primelte`**; expect to iterate
  with the CI logs on the first builds.

## Repository layout

```
BoardConfig.mk              board config (kernel, partitions, TWRP flags)
fox_j4primelte.mk           OF_* vars — OF_ENABLE_WLAN := 1 lives here
twrp_j4primelte.mk          product makefile
device.mk                   product bits (crypto, recovery libs)
vendorsetup.sh              FOX_* exports (FOX_TARGET_DEVICES, busybox…)
recovery.fstab              TWRP fstab (also shipped in the ramdisk)
recovery/root/              ramdisk overlay:
  init.recovery.qcom.rc       USB gadget, early /vendor+/firmware+/efs mounts,
                              wifi-prepare + wpa_supplicant services
  system/bin/wifi-start.sh    WiFi bring-up (logs to /tmp/wifi-start.log)
  system/etc/wifi/wpa_supplicant.conf
Image                       prebuilt kernel (gzip, 12.4 MB)
fox_16.0_wifi.xml           local manifest → fox_16.0_wifidev recovery branch
.github/workflows/build.yml CI build + release
```

## Credits

- [TeamWin/android_device_samsung_j4primelte](https://github.com/TeamWin/android_device_samsung_j4primelte) — prebuilt kernel, partition/board reference
- [geckyn/twrp_android_device_samsung_j4primelte](https://github.com/geckyn/twrp_android_device_samsung_j4primelte) — fstab and TWRP flags reference
- [obedtech0/samsung_j4primelte_dump](https://github.com/obedtech0/samsung_j4primelte_dump) — stock dump: WiFi firmware locations, stock `init.wifi.rc`, reference trees
- [AviderMin/ofrp_device_xiaomi_munch](https://github.com/AviderMin/ofrp_device_xiaomi_munch) — `OF_ENABLE_WLAN` implementation and the CI workflow this one is derived from
- [krumjahn/lineageos-j4plus-install-kit](https://github.com/krumjahn/lineageos-j4plus-install-kit) — hardware-verified partition map and flashing rules
- OrangeFox Recovery & TWRP teams
