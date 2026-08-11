#!/system/bin/sh

MODDIR="${0%/*}"
PID_FILE="/data/local/tmp/force_nr_only_slot0.pid"

if [ -r "${PID_FILE}" ]; then
  old_pid="$(/system/bin/cat "${PID_FILE}" 2>/dev/null)"
  if [ -n "${old_pid}" ] && /system/bin/kill -0 "${old_pid}" 2>/dev/null; then
    exit 0
  fi
fi

/system/bin/nohup /system/bin/sh "${MODDIR}/watchdog.sh" \
  </dev/null >/dev/null 2>&1 &
echo "$!" > "${PID_FILE}"

