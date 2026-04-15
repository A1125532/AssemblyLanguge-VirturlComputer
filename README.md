# 組合語言期末專題（MASM + Irvine32）

本專案是以 x86 組合語言（MASM）搭配 Irvine32 函式庫撰寫的期末作品，主體為一個「模擬桌面」主選單，整合 5 個互動小程式：

1. 哥布林猜謎（數字 + 符號）
2. 打地鼠（限時反應）
3. Tic-Tac-Toe（圈圈叉叉）
4. 蜂鳴器音樂播放器
5. 打字孵蛋（英詩打字練習）

---

## 專案特色

- 單一入口主畫面，以按鍵切換 5 種不同玩法。
- 以 Irvine32 提供的 I/O、隨機、時間控制與終端輸出能力建構互動介面。
- 整合 `PlaySound`（WAV 背景音）與 `Beep`（旋律播放）示範多媒體 API 呼叫。
- 各子功能支援回主選單，可形成持續互動的文字介面遊戲集合。

---

## 專案結構

```text
.
├─ 期末專題.sln
├─ Final/
│  ├─ main.asm                 # 主版本：5 合 1 功能完整整合
│  └─ Final.vcxproj
├─ 期末專題/
│  ├─ main.asm                 # 單一 Tic-Tac-Toe 版本（較精簡）
│  └─ 期末專題.vcxproj
└─ Debug/                      # 建置後輸出路徑（由 VS 建立）
```

> 建議以 `Final/main.asm` 作為主要展示與執行版本。

---

## 開發環境需求

- 作業系統：Windows
- IDE：Visual Studio 2022（Solution Format Version 12 / VS17）
- 工具鏈：
  - MASM（透過 VS Build Customization：`masm.props/masm.targets`）
  - Platform Toolset `v143`
- 必要函式庫：
  - `Irvine32.lib`
  - `kernel32.lib`
  - `user32.lib`
  - `gdi32.lib`
  - `winmm.lib`（供 `PlaySound` 使用）

### Irvine32 路徑需求

目前專案設定使用固定路徑：

- Include path: `C:\Irvine`
- Library path: `C:\Irvine`

若你的 Irvine32 安裝路徑不同，請在專案屬性中調整：

- `MASM > Include Paths`
- `Linker > General > Additional Library Directories`
- `Linker > Input > Additional Dependencies`

---

## 建置與執行

1. 開啟 `期末專題.sln`
2. 在方案總管選擇要執行的專案（建議 `Final`）
3. 設定組態：
   - `Debug | x86`（對應 `Debug | Win32`）
4. 建置並執行（`Ctrl + F5` 或 `F5`）

建置成功後，輸出檔預期位置為：

- `Debug\Final.exe`
- `Debug\期末專題.exe`

---

## 功能操作說明（Final 專案）

### 主選單

- 按 `1`：進入 App1 哥布林猜謎
- 按 `2`：進入 App2 打地鼠
- 按 `3`：進入 App3 圈圈叉叉
- 按 `4`：進入 App4 音樂播放器
- 按 `5`：進入 App5 打字孵蛋
- 按 `e`：離開程式（關機）

---

### App1：哥布林猜謎（`procedure_1`）

- 系統隨機產生：
  - 一個數字（`1~6`）
  - 一個字母符號（`A~F`）
- 玩家輸入 2 個字元進行猜測。
- 比對結果：
  - 全對：成功劇情與寶箱 ASCII 顯示
  - 對 1 個：提示接近答案
  - 全錯：若仍有機會則可再試
- 可按 `Q/q` 退出回主選單。

---

### App2：打地鼠（`procedure_2`）

- 玩法為 3x3 地洞，地鼠會隨機出現在其中一格。
- 鍵位對應採數字鍵盤直覺排列（7-8-9 / 4-5-6 / 1-2-3）。
- 限時 10 秒，命中即加分，結束顯示：
  - 本局分數
  - 歷史最高分
- 支援 `1` 重新開始；按 `q/Q` 可提前離開。
- 會嘗試播放 `sound.wav` 當背景音（非同步）。

---

### App3：Tic-Tac-Toe（`procedure_3`）

- 雙人輪流下棋（玩家 O 與玩家 X）。
- 輸入格式為兩碼座標：`11 ~ 33`。
  - 第 1 碼：列（row）
  - 第 2 碼：欄（col）
- 內建勝負判定（8 條線：3 橫、3 直、2 斜）。
- 顯示累積戰績：`O 勝 / X 勝 / 平手`。
- 可重複遊玩；在輸入或詢問階段可按 `Q/q` 離開。

---

### App4：音樂播放器（`procedure_4`）

- 提供 5 首旋律選單（小星星、全家、卡農、全聯、給艾莉絲）。
- 以頻率陣列 + 時值陣列逐音呼叫 `Beep` 播放。
- 播放完可選擇是否繼續下一首（`Y/y`）。
- 可在選歌時按 `Q/q` 退出。

---

### App5：打字孵蛋（`procedure_5`）

- 內容為逐字輸入英文詩句（Shakespeare Sonnet 98）。
- 介面會依輸入狀態改變文字顏色：
  - 已正確輸入字元
  - 當前字元正確/錯誤提示
  - 尚未輸入區段
- 依累積正確字數顯示寵物成長階段（Stage1~Stage4 ASCII）。
- 可按 `Q/q` 隨時離開回主選單。

---

## 程式架構概念

- `main`：主迴圈與選單分派。
- `procedure_1 ~ procedure_5`：五個子功能主流程。
- OOXX 模組拆為輔助程序：
  - `ShowScore`
  - `ClearBoard`
  - `DrawBoard`
  - `checkWin`
- 打字孵蛋有額外顯示程序：
  - `TypedWord_White`
  - `TypedWord_Gray`
  - `TypedWord_Red`
  - `TypedWord_Green`

---

## 版本與子專案說明

- `Final/`：整合版（推薦執行）
- `期末專題/`：單功能 OOXX 版本，可視為練習或早期版本

兩者皆在同一個 Solution 中，可個別建置執行。

---

## 已知問題與注意事項

1. **音效檔未隨專案提供**
   - `procedure_2` 會讀取 `sound.wav`
   - 若檔案不存在，背景音可能不播放（不影響主要流程）

2. **MASM 警告（非致命）**
   - 建置紀錄可能出現 `multiple .MODEL directives found`
   - 目前不影響 `Final.exe` 生成

3. **建議使用 Win32/x86**
   - Irvine32 常見為 32-bit 環境
   - 若改用 x64，需確認相依與組譯設定是否完整

---

## 可改進方向

- 將 5 個子功能拆為獨立 `.asm` 模組，降低單檔複雜度。
- 增加共用輸入驗證程序，統一錯誤輸入處理。
- 補齊資源管理（例如音效檔放置規範與路徑檢查）。
- 加入更完整的遊戲數據（例如持久化最高分、遊玩統計）。

---

## 授權與用途

本專案為課程期末專題用途。若要對外公開或延伸使用，建議補上明確授權條款（例如 MIT License）。

