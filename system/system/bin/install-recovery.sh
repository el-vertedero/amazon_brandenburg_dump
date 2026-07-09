#!/system/bin/sh
if ! applypatch -c EMMC:/dev/block/platform/mstar_mci.0/by-name/recovery:19927040:141855d63da866f67668267c3c8e4940ab32f8d7; then
  applypatch  EMMC:/dev/block/platform/mstar_mci.0/by-name/boot:13717504:4b610d8f526237c958a1d53c341b49c72feed4ae EMMC:/dev/block/platform/mstar_mci.0/by-name/recovery e39aac67c11c54d1c11f08857c6d56d1df3266ff 19924992 4b610d8f526237c958a1d53c341b49c72feed4ae:/system/recovery-from-boot.p && installed=1 && log -t recovery "Installing new recovery image: succeeded" || log -t recovery "Installing new recovery image: failed"
  [ -n "$installed" ] && dd if=/system/recovery-sig of=/dev/block/platform/mstar_mci.0/by-name/recovery bs=1 seek=19924992 && sync && log -t recovery "Install new recovery signature: succeeded" || log -t recovery "Installing new recovery signature: failed"
else
  log -t recovery "Recovery image already installed"
fi
