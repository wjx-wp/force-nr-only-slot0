#!/system/bin/sh

MODDIR="${0%/*}"
TAG="ForceNrOnly"
SLOT_ID="0"
NR_ONLY_MASK="10000000000000000000"
NR_LTE_MASK="11000001000000000000"
PID_FILE="/data/local/tmp/force_nr_only_slot0.pid"

log_message() {
  /system/bin/log -t "${TAG}" "$*"
}

apply_nr_only() {
  /system/bin/settings put system power_center_5g_save_mode 0 >/dev/null 2>&1
  /system/bin/cmd phone set-allowed-network-types-for-users \
    -s "${SLOT_ID}" "${NR_ONLY_MASK}" >/dev/null 2>&1
}

restore_automatic() {
  /system/bin/cmd phone set-allowed-network-types-for-users \
    -s "${SLOT_ID}" "${NR_LTE_MASK}" >/dev/null 2>&1
  /system/bin/settings delete system power_center_5g_save_mode >/dev/null 2>&1
}

cleanup() {
  /system/bin/rm -f "${PID_FILE}"
}

trap cleanup EXIT
# Keep SIGHUP ignored so nohup survives the APatch/ADB launcher exiting.
trap 'exit 0' INT TERM
echo "$$" > "${PID_FILE}"

# Telephony may start after APatch's service stage. Retry until the policy sticks.
attempt=0
while [ "${attempt}" -lt 90 ]; do
  if [ -e "${MODDIR}/disable" ] || [ -e "${MODDIR}/remove" ]; then
    restore_automatic
    log_message "module disabled during startup; slot0 restored to NR+LTE"
    exit 0
  fi

  apply_nr_only
  current="$(/system/bin/cmd phone get-allowed-network-types-for-users \
    -s "${SLOT_ID}" 2>/dev/null)"
  if [ "${current}" = "NR" ]; then
    break
  fi
  attempt=$((attempt + 1))
  /system/bin/sleep 2
done

log_message "APatch module active; slot0 allowed=${current:-unavailable}"

# Repair late carrier-config, SIM-swap, UI, or ROM overrides.
while true; do
  /system/bin/sleep 30

  if [ -e "${MODDIR}/disable" ] || [ -e "${MODDIR}/remove" ]; then
    restore_automatic
    log_message "module disabled; slot0 restored to NR+LTE"
    exit 0
  fi

  current="$(/system/bin/cmd phone get-allowed-network-types-for-users \
    -s "${SLOT_ID}" 2>/dev/null)"
  power_save="$(/system/bin/settings get system power_center_5g_save_mode \
    2>/dev/null)"
  if [ "${current}" != "NR" ] || [ "${power_save}" != "0" ]; then
    apply_nr_only
    log_message "slot0 policy repaired; previous=${current:-unavailable}, power_save=${power_save:-unavailable}"
  fi
done
