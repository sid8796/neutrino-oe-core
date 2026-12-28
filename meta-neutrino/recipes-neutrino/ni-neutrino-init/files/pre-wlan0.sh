#!/bin/sh
if [ -d /run/ni-wifi-boot ] && [ ! -e /run/ni-wifi-boot/wlan0.boot-complete ]; then
    touch /run/ni-wifi-boot/wlan0.manual
fi
# Starting the supplicant does not mean WLAN is ready for IPv4 configuration.
/usr/sbin/ni-wifi-ifupdown start || exit $?

attempt=0
while [ "$attempt" -lt 30 ]; do
    if wpa_cli -i wlan0 status 2>/dev/null | grep -qx 'wpa_state=COMPLETED'; then
        exit 0
    fi
    sleep 1
    attempt=$((attempt + 1))
done

# ifup will not run post-down for an interface that failed in pre-up.
/usr/sbin/ni-wifi-ifupdown stop || :
echo 'wlan0: Wi-Fi connection timed out before IPv4 setup' >&2
exit 1
