#!/system/bin/sh

NR_ONLY_MASK="10000000000000000000"

/system/bin/settings put system power_center_5g_save_mode 0
/system/bin/cmd phone set-allowed-network-types-for-users \
  -s 0 "${NR_ONLY_MASK}"

current="$(/system/bin/cmd phone get-allowed-network-types-for-users -s 0 2>/dev/null)"
echo "SIM slot 1 allowed network types: ${current:-unavailable}"
echo "SIM slot 2 was not modified."

