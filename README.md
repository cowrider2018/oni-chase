# BASIC 武士追鬼

一個寫成 BASIC 程式的遊戲（GW-BASIC 風格，加上 480×150 的大畫面），參加 itch.io 的 **Jam for All BASIC Dialects #8**（2026-12-31 16:00 UTC 截止，台灣是 2027-01-01 00:00）。報名主題選 **Chasing（追趕）**：玩家操作武士在方塊平台上往右跑、跳、蹬牆，追一隻待在畫面右側、一路往後丟彈跳滾木的鬼。牠一開始比武士快一倍；牠揮棒時反擊、或把滾木打出去撞牠（箭頭指著會飛的方向），每次都讓牠慢三成；追上去在牠跑的時候砍中一刀就贏；身後的地面一路坍塌，被追上掉下去就輸。

## 從這裡開始

依序讀：

1. **[TODOS.md](TODOS.md) 最上面的階段**：現在要做出什麼、做到什麼程度算完成、步驟順序。2026-12-20 起是橫向的平台跑酷（跑、跳、蹬牆、斬），像素圖畫成純色方塊，畫面 480×150。2026-12-24 已經充分可玩，剩上架和微調。
2. **[docs/architecture.md](docs/architecture.md)**：
   - 「不變式」和「`ONICHASE.BAS` 合約」：能用哪些語法，預算多少。
   - 「Jam 版方向」：已定的玩法和暫定值。
   - 「Jam 版外殼」：網頁外殼可以做什麼、不能做什麼。
3. **[docs/philosophy.md](docs/philosophy.md)**：為什麼這樣設計。遇到取捨時，用它的「自洽檢查」判斷。
4. 要動美術時，看 architecture.md 的「美術資料格式」：`img/` 的 PNG 怎麼轉成字元。

最重要的一條線：**遊戲規則只能寫在 `game/ONICHASE.BAS`**。JS 只有直譯器（`tools/basic.js`）和外殼（顯示、節拍、聲音、送鍵）。jam 規則要求寫明用哪種 BASIC 方言開發，遊戲邏輯若在 JS 就不算數。

## 常用指令

| 做什麼 | 指令 |
|---|---|
| 檢查引擎 | `node tools/basic.test.js` |
| 美術（`img/*.png`）轉成 DATA | `node tools/cli.js pack` |
| 合併出 `ONICHASE.BAS` | `node tools/cli.js build` |
| 檢查 `ONICHASE.BAS`（嚴格模式、600 格、預算） | `node tools/cli.js check` |
| 打包成 itch 要上傳的單一 HTML（寫到 `dist/`） | `node tools/cli.js dist` |
| 重做 itch 封面、YouTube 封面、icon（寫到 `docs/images/`） | `node tools/pictures.js cover` |
| 拍截圖候選（寫到 `dist/shots/`，挑好的放進 `docs/images/`） | `node tools/pictures.js shots` |
| 開網頁（要從 repo 根目錄開，頁面會讀 `../tools/basic.js`） | `python -m http.server 8000`，然後打開 `http://localhost:8000/web/` |

## 目錄

| 路徑 | 內容 |
|---|---|
| `game/` | `MAIN.BAS`（手寫的遊戲規則）、`ART.BAS`（`cli.js pack` 產生的美術 DATA）、`ONICHASE.BAS`（`cli.js build` 合併出來的成品，玩家拿到的就是它） |
| `img/` | 自己畫的灰階像素圖：`s_*` 武士（16×16，`s_attack` 除了 `1_1` 都是 24×16）、`m_*` 鬼（24×24）、`log_*` 滾木（24×8），`stone.png` 地形的鵝卵石（8×8），檔名就是動作和第幾張（`s_attack_n_m` 是第 n 刀的第 m 張） |
| `tools/basic.js` | 我們的 GW-BASIC 子集直譯器（功利路線的引擎） |
| `tools/cli.js` | `pack`、`build`、`check`、`dist` |
| `tools/pictures.js` | 做封面和 icon、拍截圖，圖都取自遊戲和 `img/` |
| `tools/png.js` | 讀寫 PNG，`cli.js` 和 `pictures.js` 共用 |
| `web/index.html` | 網頁外殼，跑 `game/ONICHASE.BAS`，每秒 24 格 |
| `sfx/` | 音效和配樂。`ONICHASE.BAS` 用 `PLAY "檔名"` 播音效，`PLAY "檔名", 淡入秒數` 循環播配樂、`PLAY "", 淡出秒數` 停掉 |
| `web/ink.js` | 顏色：紙色和每個方塊字母的顏色 |
| `docs/` | 理念、規格；`docs/images/` 是上架用的封面、icon、截圖 |

舊外觀（天狗、舊的鬼、Blender 參考圖、剪影轉字元的工具、JS 原型）2026-12-19 移除。

## 工作規則

- 每完成一個能跑、檢查通過的功能就 commit。
- 已定的決定記在 `docs/architecture.md`；還沒定的寫成「暫定」並註明預設值。
