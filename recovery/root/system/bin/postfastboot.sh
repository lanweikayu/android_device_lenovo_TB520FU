#!/system/bin/sh
# TWRP calls this after Unmap_Super_Devices(), even if it returned false.
setprop twrp.fastboot.ready 1
