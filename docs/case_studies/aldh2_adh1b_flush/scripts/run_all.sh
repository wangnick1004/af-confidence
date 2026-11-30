#!/usr/bin/env bash
# 一鍵重現：ALDH2／ADH1B 喝酒臉紅 × AlphaFold DB × af-confidence
# 用法（在 repo 任何位置都可）：bash docs/case_studies/aldh2_adh1b_flush/scripts/run_all.sh
# 第 1–2 步使用 data/cache，可離線執行；第 3–4 步（下載 AFDB 原始檔、出圖）需要網路與 Node.js + Playwright。
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); REPO=$(cd "$ROOT/../../.." && pwd)
O=$ROOT/outputs; DL=$ROOT/downloads; EX=$REPO/examples; mkdir -p "$DL"
UA="Mozilla/5.0 (research script)"   # AFDB 檔案伺服器會擋 curl 預設 User-Agent
cd "$REPO"
# 工具發現對不上的突變時 exit code = 1（刻意設計，方便自動化判斷），只把 1 視為正常
afc() { python3 -m af_confidence "$@" --cache "$REPO/data/cache" || [ $? -eq 1 ]; }
# 1) 單一突變：照文獻寫法 vs 照模型寫法
afc ALDH2 E487K
afc ALDH2 E504K
# 2) 整批檢查 + 四種輸出
afc ALDH2 -f "$EX/aldh2_literature.txt"                    | tee "$O/aldh2_check.txt"
afc ALDH2 -f "$EX/aldh2_literature.txt" --format afdb     > "$O/aldh2_afdb_track.txt"
afc ALDH2 -f "$EX/aldh2_literature.txt" --format pymol    > "$O/aldh2.pml"
afc ALDH2 -f "$EX/aldh2_literature.txt" --format chimerax > "$O/aldh2.cxc"
afc ALDH2 -f "$EX/aldh2_literature.txt" --format tsv      > "$O/aldh2.tsv"
afc ADH1B -f "$EX/adh1b_literature.txt" | tee "$O/adh1b_check.txt"
afc ADH1B H48R                          | tee -a "$O/adh1b_check.txt"
# 3) 下載 AFDB 原始檔（模型、PAE 圖、AlphaMissense 表），存在 downloads/，不進版控
cd "$DL"
for f in AF-P05091-F1-model_v6.pdb AF-P05091-F1-predicted_aligned_error_v6.png AF-P05091-F1-aa-substitutions.csv; do
  curl -sf -A "$UA" -o "$f" "https://alphafold.ebi.ac.uk/files/$f"
done
grep -E "^(E504K|E496K|R101G)," AF-P05091-F1-aa-substitutions.csv | tee "$O/aldh2_alphamissense.txt"
cp AF-P05091-F1-predicted_aligned_error_v6.png "$ROOT/figures/"
# 4) 圖
python3 "$ROOT/scripts/make_figures.py" "$ROOT"
node "$ROOT/scripts/render.js" "$ROOT"
