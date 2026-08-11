# Force NR Only – SIM Slot 1

一个面向 APatch 的轻量模块：把物理卡槽 1（Android slot `0`）持续锁定为 **5G NR-only**，并关闭小米系统的 5G 节能策略。物理卡槽 2 不会被修改。

An APatch module that persistently keeps physical SIM slot 1 (Android slot `0`) on **5G NR-only** and disables Xiaomi's 5G power-saving policy. Physical SIM slot 2 is never modified.

## ⚠️ Safety warning / 安全警告

- 卡槽 1 将完全失去 LTE/4G 回落能力；5G 不可用时会直接断网。
- Voice calls, SMS, emergency calling, roaming, and carrier provisioning may be affected.
- 本模块适合固定位置、专用于数据热点的设备，不建议用于日常主力手机。
- 请先确认设备、SIM、套餐和所在地能够正常注册 5G SA/NR。

- SIM slot 1 loses all LTE/4G fallback. It will go offline when NR is unavailable.
- Voice calls, SMS, emergency calling, roaming, and carrier provisioning may be affected.
- This module is intended for stationary, data-only hotspot devices—not primary phones.
- Confirm that the device, SIM, plan, and location can register on 5G SA/NR before installing.

## What it does / 功能

- Forces slot `0` to the Android NR-only allowed-network bitmask.
- Disables Xiaomi `power_center_5g_save_mode`.
- Rechecks every 30 seconds and repairs carrier-config, UI, SIM-swap, or ROM overrides.
- Leaves physical SIM slot 2 untouched.
- Restores slot 1 to `NR + LTE` and restores the default Xiaomi power-saving setting when disabled or uninstalled.

## Installation / 安装

1. Download the ZIP from [Releases](../../releases).
2. Open APatch Manager → Modules → Install from storage.
3. Select the ZIP and reboot.
4. The module will appear as **Force NR Only - SIM Slot 1**.

安装完成后，可以使用模块的 Action 按钮立即重新应用策略。

## Verification / 验证

```sh
su -c 'cmd phone get-allowed-network-types-for-users -s 0'
```

Expected output:

```text
NR
```

Check the watchdog log:

```sh
su -c 'logcat -d -s ForceNrOnly:I'
```

## Manual recovery / 手动恢复

If APatch Manager is unavailable, restore slot 1 manually:

```sh
su -c 'cmd phone set-allowed-network-types-for-users -s 0 11000001000000000000'
su -c 'settings delete system power_center_5g_save_mode'
```

## Tested configuration / 已测试环境

- APatch `11219`
- Android 13 / Xiaomi HyperOS 1.0
- Qualcomm device (`alioth`)
- 5G SA registration

Other Android versions, OEM ROMs, and root frameworks are not guaranteed.

