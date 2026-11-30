"""產生影片用圖：(1) ALDH2 pLDDT 曲線 (2) 編號位移示意圖。只用標準函式庫，輸出 HTML/SVG。"""
import sys, pathlib
root = pathlib.Path(sys.argv[1])
res = {}
for l in open(root/'downloads/AF-P05091-F1-model_v6.pdb'):
    if l.startswith('ATOM') and l[12:16].strip() == 'CA':
        res[int(l[22:26])] = float(l[60:66])
n = max(res); W, H, L, T, B = 1200, 420, 70, 40, 60
x = lambda i: L + (i-1)/(n-1)*(W-L-30); y = lambda v: T + (100-v)/100*(H-T-B)
bands = [(90,100,'#0053D6','非常高 >90'),(70,90,'#65CBF3','高 70–90'),(50,70,'#FFDB13','低 50–70'),(0,50,'#FF7D45','非常低 <50')]
s = [f'<svg id="plddt" xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" font-family="WenQuanYi Zen Hei" style="background:#fff">']
for lo,hi,c,lab in bands:
    s.append(f'<rect x="{L}" y="{y(hi)}" width="{W-L-30}" height="{y(lo)-y(hi)}" fill="{c}" opacity=".15"/><text x="{x(40)}" y="{y(hi)+16}" font-size="13" fill="#333">{lab}</text>')
s.append(f'<rect x="{x(1)}" y="{T}" width="{x(17)-x(1)}" height="{H-T-B}" fill="#999" opacity=".25"/>')
s.append(f'<text x="{x(30)}" y="{y(28)}" font-size="15" fill="#444">← 粒線體導引序列 1–17（進粒線體後被切掉）</text>')
pts = ' '.join(f'{x(i):.1f},{y(v):.1f}' for i,v in sorted(res.items()))
s.append(f'<polyline points="{pts}" fill="none" stroke="#111" stroke-width="1.5"/>')
for pos,lab,c in [(504,'E504（文獻寫 E487）ALDH2*2','#c2185b'),(281,'R281（文獻 R264）鹽橋夥伴','#6a1b9a')]:
    s.append(f'<line x1="{x(pos)}" x2="{x(pos)}" y1="{T}" y2="{H-B}" stroke="{c}" stroke-width="2" stroke-dasharray="5 4"/><text x="{x(pos)-6}" y="{y(60)}" text-anchor="end" font-size="15" fill="{c}">{lab} pLDDT {res[pos]:.1f}</text>')
for t in (0,50,70,90,100): s.append(f'<text x="{L-8}" y="{y(t)+5}" text-anchor="end" font-size="13">{t}</text>')
for t in range(0,n+1,100): s.append(f'<text x="{x(max(t,1))}" y="{H-B+22}" text-anchor="middle" font-size="13">{max(t,1)}</text>')
s.append(f'<text x="{(W+L)/2}" y="{H-12}" text-anchor="middle" font-size="15">殘基位置（AFDB／UniProt 編號，含導引序列）</text><text x="18" y="{H/2}" font-size="15" transform="rotate(-90 18 {H/2})" text-anchor="middle">pLDDT</text></svg>')
plddt = ''.join(s)
# 編號位移示意
shift = '''<svg id="shift" xmlns="http://www.w3.org/2000/svg" width="1200" height="300" font-family="WenQuanYi Zen Hei" style="background:#fff">
<text x="30" y="40" font-size="22" font-weight="bold">同一個突變，兩種編號</text>
<rect x="30" y="80" width="140" height="50" fill="#bbb"/><text x="100" y="111" text-anchor="middle" font-size="16">導引序列 1–17</text>
<rect x="170" y="80" width="1000" height="50" fill="#0053D6"/><text x="670" y="111" text-anchor="middle" font-size="16" fill="#fff">成熟 ALDH2（粒線體內真正工作的酵素）</text>
<line x1="1050" x2="1050" y1="70" y2="140" stroke="#c2185b" stroke-width="4"/>
<text x="1170" y="170" text-anchor="end" font-size="18" fill="#c2185b">AFDB／UniProt：E504K（從 Met1 起算）</text>
<text x="1170" y="200" text-anchor="end" font-size="18" fill="#6a1b9a">傳統文獻：E487K（從成熟蛋白第 1 個起算）</text>
<text x="1170" y="240" text-anchor="end" font-size="20" font-weight="bold">504 − 487 = 17 = 導引序列長度</text>
<text x="30" y="285" font-size="15" fill="#555">在 AFDB 模型上直接找第 487 位 → 是 M（甲硫胺酸），不是 E。af-confidence 自動找出 +17。</text></svg>'''
out = root/'figures/figures.html'
out.write_text(f'<!doctype html><meta charset="utf-8"><body style="margin:0">{plddt}<br>{shift}</body>')
print('wrote', out)
