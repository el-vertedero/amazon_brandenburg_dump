#!/system/bin/sh
#
# Copyright (c) 2022 Amazon.com, Inc. or its affiliates.  All rights reserved.
# PROPRIETARY/CONFIDENTIAL.  USE IS SUBJECT TO LICENSE TERMS.
#

/system/bin/cp -rv /data/airplay/ /data/securedStorageLocation/com.apple.airplay.amazon.airplay/

# fix permissions
/system/bin/chmod -R go+rwx /data/securedStorageLocation/com.apple.airplay.amazon.airplay/airplay/
/system/bin/chmod -R go+rwx /data/securedStorageLocation/com.apple.airplay.amazon.airplay/airplay/.HomeKitStore

# clean-up
/system/bin/rm -rf /data/airplay
/system/bin/rm -rf /data/securedStorageLocation/com.apple.airplay.amazon.airplay/airplayApp
/system/bin/rm -rf /data/securedStorageLocation/com.apple.airplay.amazon.airplay/airplayDefault
/system/bin/rm -f /data/securedStorageLocation/com.apple.airplay.amazon.airplay/app.sock

