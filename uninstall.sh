#!/system/bin/sh

PID_FILE="/data/local/tmp/force_nr_only_slot0.pid"
NR_LTE_MASK="11000001000000000000"

if [ -r "${PID_FILE}" ]; then
  watchdog_pid="$(/system/bin/cat "${PID_FILE}" 2>/dev/null)"
  if [ -n "${watchdog_pid}" ] && /system/bin/kill -0 "${watchdog_pid}" 2>/dev/null; then
    /system/bin/kill "${watchdog_pid}" 2>/dev/null
  fi
fi
/system/bin/rm -f "${PID_FILE}"

/system/bin/cmd phone set-allowed-network-types-for-users \
  -s 0 "${NR_LTE_MASK}" >/dev/null 2>&1
/system/bin/settings delete system power_center_5g_save_mode >/dev/null 2>&1

