# TODOS

理念見 [docs/philosophy.md](docs/philosophy.md)，技術規格見 [docs/architecture.md](docs/architecture.md)。玩法暫停在現況。

## 共用：`GAME.BAS`

- [x] **主角重轉**：`art/hero40.txt`，取樣格子寬高 1:1.2，主角高 13 格。
- [ ] **場景重新設計**：一列算一次、查表，每格不超過約 3,000 個敘述。
- [ ] **遊戲本體**：把已知規則寫成 `game/GAME.BAS`。
- [ ] **定稿角色**：從 `HERO-REF-2SCARF` 開始，依指示逐步修改，直到造型和原作明顯不同，才能上架。

## 功利路線（U）

- [ ] **引擎**：`web/basic.js` 改成 `tools/basic.js`，加入字串和 `INKEY$`，加嚴格模式。
- [ ] **計數模式**：加上計數模式和 `cli.js check`。
- [ ] **終端機外殼**：`cli.js play`。
- [ ] **網頁外殼**：`web/index.html` 改成 40×25 字元畫面。
- [ ] **願景（現在不做）**：效能量測顯示需要時，再做整份程式編譯成 JS 或 WebAssembly。

## 浪漫路線（R）

- [ ] **取得原版**：確認原版 GW-BASIC 執行檔的合法來源，在 DOSBox 裡架好。
- [ ] **實際跑一次**：在原版上跑 `GAME.BAS`，確認 `LOCATE` 加結尾 `;` 的畫面更新方式真的不會捲動。

## 上架 itch

- [ ] **`cli.js dist`**：產出網頁版 zip、`GAME.BAS`、照著打的程式碼 PDF。上傳前確認參考圖，以及由它直接轉出的字元圖，都沒有包進去。
