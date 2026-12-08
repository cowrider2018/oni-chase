# TODOS

入口見 [README.md](README.md)，理念見 [docs/philosophy.md](docs/philosophy.md)，技術規格見 [docs/architecture.md](docs/architecture.md)。

## 已完成：M1「2D 追逐可試玩」（2026-12-08）

下一階段是 M2，見「之後的階段」。M1 的試玩手感還沒確認，暫定值都在 architecture.md 的表。

在瀏覽器打開 `web/index.html`，玩到一段完整的 2D 追逐：主角自動追鬼、躲或砍鬼的兩種攻擊、距離拉近到開打距離時顯示「追到了」。3D 單挑和結局不在這一階段。

### 完成的定義（全部做到才算完成）

1. `game/GAME.BAS` 用 `node tools/cli.js check` 檢查通過：
   - 嚴格模式編譯通過（只用合約裡的方言、每行不超過 80 字；240×50 之後改成 255 字）。
   - 用一段固定的按鍵跑 600 格（50 秒），每格的敘述數都不超過 3,000，回報最大值和平均值。
   - 程式檔（含 DATA）不超過 40 KB，給 GW-BASIC 的變數和字串留空間。
2. 網頁外殼 `web/index.html` 跑 `game/GAME.BAS`：80×25 字元畫面、每格寬高 1:2.4、每秒 12 格。外殼裡沒有任何遊戲規則（見 architecture.md「Jam 版外殼」）。
3. 玩法照 architecture.md「2D 追逐」，暫定值照該節的表：
   - 主角一直跑，什麼都不按距離也會縮短；按住 D 縮得更快。
   - A 格擋、W 或空白鍵跳、U I J K 四招，都有對應的側面動畫。
   - 鬼會丟滾木、會撲回來斜劈，兩種都能化解，沒化解就被打中往後退。
   - 距離最遠是「主角在最左、鬼在最右」，不會更遠。
   - 畫面上看得出距離（進度條）。
   - 距離縮到開打距離就停下，顯示「追到了」，按任意鍵從頭再追。
4. 文件同步：architecture.md 的規則、暫定值和實際程式一致。

### 步驟（照順序，每步做完就 commit）

1. [x] **引擎補 `RESTORE 行號`**：`tools/basic.js` 的 `RESTORE` 現在只回到第一筆 DATA。GW-BASIC 的 `RESTORE n` 可以從指定行開始讀，美術資料要靠它直接跳到某一格。加上後補 `tools/basic.test.js`，並把它加進 architecture.md 的方言清單。
2. [x] **`tools/cli.js`**：
   - `pack`：把 `art/hero2d.txt`、`art/oni2d.txt` 的選定影格壓成 DATA 行，產生 `game/ART.BAS`（DATA，加上跳到各影格的 `RESTORE` 查表，因為 `RESTORE` 只吃常數行號）。
   - `build`：把手寫的 `game/MAIN.BAS` 和 `game/ART.BAS` 合併成 `game/GAME.BAS`，並檢查行號不重疊。
   - `check`：照上面「完成的定義」第 1 條。
3. [x] **美術預算**：原始字元圖約 37 KB（主角 24 KB、鬼 12 KB），放不下。
   - 暫定每個動作只取單數格（1、3、5…，動畫變每秒 6 張）。
   - 每列改存成「前導空白數＋內容」或行程編碼。
   - 選法和格式寫進 architecture.md。
4. [x] **`game/MAIN.BAS` 骨架**：`WIDTH 80`、`KEY OFF`、`CLS`，主迴圈每格 `LOCATE 1,1` 印 25 列。地面一條線，配上會往左捲的地面點，看得出在跑。主角在左邊跑。
5. [x] **網頁外殼**：`web/index.html` 改成讀 `game/GAME.BAS`。按鍵照「Jam 版外殼」的合約送。舊的 `ANIM.BAS` 展示改名保留，或移到別頁。
6. [x] **追逐規則**：距離、D 加速、跳躍、格擋、四招、鬼逃跑。
7. [x] **鬼的兩種攻擊**：丟滾木、撲回來斜劈，以及各自的化解方式和被打中。
8. [x] **追到了**：到達開打距離時顯示結束畫面，按任意鍵重來。
9. [x] **試玩調整**：用 `check` 確認預算，調整暫定值，更新文件。

## 進行中：改成 240×50、放棄原版（2026-12-08）

- 決定：放棄手繪像素的做法，畫面直接做 240×50，不再要求能在原版 GW-BASIC 上跑（見 philosophy.md「轉向」）。
- [x] 引擎支援 `WIDTH 240, 50`，嚴格模式每行上限改成 255。
- [x] 2 倍解析度的側面圖 `art/hero2d50.txt`、`art/oni2d50.txt`。
- [x] `GAME.BAS` 改成 240×50，2D 只有跑、跳、輕縱劈（沿用前一個決定）。
- [ ] 在瀏覽器裡試玩確認。
- [ ] 待確認：2D 要不要恢復格擋和其他三招（美術都有）。
- [ ] jam 規定要寫明方言：現在是自訂方言（GW-BASIC 子集加 `WIDTH 240, 50`），上架前確認 jam 接受，itch 頁面怎麼寫。
- [ ] M2 的 3D 單挑改用 240×50 的 `hero80x6.txt`、`oni80x6.txt`。
- 確認：jam 只做 240×50 加我們的直譯器；原版 jam 之後再考慮（選項見 philosophy.md「轉向」：雙畫面，或原版外掛）。
- [ ] M3 的 `GAME.BAS` 單一檔案和照著打的 PDF 是浪漫路線的東西，jam 版要不要附上。

## 之後的階段

- **M2「單挑和結局」**
  - 追到後轉成 3D 單挑，規則照 architecture.md「鬼怪單挑」，美術用 `art/hero80.txt`、`art/oni80.txt`。場景重新設計成一列算一次、查表，每格不超過 3,000 個敘述。
  - 贏了顯示結局畫面；輸了回到 2D，從 80% 的進度重新追。
- **M3「上架」**
  - `cli.js dist` 產出網頁版 zip、`GAME.BAS`、照著打的程式碼 PDF。
  - itch 頁面要寫明方言（GW-BASIC）和主題（Chasing）。
  - 上傳前確認參考圖，以及由它直接轉出的字元圖，都沒有包進去。

## 其他待辦

### 共用

- [x] **主角重轉**：`art/hero40.txt`，取樣格子寬高 1:1.2，主角高 13 格。
- [x] **側面美術**：主角 `JUMP`、`GUARD-S` 和鬼的 `ONI-RUN`、`ONI-THROW`、側面 `ONI-CHARGE`，轉成 `art/hero2d.txt`、`art/oni2d.txt`。
- [ ] **定稿主角造型**：從 `HERO-REF-2SCARF` 開始調整到定稿。

### 功利路線（U）

- [x] **引擎**：`web/basic.js` 改成 `tools/basic.js`，加入字串和 `INKEY$`，加嚴格模式。每格的敘述數已經記在 `takeFrame()` 的 `stmts`。
- [ ] **終端機外殼**：`cli.js play`（不在 M1）。
- [ ] **願景（現在不做）**：效能量測顯示需要時，再做整份程式編譯成 JS 或 WebAssembly。

### 浪漫路線（R）

（2026-12-08 起暫停，jam 之後再考慮。）

- [ ] **取得原版**：確認原版 GW-BASIC 執行檔的合法來源，在 DOSBox 裡架好。
- [ ] **實際跑一次**：在原版上跑 `GAME.BAS`，確認兩件事：`LOCATE` 加結尾 `;` 的畫面更新方式真的不會捲動；第 25 列印滿 80 欄真的會捲動。
