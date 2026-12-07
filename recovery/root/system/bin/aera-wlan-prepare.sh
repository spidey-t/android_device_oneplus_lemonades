#!/system/bin/sh

# AERA WLAN prepare/load/cnss helper for lemonades (sm8250 / QCA6390).
# Adapted from the AERA sm8250 instantnoodlep reference; keep lemonades-specific
# behavior minimal and safe. Driver may be built-in or modular depending on kernel.

module_name=qca_cld3_qca6390.ko
module=/system/lib/modules/kona/$module_name
socket_dir=/data/vendor/wifi/sockets
runtime_socket_dir=/tmp/aera-cnss-sockets
fs_ready=/sys/devices/platform/soc/b0000000.qcom,cnss-qca6390/fs_ready

wifi_data_ready() {
    grep -qE '^[^ ]+ /data (ext4|f2fs) ' /proc/mounts &&
        [ -d /data/vendor/wifi ]
}

socket_mount_ready() {
    grep -q " $socket_dir " /proc/mounts || return 1
    source_id=$(stat -Lc '%d:%i' "$runtime_socket_dir") || return 1
    target_id=$(stat -Lc '%d:%i' "$socket_dir") || return 1
    [ "$source_id" = "$target_id" ]
}

remove_socket() {
    if [ -L "$1" ]; then
        echo "AERA WLAN: refusing symlink socket: $1" >&2
        return 1
    fi
    if [ -S "$1" ]; then
        rm -f "$1"
    elif [ -e "$1" ]; then
        echo "AERA WLAN: refusing non-socket file: $1" >&2
        return 1
    fi
}

prepare_sockets() {
    wifi_data_ready || return 1
    [ ! -L "$socket_dir" ] && [ ! -L "$runtime_socket_dir" ] || return 1
    mkdir -p "$socket_dir" "$runtime_socket_dir" || return 1
    chmod 0770 "$runtime_socket_dir" || return 1

    if ! socket_mount_ready; then
        if grep -q " $socket_dir " /proc/mounts; then
            echo "AERA WLAN: unexpected socket mount" >&2
            return 1
        fi
        remove_socket "$socket_dir/cnss_user_server" || return 1
        remove_socket "$socket_dir/cnss_user_client" || return 1
        mount -o bind "$runtime_socket_dir" "$socket_dir" || return 1
    fi

    socket_mount_ready
}

driver_ready() {
    [ -e /sys/class/net/wlan0 ] && return 0
    [ "$(cat /sys/module/wlan/initstate 2>/dev/null)" = "live" ] && return 0
    grep -q '^wlan ' /proc/modules 2>/dev/null && return 0
    return 1
}

if [ "$1" = "cnss" ]; then
    # Do not let CNSS create root-owned sockets on decrypted userdata.
    prepare_sockets || exit 1
    remove_socket "$runtime_socket_dir/cnss_user_server" || exit 1
    remove_socket "$runtime_socket_dir/cnss_user_client" || exit 1
    socket_mount_ready || exit 1
    if [ -x /vendor/bin/cnss-daemon ]; then
        exec /vendor/bin/cnss-daemon -n -l
    elif [ -x /system/bin/cnss-daemon ]; then
        exec /system/bin/cnss-daemon -n -l
    fi
    echo "AERA WLAN: cnss-daemon not found" >&2
    exit 1
fi

if [ "$1" = "start" ]; then
    # Match the stock WiFi HAL: the built-in qcacld driver only brings up
    # wlan0 after userspace requests the HDD driver start through /dev/wlan.
    [ -c /dev/wlan ] || { echo "AERA WLAN: /dev/wlan control device missing" >&2; exit 1; }
    echo ON > /dev/wlan
    exit $?
fi

if [ "$1" = "load" ]; then
    # Provide 40ms_RTP.bin at paths requested by cnss/ueventd (modem mount can hide
    # ramdisk contents under /vendor/firmware_mnt; odm may be unmounted in recovery).
    if [ -f /vendor/firmware/aera/40ms_RTP.bin ]; then
        mkdir -p /vendor/firmware_mnt/image/qca6390 /odm/etc/wifi 2>/dev/null || true
        cp /vendor/firmware/aera/40ms_RTP.bin /vendor/firmware_mnt/image/qca6390/40ms_RTP.bin 2>/dev/null || true
        cp /vendor/firmware/aera/40ms_RTP.bin /vendor/firmware_mnt/image/40ms_RTP.bin 2>/dev/null || true
        cp /vendor/firmware/aera/40ms_RTP.bin /odm/etc/wifi/40ms_RTP.bin 2>/dev/null || true
    fi

    # Wait for decrypted /data/wifi state when available, but don't block forever
    # if /data/vendor/wifi is not present in this recovery layout.
    attempt=0
    while ! wifi_data_ready && [ "$attempt" -lt 30 ]; do
        sleep 1
        attempt=$((attempt + 1))
    done
    prepare_sockets || true

    if driver_ready; then
        setprop sys.aera.cnss.data_ready 1
        exit 0
    fi

    if [ -r "$module" ]; then
        insmod "$module" &
        module_pid=$!
        for attempt in 1 2 3 4 5 6 7 8 9 10; do
            driver_ready && break
            sleep 1
        done
        setprop sys.aera.cnss.data_ready 1
        wait "$module_pid" 2>/dev/null
        exit 0
    fi

    # No module file; if built-in driver appears later, supplicant wrapper waits.
    setprop sys.aera.cnss.data_ready 1
    exit 0
fi

echo "Usage: $0 load|cnss|start" >&2
exit 1
