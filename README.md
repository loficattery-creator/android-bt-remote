# 藍牙 HID 遙控器（Android）

![License](https://img.shields.io/badge/License-GPLv3-blue.svg)

將 Android 手機或平板變成通用藍牙 HID 輸入裝置，可作為**藍牙鍵盤、滑鼠與觸控板**使用。

本專案以原始 BT Remote 為基礎，目標裝置不需要另外安裝配套 App。Android 裝置會透過 Bluetooth HID Device Profile，直接傳送符合 HID 標準的鍵盤、媒體控制與滑鼠輸入訊號。

## 本專案調整目標

- 全面採用繁體中文（台灣用語）。
- 移除 App 內的更新檢查、更新提示及相關導引。
- 保留藍牙 HID 鍵盤、滑鼠、觸控板與原有操作功能。
- 以 GitHub Actions 建置 APK，並於 Releases 發布版本。
- 保留原專案授權與上游作者致謝資訊。

## 相容性

- **控制端（本 App）：** Android 9.0 以上，且裝置具備藍牙功能。
- **接收端：** 支援標準藍牙鍵盤／滑鼠輸入的系統，例如 Android／Android TV、Google TV、Fire OS、ChromeOS、iOS／iPadOS、tvOS、macOS、Linux、SteamOS 與 Windows。

實際可用功能仍取決於接收端系統及藍牙硬體支援情況。

## 原始碼與建置

本專案使用 `src` 子模組作為上游核心，並透過 `patches` 與 `res` 套用本專案修改。

```bash
git clone --recurse-submodules https://github.com/loficattery-creator/android-bt-remote.git
cd android-bt-remote
git submodule update --init --recursive
./build.sh
cd src
./gradlew assembleDefaultDebug
```

## 授權與致謝

本專案依原始專案 GPLv3 授權條款提供。感謝 [Atharok 的 BT Remote](https://gitlab.com/Atharok/BtRemote) 原始專案及所有上游貢獻者。

## 專案連結

- [GitHub 原始碼](https://github.com/loficattery-creator/android-bt-remote)
- [版本與 APK 下載](https://github.com/loficattery-creator/android-bt-remote/releases)
- [建置紀錄](https://github.com/loficattery-creator/android-bt-remote/actions)

## 自動建置

推送至 `main`、`feat/**`、`fix/**` 或 `release/**` 分支時，GitHub Actions 會自動建置 Debug APK。也可在 Actions 的「Android APK」工作流程中手動執行建置。
