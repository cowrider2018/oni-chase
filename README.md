# BASIC 武士追鬼

一個寫成 BASIC 程式的遊戲（GW-BASIC 風格，加上 160×50 的大畫面），參加 itch.io 的 **Jam for All BASIC Dialects #8**（2026-12-31 16:00 截止）。主題是追趕、彈跳、點＋線：武士往上跳平台，追一隻在上方逃跑、一路丟彈跳滾木的鬼。

## 從這裡開始

依序讀：

1. **[TODOS.md](TODOS.md) 最上面的階段**：現在要做出什麼、做到什麼程度算完成、步驟順序。2026-12-13 起改成純 2D、160×50、往上爬的平台動作遊戲，第一版已做好，待試玩。
2. **[docs/architecture.md](docs/architecture.md)**：
   - 「不變式」和「`GAME.BAS` 合約」：能用哪些語法，預算多少。
   - 「Jam 版方向」：已定的玩法和暫定值。
   - 「Jam 版外殼」：網頁外殼可以做什麼、不能做什麼。
3. **[docs/philosophy.md](docs/philosophy.md)**：為什麼這樣設計。遇到取捨時，用它的「自洽檢查」判斷。
4. 要動美術時，再讀 **[docs/silhouette-to-text.md](docs/silhouette-to-text.md)**：Blender 拍剪影、轉成字元圖的流程。

最重要的一條線：**遊戲規則只能寫在 `game/GAME.BAS`**。JS 只有直譯器（`tools/basic.js`）和外殼（顯示、節拍、送鍵）。jam 規則要求寫明用哪種 BASIC 方言開發，遊戲邏輯若在 JS 就不算數。

## 常用指令

| 做什麼 | 指令 |
|---|---|
| 檢查引擎 | `node tools/basic.test.js` |
| 美術轉成 DATA | `node tools/cli.js pack` |
| 合併出 `GAME.BAS` | `node tools/cli.js build` |
| 檢查 `GAME.BAS`（嚴格模式、600 格、預算） | `node tools/cli.js check` |
| 重轉字元圖（需要 `art/ref/anim/` 的 PNG，不進 git） | `python tools/sil2art.py` |
| 開網頁（要從 repo 根目錄開，頁面會讀 `../tools/basic.js`） | `python -m http.server 8000`，然後打開 `http://localhost:8000/web/` |

## 目錄

| 路徑 | 內容 |
|---|---|
| `game/` | `MAIN.BAS`（手寫的遊戲規則）、`ART.BAS`（`cli.js pack` 產生的美術 DATA）、`GAME.BAS`（`cli.js build` 合併出來的成品，玩家拿到的就是它） |
| `tools/basic.js` | 我們的 GW-BASIC 子集直譯器（功利路線的引擎） |
| `tools/cli.js` | `pack`、`build`、`check` |
| `tools/sil2art.py`、`tools/oni_anim.py` | 美術管線：剪影轉字元圖、鬼的動作腳本 |
| `art/tengu2d.txt`、`art/tengu2dl.txt` | 新主角天狗武士的側面字元圖（臉朝右、臉朝左各實拍一份），35 欄 × 14 列，站姿 13 列 |
| `art/hero2d.txt`、`art/oni2d.txt` | 遊戲用的側面字元圖（舊的 80×25 版，在 160×50 上剛好是平台遊戲的大小；`pack` 會另外產生鏡像） |
| `art/hero2d50.txt`、`art/oni2d50.txt`、`art/hero80x6.txt`、`art/oni80x6.txt` | 240×50 時期的側面圖和一對一的圖，現在不打包 |
| `web/index.html` | 網頁外殼，跑 `game/GAME.BAS`，每秒 24 格（舊的 `ANIM.BAS` 展示在 `web/anim.html`） |
| `web/ink.js` | 墨色：GW-BASIC 的 16 色換成紙上的墨色，再依字元調明暗（`index.html`、`tengu.html` 共用） |
| `web/tengu.html` | 天狗的預覽頁：遊戲裡的 6 個動作（站立、跑步、空中、蓄力、出刀、被打中）× 朝右、朝左，照 `MAIN.BAS` 的用法播放，可畫出碰撞箱、放慢 |
| `web/scene.js`、`web/play*.html`、`web/keys.js` | JS 原型：3D 路和單挑的規則參考，jam 版不會用，最後會移除 |
| `docs/` | 理念、規格、美術管線 |

## 工作規則

- 每完成一個能跑、檢查通過的功能就 commit。
- 已定的決定記在 `docs/architecture.md`；還沒定的寫成「暫定」並註明預設值。
