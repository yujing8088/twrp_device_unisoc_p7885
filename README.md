# 中国移动 eCloudPad25PDC（p7885）TWRP/OrangeFox 设备树

本设备树基于 byf3332 的紫光展锐 UMS9620 设备树（ZTE 7552N 模板），针对中国移动 eCloudPad25PDC 平板适配。

本仓库包含 OrangeFox Recovery（基于 TWRP，fox_12.1 / R12）的设备树，适用于中国移动 eCloudPad25PDC 平板（`p7885`、`uis7885_2h10`，紫光展锐 UMS9620 / P7885）。

## 当前状态

**可用** —— 可以编译出正常工作的 OrangeFox 12.1 `vendor_boot` 镜像。数据解密、备份/恢复、MTP、adb 和 Magisk 均已验证可用。此前的"无限重启进 recovery"问题已修复（见下文）。

已知限制见 [已知问题](#已知问题)。

## 设备参数

| 项目 | 值 |
| --- | --- |
| 设备 | 中国移动 eCloudPad25PDC |
| 产品 | eCloudPad25PDC（`p7885`） |
| 平台 | 紫光展锐 UMS9620 |
| 主板 | uis7885_2h10（平台 ums9620） |
| Android 版本 | Android 13 |
| 架构 | arm64 |
| 分区方案 | A/B |
| Recovery 位置 | `vendor_boot` |
| vendor_boot 头部版本 | Version 4 |
| vendor_boot 分区大小 | 104857600 字节 |
| vendor ramdisk 压缩方式 | 传统 LZ4 |

## 启动镜像布局

本设备没有独立的 recovery 分区，recovery 资源按原厂布局存放在 `vendor_boot` 中：

- 只有一个 `PLATFORM` 类型的 vendor ramdisk 条目
- 没有单独的 `RECOVERY` vendor ramdisk 片段
- 没有单独的 `DLKM` vendor ramdisk 片段
- 使用通用内核镜像（GKI）启动流程
- 使用原厂设备树二进制文件（DTB）

对应的编译配置如下：

```make
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
TARGET_NO_RECOVERY := true
```

保持 `BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT` 未设置，以维持单一 `PLATFORM` vendor ramdisk 的布局。

## 实现细节

vendor ramdisk 由原厂 platform ramdisk 和 TWRP recovery root 共同构建。

设备树在编译时处理以下内容：

- 原厂第一阶段 ramdisk 文件及各类 fstab
- 原厂内核模块和 recovery 模块加载列表
- Virtual A/B 与 `snapuserd` 支持
- 紫光展锐 recovery 的 init 和 ueventd 配置
- 第一阶段 fstab 准备
- ramdisk 文件权限元数据
- TWRP recovery 的 SELinux 策略和上下文
- 紫光展锐 configfs USB 配置
- 紫光展锐 DRM/KMS 显示支持
- ext4、F2FS、EROFs 和 VFAT 文件系统
- fastbootd 及 recovery 重打包工具
- Android FBE 与 metadata 加密支持

显示相关的编译钩子会在编译 `libminuitwrp` 之前安装 TeamWin 的通用 DRM/KMS 后端。该后端使用标准 KMS CRTC 和 page-flip 操作，适配本机的 `sprd-drm` 驱动。

## recovery 无限重启修复（BCB / misc 处理）

紫光展锐 UMS9620 的 bootloader 会把 `boot-recovery` 命令写入 **misc** 分区的 Bootloader Control Block（BCB）。OrangeFox/TWRP 自带的 `clear_bootloader_message()` 在这台设备上无法可靠清除该标记，导致进入一次 recovery 后，之后每次重启（包括从 recovery 里点"重启到系统"和"重启到 bootloader"）都会再次进入 recovery，形成死循环。

本设备树在 ramdisk 层面修复了这个问题：

- `recovery/root/clear_bcb.sh` 通过健壮的 `dd` / misc 路径查找，把 BCB 命令字段（`/dev/block/by-name/misc` 的前 32 字节）清零。
- `recovery/root/init.recovery.common.rc` 在 **`on property:ro.bootmode=recovery`** 代码块中启动 `clear_bcb` 服务（该 recovery 的 init 中只有这个代码块会可靠触发，`on boot` 不会触发），因此每次进入 recovery 都会清除 `boot-recovery` 标记，之后重启就会正常进系统。

> 注意：在这台设备上把 `clear_bcb` 挂到 `on boot` 是无效的，只有 `on property:ro.bootmode=recovery` 会被 recovery init 触发。

需要注意的是，该脚本只清除 `boot-recovery`，**会保留 `boot-fastboot` 标记**——TWRP 进入 fastbootd 依赖这个标记，早期版本把它一起清掉会导致进不去 fastboot。

如果旧镜像导致你卡在这个循环里，解决办法是：`fastboot erase misc`（清空整个 misc 分区），或者在 recovery 中执行 `adb shell dd if=/dev/zero of=/dev/block/by-name/misc bs=1 count=32 conv=notrunc`，然后 `adb reboot`。

## 屏幕 / 界面说明

recovery 的 framebuffer 是 480x854（竖屏）。OrangeFox 主题基准分辨率是 1080x1920，所以界面会按约 0.444 的比例在两个轴上等比缩放。

**不要在 `fox_p7885.mk` 中设置 `OF_SCREEN_H`**：强制设为 854 会让高度缩放变成 1.0，而宽度仍为 0.444，造成 2.25 倍的横向拉伸（图标被拉长、底栏过大、键盘缩放异常）。保持 `OF_SCREEN_H` 默认的 1920 才能维持等比。`OF_STATUS_H` 使用的是主题基准像素（以 1920 高为基准），`54` 约等于 24 个物理像素。

屏幕方向与触摸是配套的：面板硬件方向和内核触摸坐标都经过 180° 翻转，因此 TWRP 侧需要保持 180° 旋转，两者才能对齐。**不要修改旋转设置**。

## 已知问题

### 1. fastbootd 切换（已修复）

早期版本点"重启到 Fastboot"会回到 recovery 界面或卡死。原因是 `clear_bcb.sh` 清除了 BCB 中的 `boot-fastboot` 标记，且 BCB 读写只认 `by-name/misc` 单一路径。现已修复：脚本只清 `boot-recovery`、保留 `boot-fastboot`，BCB 读写增加了 `/dev/block/sda3` 后备路径。当前实测两种方式（`adb reboot fastboot` 和 TWRP 菜单）都能正常进入 fastbootd。

### 2. 数据分区解密（已修复）

早期版本 metadata 解密失败，原因是 ramdisk 中的 `ro.build.version.security_patch` 误写为 `2024-08-05`，而原厂 blob 对应的是 `2025-06-05`，导致 Trusty keymaster 判定密钥 blob 无效（返回 -33）。现已在 `prepare_recovery_ramdisks.py` 中使用原厂真实值 `2025-06-05`，实测解密成功、`/data` 正常挂载。

如果设备设置了锁屏，FBE 的 user 0 仍需要在 recovery 的解密提示中输入锁屏密码（PIN / 图案 / 密码）；这是 FBE 的正常行为，不是故障。

### 3. OrangeFox 徽标偶发卡住

偶尔进入 OrangeFox 时会停在启动画面、进不了图形界面。这是显示/主题初始化的偶发竞态，无法稳定复现。

**解决办法：** 长按电源键约 10 秒强制重启后再次进入 recovery。如果每次都卡住，重新刷入 `vendor_boot`。

## 编译

使用 OrangeFox 12.1（`fox_12.1`）manifest 通过 OrangeFox-Recovery-Builder 工作流编译。主要设备配置在 `fox_p7885.mk` 中：

- `FOX_AB_DEVICE := 1` —— A/B 设备，recovery 位于 `vendor_boot`。
- `OF_STATUS_H := 54` —— 状态栏高度（见屏幕说明）。
- `OF_DEFAULT_KEYMASTER_VERSION := 2.0`、`OF_SKIP_FBE_DECRYPTION := 0` —— 支持紫光展锐 Trusty KeyMint 2.0 / Gatekeeper 1.0 的 FBE。
- `TW_INCLUDE_FASTBOOTD := true`、`TW_INCLUDE_CRYPTO := true`。

## 刷入

```bash
fastboot flash vendor_boot_a twrp_vendor_boot.img
fastboot reboot recovery
```

注意这是 A/B 设备，必须指定 `_a` 槽位（不写会报 `partition size: 0`）。

### 4. fastbootd 不枚举（已修复，2026-12-09 验证通过）

fastbootd 界面能进，但主机认不出 USB 设备。根因三层，均已修复：

1. **UDC / 字符串**：`sys.usb.controller` 未设置导致 gadget 不绑定；
   product 字符串为空导致 Windows 错误 10。已在 `init.recovery.common.rc` /
   `init.recovery.ums9620_2h10.rc` 设置 `sys.usb.controller=25100000.dwc3`
   并硬写 product/manufacturer。
2. **USB 角色被抢**：init 的 `on fs && ro.debuggable=1` 会把 `sys.usb.config`
   抢回 adb。已加 guard 触发器（`twrp.usb.fastboot=1` 时强制回 fastboot）。
3. **fastbootd 卡死在 HAL（真凶）**：`FastbootDevice` 构造函数在 USB 初始化
   之前用阻塞式 `IBootControl::getService()` 等 vendor HAL（recovery 里
   /vendor 未挂载）→ 永久重试 → FunctionFS 从不初始化 → ffs.ready=0 →
   gadget 绑定触发器永不满足。已改 `tryGetService()`（见
   `twrp_patches/core_fastbootd.patch`）。

上游源码补丁放在 `twrp_patches/`（打到 TeamWin android-12.1 的
`bootable/recovery` / `system/core`）：

| 补丁 | 目标 | 内容 |
|---|---|---|
| `core_fastbootd.patch` | system/core | HAL tryGetService + slot_suffix 回退 |
| `core_reboot.patch` | system/core | reboot 不覆写 BCB |
| `recovery_manual.patch` | bootable/recovery | USB 看门狗、BCB AOSP 格式、gadget 字符串等 |

已知限制：recovery 内无 BootControl HAL，`fastboot set_active` 不可用；
刷分区请用显式后缀（如 `boot_a`）。
