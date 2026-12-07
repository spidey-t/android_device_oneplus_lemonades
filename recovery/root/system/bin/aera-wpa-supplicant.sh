#!/system/bin/sh

# Lemonades (sm8250/qca6390) AERA recovery WLAN supplicant wrapper.
# Wait for wlan0 (driver/module bring-up may complete after decrypt on some setups).
attempt=0
while [ ! -e /sys/class/net/wlan0 ] && [ "$attempt" -lt 55 ]; do
    sleep 1
    attempt=$((attempt + 1))
done

[ -e /sys/class/net/wlan0 ] || exit 1

mkdir -p /tmp/recovery/sockets

WPA=""
for c in /system/bin/wpa_supplicant /vendor/bin/hw/wpa_supplicant /vendor/bin/wpa_supplicant; do
    if [ -x "$c" ]; then
        WPA="$c"
        break
    fi
done

[ -n "$WPA" ] || exit 1

exec "$WPA" \
    -Dnl80211 \
    -iwlan0 \
    -dd \
    -O/tmp/recovery/sockets \
    -c/vendor/etc/wifi/wpa_supplicant.conf
