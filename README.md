# Universal USB Mass Storage (UMS)

Turn any rooted Android device into a **resizable, sparse `ext4` virtual USB flash drive** over USB Mass Storage — ideal for **OpenWrt routers**, **Linux/macOS/Windows PCs**, **Android TVs**, and **media players**.

> *Made with Antigravity.*

---

## Features
- **Automatic Device Naming:** Auto-generates the `ext4` volume label from your phone's model name (e.g. `POCOF1`, `Pixel8Pro`, `GalaxyS23Ultra` — up to 16 chars) so routers mount it at `/mnt/<DeviceName>` (such as `/mnt/POCOF1`) and PCs/TVs display your device name in the attached drives list. You can also rename it anytime in the WebUI.
- **Universal USB Gadget & UDC Detection:**
  - Auto-detects the USB Device Controller (`sys.usb.controller` / `/sys/class/udc/*`) across Qualcomm (`dwc3`), MediaTek (`musb-hdrc` / `mtu3`), Exynos, and Pixel/Tensor devices.
  - Supports both **USB ConfigFS** (`/config/usb_gadget` or `/sys/kernel/config/usb_gadget`) and legacy **`android_usb`** (`/sys/class/android_usb/android0/f_mass_storage`).
  - Saves and restores your previous USB mode (`sys.usb.config`, e.g. `mtp,adb`) when turning UMS OFF.
- **Sparse `ext4` Virtual Drive (1 GB – 2 TB):**
  - Allocates a sparse image (`/data/ums_disk.img`) that only consumes real `/data` storage as files are written.
  - Dynamically reads `/data` capacity and lets you **create, grow, or shrink** the drive safely from the WebUI (`e2fsck` + `resize2fs`).
- **Local Phone Mount:**
  - Mounts the image directly on the phone at `/mnt/<DeviceName>` in the root mount namespace (`nsenter -t 1 -m`) when UMS is OFF so root file managers (such as MiXplorer) can read/write files locally.
- **Built-in WebUI + `action.sh` + Boot Autostart:**
  - Responsive light/dark WebUI (`webroot/index.html`) for KernelSU, KernelSU-Next, APatch, and KSU WebUIStandalone.
  - One-tap `action.sh` toggle from your root manager.
  - Optional boot autostart (`service.sh`).

---

## Prerequisites
1. **Rooted Android device** with **KernelSU**, **KernelSU-Next**, **APatch**, or **Magisk**.
2. **Kernel support for USB Mass Storage:**
   - Either `CONFIG_USB_CONFIGFS_MASS_STORAGE=y` (ConfigFS `mass_storage` function) or legacy `f_mass_storage` (`android_usb`).
   - *Note:* Some stock OEM kernels strip `mass_storage` from ConfigFS; custom kernels (or kernels with `CONFIG_USB_CONFIGFS_MASS_STORAGE` enabled) are required on those devices.
3. **Filesystem utilities:** `e2fsck`, `resize2fs`, and `mke2fs` (or `mkfs.ext4`) in `/system/bin` (included on most Android 9+ ROMs).

---

## Compatibility
| Component | Supported Range |
| :--- | :--- |
| **Android Versions** | Android 8 – 16+ (notifications require Android 11+ `cmd notification`, silently skipped on older versions) |
| **Root Managers** | KernelSU, KernelSU-Next, APatch, Magisk (WebUI requires KSU/APatch or KSU WebUIStandalone; `action.sh` works across all) |
| **SoCs / UDC** | Auto-detected via `sys.usb.controller` and `/sys/class/udc/*` (Qualcomm, MediaTek, Exynos, Tensor, etc.) |
| **Storage Capacities** | Any size from **1 GB to 2048 GB (2 TB)** sparse `ext4` |
| **Host Devices** | OpenWrt / Linux routers, Windows/macOS/Linux PCs (ext4 drivers needed on Windows/macOS), Android TVs, media boxes |

---

## Installation
1. Download or zip the module files (`module.prop`, `customize.sh`, `service.sh`, `action.sh`, `uninstall.sh`, `sepolicy.rule`, `bin/`, `webroot/`) into `universal-ums.zip` *(ensure all `.sh` files use Unix `LF` line endings)*.
2. Flash `universal-ums.zip` in **KernelSU / APatch / Magisk** and reboot.
3. Open the module's **WebUI** in your root manager (or **KSU WebUIStandalone**).

---

## Usage Instructions

### 1. First-Time Setup
1. Open the WebUI → **Control** tab.
2. Confirm **Kernel Gadget** shows `CONFIGFS` (or `ANDROID_USB`).
3. Enter your desired virtual drive size (e.g. `64` or `128` GB) and tap **Create Image**.

### 2. Connect to a Router / PC / TV
1. Toggle **USB Mass Storage (UMS)** **ON** (or tap the module's **Action** button).
2. Plug the USB cable into your router, PC, or TV.
3. The host will detect the drive with your device's label (e.g. `/mnt/POCOF1` on OpenWrt).
4. *(Optional)* Enable **Auto-Start on Boot** if the phone stays permanently plugged into a router.

### 3. Access Files Locally on the Phone
1. First **unmount the drive on your router/PC** (or unplug the USB cable) and toggle **USB Mass Storage (UMS)** **OFF**.
2. Toggle **Local Phone Mount** **ON**.
3. Open a root file manager (e.g. MiXplorer → Root `/` → `mnt` → `<DeviceName>`).

### 4. Resize or Rename the Drive
1. Open the WebUI → **Storage** tab.
2. To **resize**: choose a preset or enter a custom size (`1–2048` GB) and tap **Resize**.
3. To **rename**: turn UMS **OFF**, enter up to 16 characters (`A-Z`, `0-9`, `_`, `-`), and tap **Rename**.

### Safe Usage Rule
- **Never mount simultaneously:** Do not enable **Local Phone Mount** while the image is mounted on a router/PC over USB, and always unmount on the host before toggling UMS OFF or resizing to prevent `ext4` corruption.

---

## Optional Overrides
Create `/data/adb/modules/universal-ums/config.env` to customize paths or label:
```sh
IMG_PATH="/data/ums_disk.img"
MNT_PATH="/mnt/POCOF1"
DRIVE_LABEL="POCOF1"
```
*(Existing `/data/openwrt_disk.img` from earlier setups is automatically detected if `/data/ums_disk.img` does not exist.)*

---

## Disclaimer
This module requires root privileges and modifies your device's USB gadget configuration and virtual `ext4` disk images. Always back up important data and properly unmount the drive on the host before unplugging or resizing. Provided **"as is"** without warranty of any kind under the [MIT License](LICENSE); the author is not responsible for data loss, filesystem corruption, or device issues.
