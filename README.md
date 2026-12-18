# EiliStore Feather 完整 UI — 獨立設計專案

獨立 SwiftUI 專案，照 Feather UI 設計形狀（只搬版面，不搬代碼／素材／品牌），
出 unsigned IPA 給用戶裝著看、決定，**不推 EiliStore 倉庫**。
全部 mock，不連 Apple、不簽名、不安裝真 App。

四分頁：軟體源／資源庫／My Apps／設定。資源庫 Feather 排列；
My Apps 右上加號選單、無排序；簽名學 SideStore 直接簽名安裝、
登入後自動註冊 UDID（帳號頁明示）；設定含主題色、APP 圖標樣式
（EL 六色 alternate icons）、進階 AFC 開關預設關。

## 檔案
- `EiliFeatherDesign/` — SwiftUI App（iOS 15、bundle com.eili.featherdesign）
- `project.yml` — XcodeGen 專案定義
- `.github/workflows/build.yml` — CI 出 IPA artifact
- `DESIGN.md` — 逐頁對版表
- `prototype/index.html` — 舊網頁原型（僅參考）
- `icon-variants/` — EL 圖標六色
