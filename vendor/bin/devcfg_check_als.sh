#!/vendor/bin/sh

# place logics depending on file system mounted in this file.

# check if ALS sensor is connected and then set property to load als_service.ko
# to access this file
# als_device_file=/sys/bus/i2c/devices/2-0039/als_lux
# if [ -e "$als_device_file" ] ; then
#     echo "devcfg: als sensor detected." > /dev/kmsg
#     /vendor/bin/setprop ro.vendor.mstar.als_name "als_service"
# else
#     echo "devcfg: als sensor is not connected!" > /dev/kmsg
# fi
# set property to load als service driver only for Kayla

idme_device_config_name=`/vendor/bin/cat /proc/idme/config_name`
config_name=$(echo "$idme_device_config_name" | tr '[:upper:]' '[:lower:]')
config_name_trimmed=${config_name%_*}
if [ $config_name_trimmed == "kayla" ]; then
     # set property to load als service driver
     /vendor/bin/setprop ro.vendor.mstar.als_name "als_service_na"
     echo "set ro.vendor.mstar.als_name for NA model" > /dev/kmsg
elif [[ $config_name == "kaylaeu_ff"* ]]; then
     /vendor/bin/setprop ro.vendor.mstar.als_name "als_service_eu"
     echo "set ro.vendor.mstar.als_name for EU model" > /dev/kmsg
else
     echo "devcfg-check-als: unknown device_config_name - $idme_device_config_name" > /dev/kmsg
fi

