# TODOS

## 技術架構

```
Blender 模型 + 骨架 ──► art/ref/anim/*.png ──► tools/sil2art.py ──► art/anim.txt ──┐
（…_run.blend）           （平塗剪影，不進 git）（材質色→字元）    （背面七組動作）  │
                                                                                    ├─► tools/build.py ──► web/
art/frames.txt ─────────────────────────────────────────────────────────────────────┤     （壓縮成 DATA、複製檔案）
src/anim.bas  （Dartmouth 風格 BASIC 主程式）────────────────────────────────────────┘
                                                                      web/ANIM.BAS
                                                                      web/anim.txt
web/basic.js   自製 BASIC 直譯器 ◄── web/index.html    （BASIC 輸出 → 字元畫面）
                                     web/designs.html  （canvas 動作表，12 fps）
```

### 動作層
- Blender 骨架：腿用 IK，褲裙與手臂依高度漸變權重，其餘部位剛性掛骨；右手有手腕骨握刀。
- 動作（每組 12 格、1 秒循環）：`RUN` 中、`TURN-L` 左轉、`TURN-R` 右轉、`SLASH-H` 橫砍、`SLASH-V` 豎劈。腿一律走跑步循環，揮刀只驅動上半身。
- 蓄力大招（每組 24 格、2 秒）：`CHARGE-H` 蓄力斜斬（蓄力時上身向左側彎、扭腰，右手比左手高，手臂伸直橫過身體、刀尖朝左下不超過 30°，峰值露出約 97% 刀長；跳起由左下往右上斬，斬擊面偏離水平 30°）、`CHARGE-V` 蓄力跳劈（蹲下舉刀並向右後扭腰，手在頭頂、刀尖朝左上約 45°，峰值露出約 100% 刀長；跳起後仰，轉回身體對折劈下）。蓄力、跳躍、落地時腿脫離跑步循環。
- 固定正交相機拍背面平塗剪影；`tools/sil2art.py` 依材質色盤轉字元，所有動作共用 `RUN` 的格子大小與原點（53×48 畫布），切換動作不會縮放或位移。
- 唯一例外：`CHARGE-V` 蓄力時手在帽簷下，斗笠會擋住刀柄與刀根。第 3–14 格另拍只有刀的圖（`CHARGE-V_sword_NN.png`），轉換時刀蓋過斗笠，但不蓋過身體。
- 側面跑步保留在 `art/anim_side.txt`，目前不顯示。

### 語言層
- **BASIC**：Dartmouth 風格。每行一個行號、一個敘述，只有數值變數；可用敘述為 LET、PRINT、GOTO、GOSUB、IF…THEN、ON…GOTO、FOR/NEXT、READ/DATA、DIM。
- **直譯器** `web/basic.js`：把每行編譯成 closure 後分批執行，不會卡住瀏覽器。輸出模擬電傳打字機，每印滿固定行數交給網頁當成一格畫面。同一份程式也能在 Node 執行。

### 資料層
- 字元圖檔案格式：
  - `=FRAME 名稱 寬 高`：一張字元圖
  - `=MIRROR`：左右鏡像
  - `=FADE`：特效淡一階
  - `=SEQ`：播放序列
- 6 階深淺，由深到淺：`@ # * + : .`
- `tools/build.py`：把字元圖做連續長度壓縮，寫進 BASIC 的 DATA 行，並檢查尺寸上限。
- `tools/img2art.py`：參考圖轉字元圖。
  1. 偏藍的像素當背景，留白。
  2. 人物顏色用 k-means 分成 6 群，依亮度對應 6 個字元。
  3. 人物範圍切成正方形再分 N×N 格，每格取佔最多的顏色。

### 顯示層
- 綠棕報紙色系 6 階墨色，配米色紙底。
- 每格為正方形。字元縮成 1/4 時用 canvas 繪製，避開中文版 Chrome 的最小字級限制。

### 驗證工具
- `tools/preview.js`：用 Node 在終端機輸出指定的畫面格。
- `tools/designs.js`：在終端機排出 `art/anim.txt` 的影格，同時檢查尺寸。

### 本機執行
```powershell
python tools/build.py
python -m http.server 8000 -d web
```
用 Chrome 開 `http://localhost:8000`（動作表在 `/designs.html`）。

## 計畫

- [ ] **定稿角色**：從 `HERO-REF-2SCARF` 開始，依指示逐步修改，直到造型和原作明顯不同，才能上架。
- [ ] **遊戲本體**：偽 3D 賽車式道路（每條掃描線投影的地面加上直立物件），由 BASIC 計算，網頁只負責顯示和接收輸入。
- [ ] **輸入**：直譯器加入讀鍵盤的方式（例如一個讀按鍵的函式）。先決定擴充到什麼程度，避免破壞經典語法的純度。
- [ ] **效能**：畫面變大或物件變多時，評估是否把 BASIC 程式整個預先編譯成一個 JavaScript 函式。
- [ ] **打包上 itch**：把 `web/` 壓成 zip，以 HTML5 遊戲上傳。上傳前確認參考圖，以及由它直接轉出的字元圖，都沒有包進去。
- [ ] **版控**：每完成一個功能就 commit。
