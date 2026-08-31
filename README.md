# SplitScreenPlus ◫
### Free macOS Window Manager & Snapping Tool | Supports Dual Monitors & Home Row Shortcuts

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS-lightgrey.svg)]()
[![Language: Swift](https://img.shields.io/badge/Language-Swift-orange.svg)]()

**SplitScreenPlus** is an ultra-lightweight, open-source macOS window manager utility that runs silently in the menu bar. Unlike the free tier of other window managers, it fully supports **dual/multiple monitors** and uses fast, ergonomic keyboard shortcuts on the home row (`Control + A/S/D/E`).

If you are looking for a **free alternative to Magnet, Rectangle, or SplitScreen on macOS** that doesn't bloat your system and works seamlessly across multiple displays, **SplitScreenPlus** is the perfect fit.

*Đọc tài liệu này bằng [Tiếng Việt](#tiếng-việt).*

---

## 🚀 Why SplitScreenPlus? (Features)
- **Multi-Monitor / Dual Display Snapping**: Easily move and snap windows to secondary monitors while preserving relative sizing.
- **Home Row Ergonomics**: No awkward key combinations. Resize and reposition windows with easy-to-reach shortcuts.
- **Ultra Lightweight & Native**: Built with pure Swift and raw Carbon APIs. Less than 2MB footprint and zero background CPU usage.
- **100% Free & Open Source**: No paywalls for essential features, no telemetry, and no tracking.

---

## ⌨️ Configured Keyboard Shortcuts
Control all windows using simple modifiers:
- **`Control + A`**: Snap window to the **Left Half**
- **`Control + S`**: Snap window to the **Right Half**
- **`Control + D`**: Maximize to **Full Screen** (without full-screen spaces lag)
- **`Control + E`**: Move window to the **Next Monitor/Display**

---

## 📥 Installation

### 1. Build and Bundle
Run the build script in your terminal to compile the Swift source files into a native `.app` bundle:
```bash
chmod +x build.sh
./build.sh
```

### 2. Move to Applications
```bash
mv SplitScreenPlus.app /Applications/
```

### 3. Launch and Grant Accessibility Permission
Run the app:
```bash
open /Applications/SplitScreenPlus.app
```
*Note: Because this is a window organizer, macOS requires you to grant **Accessibility** permissions (System Settings > Privacy & Security > Accessibility > Enable SplitScreenPlus).*

---

## ☕ Support & Donation / Ủng hộ tác giả

If this tool saves you time, consider buying the developer a coffee!

### 🌍 International Users
- **Buy Me a Coffee**: <img src="assets/buymeacoffee.png" width="160" alt="Quyên góp qua Buy Me" />

### 🇻🇳 Vietnam Users (Chuyển khoản trực tiếp VietQR)
You can scan the QR code using any Vietnamese banking app (Momo, ViettelMoney, Techcombank, etc.) to donate directly:

- **Momo**: <img src="assets/momo1.jpg" width="200" alt="Quyên góp qua MoMo" />
- **VietQR**: <img src="assets/vietqr1.jpg" width="200" alt="Quyên góp qua VietQR" />
---

## 🇻🇳 Tiếng Việt

**SplitScreenPlus** là ứng dụng quản lý, chia đôi và sắp xếp vị trí cửa sổ siêu nhẹ cho macOS, hỗ trợ tốt nhiều màn hình (Dual Monitors) và sử dụng các phím tắt công thái học trên hàng phím cơ sở (home row). Đây là **lựa chọn thay thế miễn phí hoàn hảo cho Magnet, Rectangle hay SplitScreen Free** trên Mac.

### ⌨️ Các phím tắt cấu hình:
- **`Control + A`**: Chia đôi cửa sổ sang **Trái**
- **`Control + S`**: Chia đôi cửa sổ sang **Phải**
- **`Control + D`**: Phóng to cửa sổ **Toàn màn hình**
- **`Control + E`**: Chuyển cửa sổ sang **Màn hình tiếp theo** (Dual Monitors)

### 🚀 Cài đặt:
1. Chạy file `./build.sh` để biên dịch ứng dụng.
2. Di chuyển `SplitScreenPlus.app` vào thư mục `/Applications`.
3. Mở ứng dụng và cấp quyền Trợ năng (Accessibility) trong phần Cài đặt Hệ thống.
