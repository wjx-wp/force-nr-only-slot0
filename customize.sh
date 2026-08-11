#!/system/bin/sh

ui_print "- Force NR Only: physical SIM slot 1"
ui_print "- SIM slot 2 will not be modified"
ui_print "- Xiaomi 5G power saving will be disabled"

set_perm "${MODPATH}/service.sh" 0 0 0755
set_perm "${MODPATH}/watchdog.sh" 0 0 0755
set_perm "${MODPATH}/action.sh" 0 0 0755
set_perm "${MODPATH}/uninstall.sh" 0 0 0755

