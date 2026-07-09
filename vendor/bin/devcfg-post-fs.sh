#!/vendor/bin/sh

# place logics depending on file system mounted in this file.

# set ro.odm.version.number
tvconfig_ota_version=`/vendor/bin/cat /vendor/tvconfig/config/tvconfig_ota_version.ini`
/vendor/bin/setprop ro.odm.version.number "$tvconfig_ota_version"

# set ro.vendor.product.series_number - start
IDME_OEM_DATA=`/vendor/bin/cat /proc/idme/oem_data`
SERIES_NO=""
# parsing "se=0401:" or "se=0401:aa=a"
if [[ $(/vendor/bin/expr "$IDME_OEM_DATA" : '^se=\(.*\):.*') != "" ]]; then
    SERIES_NO=$(/vendor/bin/expr "$IDME_OEM_DATA" : '^se=\(.*\):.*')
# parsing "se=0401"
elif [[ $(/vendor/bin/expr "$IDME_OEM_DATA" : '^se=\(.*\)$') != "" ]]; then
    SERIES_NO=$(/vendor/bin/expr "$IDME_OEM_DATA" : '^se=\(.*\)$')
# parsing "aa=a:se=0401:" or aa=a:se=0401:bb=b"
elif [[ $(/vendor/bin/expr "$IDME_OEM_DATA" : '.*:se=\(.*\):.*') != "" ]]; then
    SERIES_NO=$(/vendor/bin/expr "$IDME_OEM_DATA" : '.*:se=\(.*\):.*')
# parsing "aa=a:se=0401"
elif [[ $(/vendor/bin/expr "$IDME_OEM_DATA" : '.*:se=\(.*\)$') != "" ]]; then
    SERIES_NO=$(/vendor/bin/expr "$IDME_OEM_DATA" : '.*:se=\(.*\)$')
fi

if [[ "$SERIES_NO" != "" ]] && [[ ${#SERIES_NO} == 4 ]]; then
    /vendor/bin/setprop ro.vendor.product.demo_video_no "$SERIES_NO"
else
    echo "shop_demo:no correct series number found in $IDME_OEM_DATA" > /dev/kmsg
    /vendor/bin/setprop ro.vendor.product.demo_video_no ""
fi
# set ro.vendor.product.series_number - end

i="0"
# check if exists and timeout till 2s
while [ $i -lt 200 ] ;
do
    if [[ -f /sys/kernel/debug/is_support_dolby_vision ]] && \
    [[ -f /sys/kernel/debug/is_support_dolby_atmos ]] && \
    [[ -f /sys/kernel/debug/is_support_av1ex ]] ; then
         echo "is_support_dolby_vision, is_support_dolby_atmos and is_support_av1ex are ready in devcfg" > /dev/kmsg
         break
    fi
    /vendor/bin/sleep 0.01
    i=$(($i+1))
done

# Check the SOC capability
is_support_dolby_vision=`/vendor/bin/cat /sys/kernel/debug/is_support_dolby_vision`
if [ -z "$is_support_dolby_vision" ]; then
    # if can not find 'DOVI' info.
    is_support_dolby_vision="1"
fi
is_support_dolby_atmos=`/vendor/bin/cat /sys/kernel/debug/is_support_dolby_atmos`
if [ -z "$is_support_dolby_atmos" ]; then
    # if can not find 'ATOMS' info.
    is_support_dolby_atmos="1"
fi
is_support_av1ex=`/vendor/bin/cat /sys/kernel/debug/is_support_av1ex`
if [ -z "$is_support_av1ex" ]; then
    # if can not find 'AV1EX' info.
    is_support_av1ex="0"
fi

codecPopValue=0
# set modelgroup for netflix testing
if [ $is_support_dolby_vision == "1" ] ; then
    codecPopValue=$(($codecPopValue+1))
    echo "Set modelgroup for dovi model" > /dev/kmsg
    if [ $is_support_av1ex == "0" ]; then
        /vendor/bin/setprop ro.vendor.nrdp.modelgroup FTVET31DOVI2020
    else
        codecPopValue=$(($codecPopValue+4))
        /vendor/bin/setprop ro.vendor.nrdp.modelgroup FTVET31DOVIAV12020
    fi
elif [ $is_support_dolby_vision == "0" ] ; then
    echo "Set modelgroup for non-dovi model" > /dev/kmsg
    if [ $is_support_av1ex == "0" ]; then
        /vendor/bin/setprop ro.vendor.nrdp.modelgroup FTVET31HDR2020
    else
        /vendor/bin/setprop ro.vendor.nrdp.modelgroup FTVET31HDRAV12020
    fi
fi

# disable Atmos to resolve wrong Atmos status in eFuse
#if [ $is_support_dolby_atmos == "1" ] ; then
#   codecPopValue=$(($codecPopValue+2))
#fi

if [ $codecPopValue != "0" ] ; then
    codecPopValueHex=`printf "%x" $codecPopValue`
    /vendor/bin/setprop ro.vendor.media.codecs.fosext "$codecPopValueHex"
fi
echo "devcfg: ro.vendor.media.codecs.fosext $codecPopValue" > /dev/kmsg

/vendor/bin/setprop ro.vendor.media.codecs.fosext.ready true

config_name=`/vendor/bin/cat /proc/idme/config_name`
config_name_trimmed=${config_name%%_*}
if [[ $config_name_trimmed == "kayla" ]]; then
    echo "set audio effect xml path for $config_name" > /dev/kmsg
    /vendor/bin/setprop ro.audio.xml_effect.path "/vendor/etc/audio_effects_kyna.xml"
    /vendor/bin/setprop ro.vendor.amz.product.name "kyna"
elif [[ $config_name_trimmed == "brandenburg" ]]; then
    if [[ ${config_name:0:15} != "brandenburg_kay" ]]; then
        echo "enable acr for $config_name" > /dev/kmsg
        /vendor/bin/setprop audio.amazon.acr.enabled 1
    fi
fi
