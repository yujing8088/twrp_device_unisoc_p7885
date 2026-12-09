# 上游源码补丁

打到 TeamWin android-12.1 源码树（`git apply`）：

```bash
cd <tree>/system/core       && git apply twrp_patches/core_fastbootd.patch
cd <tree>/system/core       && git apply twrp_patches/core_reboot.patch
cd <tree>/bootable/recovery && git apply twrp_patches/recovery_manual.patch
```

- `core_fastbootd.patch`：fastbootd 枚举根因修复（阻塞式 HIDL getService →
  tryGetService）；GetCurrentSlot 回退 `ro.boot.slot_suffix`。
- `core_reboot.patch`：reboot 路径不整体覆写 BCB。
- `recovery_manual.patch`：fastbootd USB 角色看门狗（检查真实 gadget 绑定）、
  BCB AOSP 格式写入（`boot-recovery` + `--fastboot`）、gadget 硬写字符串等。
