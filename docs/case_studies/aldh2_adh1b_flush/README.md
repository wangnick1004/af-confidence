# ALDH2 喝酒臉紅 × AlphaFold DB × af-confidence：研究實作紀錄

這份紀錄的目標是讓任何人都能照著重現，也能直接收錄進自動化教科書。

## 一鍵重現
在 af-confidence 資料夾中執行：
```bash
bash docs/case_studies/aldh2_adh1b_flush/scripts/run_all.sh
```
工具檢查的部分使用 `data/cache` 的離線資料，不需要網路。下載 AFDB 原始檔（存到 `downloads/`，不進版控）
需要能連到 alphafold.ebi.ac.uk；出圖需要 Node.js + Playwright。

只想看工具輸出（完全離線）：
```bash
python3 -m af_confidence ALDH2 -f examples/aldh2_literature.txt --offline --cache data/cache
```

## 檔案
| 路徑 | 內容 |
|---|---|
| `examples/aldh2_literature.txt`、`examples/adh1b_literature.txt`（repo 根目錄） | 文獻寫法的突變清單，附出處 |
| `outputs/aldh2_check.txt`、`outputs/adh1b_check.txt` | 工具的文字輸出 |
| `outputs/aldh2.pml`、`outputs/aldh2.cxc` | PyMOL／ChimeraX 腳本 |
| `outputs/aldh2_afdb_track.txt` | AFDB 自訂標註 |
| `outputs/aldh2.tsv` | Excel 可開的表格 |
| `outputs/aldh2_alphamissense.txt` | AlphaMissense 分數 |
| `figures/plddt.png`、`figures/shift.png`、`figures/AF-...-predicted_aligned_error_v6.png` | 影片用圖 |
| `VIDEO_SCRIPT.md` | 8 分鐘影片腳本 |

## 做了什麼、怎麼做、檢查了什麼

| 步驟 | 做法 | 結果 |
|---|---|---|
| 1. 文獻查證 | PubMed 檢索 | TPMI 世代研究、China Kadoorie Biobank 用 Glu504Lys、口腔癌相關研究 |
| 2. 單一突變 | `af_confidence ALDH2 E487K` | 模型第 487 位是 M；工具找到 +17，對應 E504K（pLDDT 98.81） |
| 3. 整批檢查 | 3 個文獻寫法的突變 | E487K 和 E479K 一致指向 +17，證據為 strong；R84G 被標為 `!?`（應為 R101G） |
| 4. 直接查 UniProt | REST API | 導引序列 1–17；E504K 是 ALDH2\*2（rs671）；ADH1B 標準序列第 48 位是 **His** |
| 5. 結構分析 | 純 Python 讀 PDB 計算原子距離 | E504 與 R281（成熟編號 R264）相距 2.7 Å，形成鹽橋 |
| 6. pLDDT | 讀 PDB 的 B-factor 欄位 | 平均 95.9；只有第 1–23 位低於 70 |
| 7. AlphaMissense | AFDB 的 CSV | E504K 0.886（可能致病）、R101G 0.987、E496K 0.543（不確定） |

## 過程中自問的問題與解法

| 遇到的問題 | 原因 | 解法（可以學起來的經驗） |
|---|---|---|
| UniProt／AFDB 回 403 | 雲端環境的網路白名單沒有這兩個網站 | 只開放工具實際用到的兩個網站，不開放全部網路 |
| `curl` 下載 AFDB 檔案回 403 | AFDB 會擋 curl 預設的 User-Agent | 加上 `-A` 參數 |
| AFDB 網頁截圖顯示 Access Denied | 網站的反爬蟲機制 | 不繞過；介面畫面改由人工錄製 |
| 沒有 PyMOL 和 matplotlib | 環境限制 | 用純 Python 產生 SVG，再用 Chromium 轉成 PNG，不需安裝任何套件 |
| `run_all.sh` 中途停止 | 工具找到對不上的突變時 exit code = 1，這是刻意設計 | 用 `afc()` 包一層，只把 exit code 1 視為正常 |
| ADH1B R47H 沒有任何建議 | 「編號差 1」和「參考與變異寫反」同時發生，工具目前一次只考慮其中一種 | 列為工具的已知限制；影片中當成「工具不是萬能」的教學點 |

## 結論與限制
- AFDB 是**單體**模型。E487K 的顯性負效應發生在四聚體之間，單體模型看不到。
- 本研究只確認「位置」與「局部結構」。功能結論引用文獻和 AlphaMissense，不是我們自己的實驗結果。
