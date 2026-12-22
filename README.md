# BASIC 武士追鬼

一個寫成 BASIC 程式的遊戲（GW-BASIC 風格，加上 480×150 的大畫面），參加 itch.io 的 **Jam for All BASIC Dialects #8**（2026-12-31 16:00 截止）。主題是追趕、彈跳、點＋線：玩家操作武士在方塊平台上往右跑、跳、蹬牆，追一隻待在畫面右側、一路往後丟彈跳滾木的鬼。砍中牠就把牠打飛回原點；也能把滾木打出去撞牠，箭頭指著會飛的方向。被砍中或撞到三次，牠才停下來讓你追上。

## 從這裡開始

依序讀：

1. **[TODOS.md](TODOS.md) 最上面的階段**：現在要做出什麼、做到什麼程度算完成、步驟順序。2026-12-20 起是橫向的平台跑酷（移動和地形照 coparkour：加減速、蹬牆、地面和懸崖，點＋線是橫過畫面、把鬼一分為二的刀線），像素圖畫成純色方塊，畫面 480×150，待試玩。
2. **[docs/architecture.md](docs/architecture.md)**：
   - 「不變式」和「`GAME.BAS` 合約」：能用哪些語法，預算多少。
   - 「Jam 版方向」：已定的玩法和暫定值。
   - 「Jam 版外殼」：網頁外殼可以做什麼、不能做什麼。
3. **[docs/philosophy.md](docs/philosophy.md)**：為什麼這樣設計。遇到取捨時，用它的「自洽檢查」判斷。
4. 要動美術時，看 architecture.md 的「美術資料格式」：`img/` 的 PNG 怎麼轉成字元。

最重要的一條線：**遊戲規則只能寫在 `game/GAME.BAS`**。JS 只有直譯器（`tools/basic.js`）和外殼（顯示、節拍、送鍵）。jam 規則要求寫明用哪種 BASIC 方言開發，遊戲邏輯若在 JS 就不算數。

## 常用指令

| 做什麼 | 指令 |
|---|---|
| 檢查引擎 | `node tools/basic.test.js` |
| 美術（`img/*.png`）轉成 DATA | `node tools/cli.js pack` |
| 合併出 `GAME.BAS` | `node tools/cli.js build` |
| 檢查 `GAME.BAS`（嚴格模式、600 格、預算） | `node tools/cli.js check` |
| 試跑 bot：站遍每個落腳點，列出到不了的（約 2–3 分鐘） | `node tools/bot.js explore` |
| 逃跑 bot：從起點到終點最快的路線和時間（約 4 分鐘） | `node tools/bot.js escape` |
| 鬼的路網：從 `GAME.BAS` 算出 `game/NAV.BAS`，之後再 build（約 6 分鐘；改了地圖或移動程式就要重做，check 會擋） | `node tools/nav.js` |
| 鬼從每個落腳點跑到終點（約半分鐘） | `node tools/nav.js test` |
| 開網頁（要從 repo 根目錄開，頁面會讀 `../tools/basic.js`） | `python -m http.server 8000`，然後打開 `http://localhost:8000/web/` |

## 目錄

| 路徑 | 內容 |
|---|---|
| `game/` | `MAIN.BAS`（手寫的遊戲規則）、`ART.BAS`（`cli.js pack` 產生的美術 DATA）、`NAV.BAS`（`nav.js` 產生的鬼的路網）、`GAME.BAS`（`cli.js build` 合併出來的成品，玩家拿到的就是它） |
| `img/` | 自己畫的灰階像素圖：`s_*` 武士（16×16）、`m_*` 鬼（24×24），`stone.png` 地形的鵝卵石（8×8）、`level.png` 地形（彩色，一像素一格），檔名就是動作和第幾張 |
| `tools/basic.js` | 我們的 GW-BASIC 子集直譯器（功利路線的引擎） |
| `tools/cli.js` | `pack`、`build`、`check` |
| `tools/bot.js` | 測關卡的兩個 bot（只按鍵玩真的 `GAME.BAS`） |
| `tools/nav.js` | 算鬼的路網（用遊戲本身的移動程式搜按鍵）、測鬼跑得到終點 |
| `web/index.html` | 網頁外殼，跑 `game/GAME.BAS`，每秒 24 格 |
| `web/ink.js` | 墨色：GW-BASIC 的 16 色換成紙上的墨色，再依字元調明暗 |
| `docs/` | 理念、規格 |

舊外觀（天狗、舊的鬼、Blender 參考圖、剪影轉字元的工具、JS 原型）2026-12-19 移除。

## 工作規則

- 每完成一個能跑、檢查通過的功能就 commit。
- 已定的決定記在 `docs/architecture.md`；還沒定的寫成「暫定」並註明預設值。
