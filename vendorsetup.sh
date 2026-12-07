#
# Copyright (C) 2026 AERA Recovery Project contributors
#
# SPDX-License-Identifier: GPL-3.0-or-later
#

FDEVICE="lemonades"

aera_get_target_device() {
    local script_path
    script_path="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
    if echo "$script_path" | grep -q "$FDEVICE"; then
        AERA_BUILD_DEVICE="$FDEVICE"
    elif echo "$0" | grep -q "$FDEVICE"; then
        AERA_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$AERA_BUILD_DEVICE" ]; then
    aera_get_target_device
fi

if [ "$AERA_BUILD_DEVICE" = "$FDEVICE" ]; then
    export AERA_ENABLE_ROOT_MANAGER=0
    export AERA_ENABLE_MOBILE_DATA=0

    export LC_ALL=C
    export AERA_AB_DEVICE=1
    export AERA_PRODUCT_PREFIX=AERA
    export AERA_BUILD_STATUS=Unofficial
    export AERA_BUILD_TYPE=Beta
    export AERA_VANILLA_BUILD=1

fi
