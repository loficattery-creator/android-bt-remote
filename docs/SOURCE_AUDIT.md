# BtRemote 原始碼檢查紀錄

檢查日期：2026-12-08  
使用者提供檔案：`BtRemote-56ea84e6b8f16e45c6467768b72e1bcd8f322f72.zip`  
預期來源版本：`56ea84e6b8f16e45c6467768b72e1bcd8f322f72`

## 檔案檢查

- ZIP 可正常解壓，包含 573 個封存項目。
- 封存目錄名稱與要求的 GitLab commit SHA 相符。
- ZIP 不包含 `.git` 目錄或 Git object，因此無法在封存檔內執行 `git rev-parse` 進行獨立物件驗證；封存檔名稱與指定 SHA 相符，但不將檔名當成密碼學驗證。
- 專案授權：GPL-3.0（依專案 LICENSE 與 README）。
- 專案技術：Kotlin、Jetpack Compose、Material 3。

## Android 與建置設定

從 `app/build.gradle.kts` 讀取：

- `minSdk = 28`：最低 Android 9。
- `targetSdk = 36`。
- `compileSdk = 36`。
- `versionName = 1.12.1`。
- Android Gradle Plugin 9.2.1、Kotlin 2.4.0（依版本目錄設定）。

本次執行環境有 Java 21 及 Gradle Wrapper，但沒有設定 Android SDK（`ANDROID_HOME` / `ANDROID_SDK_ROOT`），因此尚未完成 APK 建置驗證。

## 藍牙 HID 現況

主要程式：`app/src/main/java/com/atharok/btremote/data/bluetooth/BluetoothHidCore.kt`

- 使用 Android `BluetoothHidDevice` Profile。
- 保留既有 HID 鍵盤／滑鼠輸入路徑。
- 目前 `sendTextReport()` 逐字將輸入字元轉為虛擬鍵盤配置的 HID key report；這不是 Unicode 文字通道，不能保證中文輸入。
- 不應以 Wi-Fi 新路徑取代或破壞現有 HID 控制。

## 繁體中文現況

- 有 `app/src/main/res/values-zh-rCN/strings.xml`，但未見 `values-zh-rTW`。
- `app/src/main/res/xml/locales_config.xml` 列出 `zh-CN`，未列出 `zh-TW`。
- 預設英文資源有 260 個字串鍵；簡體中文資源有 226 個字串鍵，存在未翻譯項目需補齊。
- 專案未宣告台灣繁體語系資源及 locale，這是繁體中文選項未正常顯示的直接待修項目。

## 更新功能現況

在 Kotlin、XML、Gradle 設定中搜尋 `update`、`updater`、`checkUpdate`，未發現應用程式內的更新檢查器或更新提示。Manifest 中的 `APPWIDGET_UPDATE`、程式中的 `updateTile()` / `updateAll()` 是 Android 小工具／快速設定磚更新，不是 App 版本更新功能。修改時不得誤刪這些系統功能。

## Wi-Fi 文字直傳的必要工作

- Manifest 目前未宣告 `android.permission.INTERNET`；Wi-Fi Remote v2 通訊需要補上必要網路權限。
- 新增 Android TV Remote v2 的 mDNS 探索、配對、TLS 身分保存、Remote channel 握手及 IME feature 協商。
- 只有電視宣告支援 IME feature 時才使用文字批次編輯；不支援時回退 Bluetooth HID。
- 不安裝本專案的電視端 App、IME 或其他接收程式。
- 不可宣稱所有品牌／型號都支援原生 Android TV Remote v2。

## GitHub 主 repo 與子模組結構（重要）

- GitHub 主 repo：`loficattery-creator/android-bt-remote`。
- 開發分支：`feat/wifi-text-input`。
- 主 repo 的 `.gitmodules` 將 `src` 指向 `https://gitlab.com/Atharok/BtRemote.git`；`src` 是 Git submodule gitlink，不是主 repo 中可直接透過一般 Contents API 修改的資料夾。
- 本次上傳的 ZIP 是子模組原始碼封存檔。不能把 `app/src/main/...` 的修改誤寫到主 repo 根目錄，也不能以文件提交冒充 App 程式碼已修改。
- 為達成「GitHub 為主」，下一個必要工程步驟是將這份 GPL-3.0 子模組原始碼正式鏡像／遷移到使用者 GitHub 帳號下的獨立 source repository，再將主 repo 的 submodule URL 與 gitlink 固定到該 GitHub repository 的精確 commit。必須完整保留授權、上游來源及 commit 對照紀錄。
- 在 GitHub source repository 尚未建立並確認前，不宣稱繁體語系檔已整合到可建置的 App source。

## 本次結論

原始碼已可讀取，Android 9 最低版本與現有 HID 架構符合專案基本方向。繁體中文資源與語系宣告尚未完成；Wi-Fi Remote v2 尚未實作；APK 尚未建置。後續只在 `feat/wifi-text-input` 開發，不修改 `main`。
