# Android TV Remote v2：IME 文字輸入技術筆記

## 目的

本文件記錄在不安裝電視端第三方 App 的前提下，透過電視原生 Android TV Remote Service 進行文字輸入的協定依據。這是條件式能力，不是跨所有電視平台的通用標準。

## 協定結構

- mDNS：`_androidtvremote2._tcp`，通常公告在 TCP 6466。
- 配對：TCP 6467，TLS 雙向憑證驗證，依電視顯示的六位十六進位配對碼完成憑證信任。
- 遙控：TCP 6466，TLS 雙向憑證驗證。
- TLS 連線中的訊息使用 Protocol Buffers，並以 varint 長度前綴分框；不得以固定 4-byte 長度前綴取代。
- 配對完成後，遙控通道需先交換 Configure / SetActive，且只能請求電視宣告提供的 feature bits。

## IME 文字輸入流程

1. 建立已配對的 TLS 遙控連線。
2. 接收電視 Configure，檢查其 features 是否包含 IME（bit 4）。若未提供 IME feature，不得啟用中文直傳。
3. 回覆 Configure 時只請求電視已提供的功能，並包含 IME feature；完成 SetActive 握手。
4. 等待電視傳來 IME field（遠端訊息欄位 20），取得目前欄位 ID、inputType、文字狀態、選取範圍與 counter。
5. 手機使用原生 Android 輸入法完成組字後，透過 IME_BATCH_EDIT（手機至電視欄位 21）送出編輯操作。每筆 batch 必須帶目前 field ID 與 text counter，並以 replace edit 指定 start/end 與完整文字；送出後依協定更新 counter / 狀態。
6. 電視端可能回傳 IME text（欄位 22）、selection（欄位 23）或 reset（欄位 24）。收到 reset 後不可繼續以過期的 field/counter 盲目覆寫。
7. 欄位失焦、切換或關閉時，停止對舊 field ID 傳送編輯。

## 重要協定行為

- IME feature 啟用期間，Android TV Remote Service 會切換到其橋接 IME；最後一個遠端 IME 用戶端離開後會切回原輸入法。這是電視既有系統服務的行為，不需要安裝本專案的電視端 App。
- `inputType = 0` 表示目前沒有可編輯欄位；此時只能得知前景 App 資訊，不可假裝文字可輸入。
- 編輯批次只有在 field ID 符合目前欄位時才會套用；文字 counter 也會用來避免覆寫其他輸入來源的新內容。
- 欄位 ID 0 是 blind edit，會以刪除鍵與輸入文字的方式處理。正式實作應優先使用有 field ID、counter 及選取範圍的同步編輯，不應把 blind edit 當作一般可靠路徑。
- 電視端是否提供 IME feature、服務版本及實際文字欄位支援，依電視韌體而異。

## 實作拆分

### 純 Kotlin/JVM protocol 層

- Protobuf 訊息編碼／解碼與 varint framing。
- TLS client identity 產生、憑證保存及配對狀態管理。
- Pairing state machine（6467）。
- Remote state machine（6466），包括 Configure / SetActive、Ping 回應、IME field/text/selection/reset、IME batch edit。
- 單元測試：varint 邊界、部分 socket read、訊息 round-trip、IME replace / selection / counter、失焦及 reset。

### Android 層

- mDNS discovery 使用 Android `NsdManager`，並提供手動 IP 輸入。
- 憑證私鑰與配對資料存放於 app-private storage；可用時使用 Android Keystore 保護金鑰。
- 手機鍵盤輸入以 Compose / Android text state 提供完整 Unicode 字串與 selection；組字期間應依 IME composing 狀態處理，避免尚未確認的拼字候選反覆送入電視。
- 將 protocol 回傳的 TextStatus / selection 同步回手機輸入欄，避免手機與電視文字狀態分歧。
- 若連線中斷、IME feature 不存在、欄位失焦或協定拒絕編輯，停止傳送並顯示明確狀態；Bluetooth HID 功能保持獨立。

## 安全要求

- TLS 不能降級為明文。
- 配對碼只用於配對流程，不記錄於 log，不上傳遠端。
- 每個安裝產生自己的 client identity；不得把私鑰放入 Git、APK assets 或共用設定。
- 對電視自簽憑證的信任必須依協定配對流程建立，不能對所有連線無條件信任任何憑證。
- 所有 socket、憑證與狀態資源在斷線、取消配對及 Activity lifecycle 變更時正確關閉。

## 相容性聲明

此方案只適用於內建且啟用相容 Android TV Remote Service，並在 Configure 中提供 IME feature 的電視。mDNS 找得到裝置不代表一定支援文字輸入。非 Android TV / Google TV 系統及未提供 IME feature 的裝置，應維持原有 Bluetooth HID，不顯示 Wi-Fi 中文直傳可用。