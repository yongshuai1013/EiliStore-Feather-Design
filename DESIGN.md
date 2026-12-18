# EiliStore Feather 形狀 UI — 逐頁對版

獨立設計專案：只搬 Feather 的 UI 設計形狀（版面／分組／列／膠囊／工具列），
不搬 Feather 代碼、素材、品牌字樣；不推 EiliStore 倉庫、不出 IPA。
定版後才談搬回 eili。原型全部 mock，不連 Apple、不簽名、不安裝。

## 對版依據（Feather 源碼，2026-12-18 查證）

| 頁面 | Feather 源碼形狀 | 原型落實 |
|---|---|---|
| 分頁列 | TabEnum：Sources `globe.desk`／Library `square.grid.2x2`／Settings `gearshape.2`；原生 tab bar、選中 accent | 軟體源／資源庫／My Apps／設定四頁，線條圖標（非 emoji）、原生 tab bar；My Apps 佔 Certificates 位 |
| 共通 | 大標題導航、原生 List/Form 分組、NBSection 標題 title2 粗體＋右側 count 膠囊（quaternary fill）、footer caption 次要色、App 圖標連續圓角 size×0.2337 | 全頁照此；刪舊原型頁內說明 note 與實心色塊圖標 |
| 資源庫 | LibraryView：左 Edit、右檢查更新＋plus 選單（從檔案／從 URL 匯入）、searchable＋scope All/Signed/Imported、Signed/Imported 段＋count | 全照；scope 可切、編輯模式可選列、更新鈕可轉 |
| 資源庫列 | LibraryCellView：圖標 57、間距 18、標題＋`版本 • bundleID`、右側 pill（headline 粗體、12×6、Capsule）；Signed pill＝到期天數（到期色 0.85）、Imported pill＝Sign（accent 字、quaternary 底） | 全照；Sign 直接簽名安裝（學 SideStore，不跳簽名選項頁） |
| 軟體源 | SourcesView：右上 plus、searchable、第一段 All Repositories 列、Repositories 段＋count、列＝圖標＋名稱＋完整 URL | 全照；舊原型「精選 App」段移除（精選只在新增 sheet） |
| 新增來源 | SourcesAddView sheet Form：取消／儲存、Source URL 段＋footer、匯入／匯出段、Featured 段＋Add pill | 全照（sheet 形狀） |
| 來源詳情 | SourceAppsView：標題來源名、searchable、sort 選單、news 橫向卡、列圖標左下疊來源徽章、名稱＋`版本 • 描述`、下載 pill | 全照；sort 只在來源詳情，My Apps 無排序（用戶定版） |
| 設定 | SettingsView Form 順序：About/回饋段 → Appearance/App Icon 段 → Certificates 段 → Features 段 → Misc 段 → Reset；列圖標 SF Symbol 線條 accent、chevron 與值在右 | 順序照搬，內容換 Eili：About → 外觀/圖標 → 帳號 → 證書 → 功能（Anisette/安裝與配對/進階）→ 其他 → 重置；每列右側顯示目前值 |
| 外觀 | AppearanceView：UI Style segmented（System/Light/Dark）、Theme 橫向色票（圓形色＋名稱、選中描邊）＋自訂色、Store Cell Appearance（Standard/Big Description） | 全照且可切：淺/深色、Feather 11 色票（Default #848ef9 起）、自訂色、列樣式連動來源詳情 |
| APP 圖標 | AppIconView：分組列表、列＝圖標＋名稱＋副標＋選中 check | EL 六色列表（非舊原型三欄 grid），可切並回寫設定列值 |
| App 資訊 | 資訊頁：置中圖標、Info 段、Certificate 段、Bundle 段、Executable 段 | 點列開 sheet 照此分段 |

## 非 Feather、依用戶定版

- My Apps（SideStore 形狀）：右上加號選單（匯入 IPA 直接簽名安裝／選擇刷新
  App ID／匯入圖示）、無排序、帳號列明示 UDID 已自動註冊、已安裝列＋到期
  pill、全部刷新只換 profile；列元件沿用 Feather 形狀。
- 簽名進度 sheet：註冊 UDID → App ID → Profile → 簽名 → 安裝。
- Anisette：On-Device 開關（關＝遠端，遠端不進選項列）、目前 ADI 後端下拉
  只列 Android／macOS／Windows 三本機並顯示目前所用、單一 ADI 來源、
  Client Info 只留跟隨 ADI 後端、Reset adi.pb（#540 定版不回退）。
- 進階：AFC 開關預設關，開啟後 My Apps 選單多「直接 AFC 安裝」。
- 證書頁：目前證書＋App ID／裝置／Profile，無撤銷入口。
- iOS 15 落地：不用 iOS 26 玻璃工具列鈕，plus／更新為平面 accent 圖標。

## Token

- accent 預設 Feather Default `#848ef9`（可換主題色）
- 深色 bg `#000`、cell `#1c1c1e`、分隔線 inset 對齊文字；淺色 bg `#f2f2f7`、cell `#fff`
- 到期 pill 綠 `#30d158`／紅 `#ff453a`（0.85）；Sign/取得 pill quaternary 底

## 檔案

- `prototype/index.html` — 全頁面互動原型（手機寬、子頁 push、sheet、選單）
- `Sources/` — SwiftUI mock 骨架（iOS 15、未接邏輯、未編譯）
- `icon-variants/` — EL 圖標六色

定版後搬移順序（未批准前不動 eili）：token → 資源庫 → My Apps → 設定 → 軟體源。

## 2026-12-18 真機回報修正（Build #3 後）

- 軟體源分頁圖標：Feather 用 `globe.desk`，iOS 15 無此 SF Symbol，真機空白；
  改 iOS 15 有的 `globe`，形狀同為地球。
- 資源庫只顯示軟體源獲取的 App（用戶定版）：Signed/Downloaded 兩段，
  列照 Feather LibraryCellView 單列（圖標＋名稱＋版本•bundleID＋膠囊），列下不加來源行；手動匯入與已安裝管理在 My Apps，不進資源庫。
  功能照 Feather：搜尋真的過濾、scope 切換、Edit 多選刪除、檢查更新、
  Signed 點按進 Install 預覽、Downloaded 點 Sign 直接簽名、長按
  Install/Re-sign/Sign/App Info/刪除、空狀態指引去軟體源。
- 列排版：名稱單行截斷、膠囊 `fixedSize` 不換行（修 LiveContainer 斷字、
  347 days 膠囊撐成圓球）。
- My Apps（續簽）照 SideStore 源碼：Installed 24pt 粗體段頭＋右側
  Refresh All 文字鈕、列＝圖標 60＋名稱＋Sideloaded 副標＋
  「Expires in」＋tint 膠囊（min 77×35、`N DAYS`，點膠囊刷新該 App）、
  Inactive 段＋ACTIVATE；Eili 形狀保留更新橫幅與 App ID 剩餘頁尾。
- 資源庫搜尋列下只顯示分類標籤（All/Signed/Downloaded＋各軟體源），
  無段標題、無橫幅；點標籤篩選，檢查更新結果改彈窗。
- 分類標籤定版：全部／應用／遊戲（取代 Signed/Downloaded/來源標籤）。
- 分類標籤：全部／發現／應用／遊戲；發現＝只顯示新上架（標籤本身即意，列下不加徽章行）。
- 續簽 UI 照搬 SideStore 形狀：plain 全寬列（非 inset 卡片）、
  Installed/Inactive 段頭＋Refresh All、Expires in＋tint 膠囊點按刷新。
- 續簽動畫：點膠囊／Refresh All 時膠囊進度填充＋轉圈＋百分比，
  完成翻回 7 DAYS；Refresh All 逐個依序跑。

- 2026-12-18 真機截圖修正（#9 後）：My Apps 膠囊被 `maxWidth: .infinity`
  撐成半屏寬，改回 SideStore PillButton 內容寬度（min 77×35、
  fixedSize，進度填充以 GeometryReader 對膠囊自身寬度）；資源庫列下
  來源行（globe＋來源名）與「新上架」徽章行整段移除，列高回到
  Feather 單列形狀，間距 18。
