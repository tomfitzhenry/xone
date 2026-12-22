#! /usr/bin/env bash

LOADED_MODULES=$(lsmod | cut -d " " -f 1)

if [[ ${1:-} == "unload" ]]; then
    if [[ -f modules.order ]] && grep -qE '(^|/)xone_wired\.o$' modules.order && grep -qx 'xpad' <<< "$LOADED_MODULES"; then
        rmmod -f xpad
    fi
    grep -qx 'mt76x2u' <<< "$LOADED_MODULES" && rmmod -f mt76x2u

    for module in $LOADED_MODULES; do
        if [[ $module == xone_* && $module != xone_gip ]]; then
            echo "Unloading $module"
            rmmod -f "$module"
        fi
    done

    if grep -qx 'xone_gip' <<< "$LOADED_MODULES"; then
        echo "Unloading xone_gip"
        rmmod -f xone_gip
    fi
    exit 0
fi

# make sure ff-memless is loaded as it exports some needed symbols
if ! grep -qx 'ff_memless' <<< "$LOADED_MODULES"; then
    modprobe ff-memless
fi

mapfile -t MODULES < modules.order
for module in "${MODULES[@]}"; do
    module="${module%.o}.ko"
    echo "Loading $module"
    insmod "$module"
done
