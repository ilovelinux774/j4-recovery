#!/system/bin/sh
# ---------------------------------------------------------------------------
# WiFi bring-up for Samsung Galaxy J4+ (j4primelte)
#
# Hardware: Qualcomm WCNSS + prima WLAN driver, BUILT INTO the recovery
# kernel (cfg80211 + wlan_hdd + prima + wcnss core, verified by string
# inspection of the prebuilt Image).
#
# Firmware/config sources on the stock device (mounted at runtime - no
# blobs are shipped in this repository):
#   /vendor/firmware/wlan/prima/WCNSS_qcom_cfg.ini   prima driver config
#   /vendor/firmware/wlan/prima/WCNSS_qcom_wlan_nv.bin  NV/calibration
#   /firmware/image/wcnss.{mdt,b00..b12}             WCNSS core firmware
#       (modem partition, vfat, mounted at /firmware)
#   /efs/wifi/.mac.info                              WiFi MAC address
#
# The kernel firmware loader is pointed at /system/etc/firmware (see the
# firmware_class.path kernel cmdline and step 4 below); this directory
# lives in the writable recovery ramdisk and is populated with symlinks
# to the files above.
#
# All output is logged to /tmp/wifi-start.log for adb debugging.
# ---------------------------------------------------------------------------
exec >>/tmp/wifi-start.log 2>&1

log() {
    echo "[wifi-start] $(date '+%H:%M:%S') $*"
}

log "=== starting ==="
log "kernel: $(uname -r)"

# --- 1. Make sure the stock partitions we need are mounted ---------------
if [ ! -e /vendor/firmware/wlan/prima/WCNSS_qcom_cfg.ini ]; then
    mkdir -p /vendor
    if mount -t ext4 -o ro /dev/block/bootdevice/by-name/vendor /vendor 2>/dev/null; then
        log "mounted /vendor"
    else
        log "WARNING: could not mount /vendor"
    fi
else
    log "/vendor already mounted"
fi

if [ ! -d /firmware/image ]; then
    mkdir -p /firmware
    if mount -t vfat -o ro,shortname=lower /dev/block/bootdevice/by-name/modem /firmware 2>/dev/null; then
        log "mounted /firmware (modem)"
    else
        log "WARNING: could not mount modem at /firmware"
    fi
else
    log "/firmware already mounted"
fi

if [ ! -d /efs/wifi ]; then
    mkdir -p /efs
    mount -t ext4 -o ro /dev/block/bootdevice/by-name/efs /efs 2>/dev/null || log "WARNING: could not mount /efs"
fi

# --- 2. Report what we found ---------------------------------------------
if [ -d /vendor/firmware/wlan/prima ]; then
    log "prima dir: $(ls /vendor/firmware/wlan/prima 2>/dev/null | tr '\n' ' ')"
else
    log "WARNING: /vendor/firmware/wlan/prima missing"
fi
if [ -d /firmware/image ]; then
    log "wcnss fw: $(ls /firmware/image 2>/dev/null | grep wcnss | tr '\n' ' ')"
else
    log "WARNING: /firmware/image missing"
fi
if [ -f /efs/wifi/.mac.info ]; then
    log "mac: $(cat /efs/wifi/.mac.info 2>/dev/null)"
fi

# --- 3. Report driver state ----------------------------------------------
if [ -d /sys/module/wlan ]; then
    log "wlan driver module present (built-in)"
else
    log "WARNING: /sys/module/wlan missing - driver not in kernel?"
fi
log "wlan0 state before bring-up: $(ls -d /sys/class/net/wlan0 2>/dev/null || echo absent)"
dmesg | grep -iE "wcnss|wlan|prima|firmware" | tail -n 30 | sed 's/^/[dmesg] /'

# --- 4. Build the firmware symlink farm ----------------------------------
# /system/etc/firmware is inside the writable recovery ramdisk and is the
# directory firmware_class.path points at (kernel cmdline + below).
mkdir -p /system/etc/firmware

if [ -d /firmware/image ]; then
    for f in /firmware/image/*; do
        [ -e "$f" ] || continue
        b=$(basename "$f")
        ln -sf "$f" "/system/etc/firmware/$b"
    done
    log "linked $(ls /system/etc/firmware | wc -l) files from modem"
fi

if [ -d /vendor/firmware ]; then
    for f in /vendor/firmware/*; do
        [ -e "$f" ] || continue
        b=$(basename "$f")
        [ -e "/system/etc/firmware/$b" ] || ln -sf "$f" "/system/etc/firmware/$b"
    done
    # prima config/NV directory
    if [ -d /vendor/firmware/wlan ]; then
        ln -sfn /vendor/firmware/wlan /system/etc/firmware/wlan
    fi
    log "firmware dir now: $(ls /system/etc/firmware | tr '\n' ' ')"
fi

# Point the kernel firmware loader at our directory (affects every
# request_firmware() that happens from now on).
if [ -w /sys/module/firmware_class/parameters/path ]; then
    echo /system/etc/firmware > /sys/module/firmware_class/parameters/path
    log "firmware_class.path -> $(cat /sys/module/firmware_class/parameters/path)"
fi

# --- 5. Wait for wlan0 ----------------------------------------------------
# The driver is built-in; the interface appears once the WCNSS core has
# its firmware. Give the kernel/ueventd a moment, then poll.
tries=0
until [ -d /sys/class/net/wlan0 ]; do
    if [ "$tries" -ge 60 ]; then
        break
    fi
    tries=$((tries + 1))
    sleep 0.25
done

if [ -d /sys/class/net/wlan0 ]; then
    log "wlan0 present after $((tries / 4)).$(( (tries % 4) * 25 ))s"
else
    log "ERROR: wlan0 did not appear"
    log "--- dmesg tail ---"
    dmesg | tail -n 60 | sed 's/^/[dmesg] /'
    log "=== failed ==="
    exit 1
fi

# --- 6. Control socket directory for wpa_supplicant/wpa_cli --------------
# OrangeFox's WLAN client uses this Unix control socket.
mkdir -p /tmp/recovery/sockets
chmod 0770 /tmp/recovery/sockets

# --- 7. Start the supplicant ---------------------------------------------
setprop ctl.start wpa_supplicant
log "wpa_supplicant requested"
log "=== done ==="
