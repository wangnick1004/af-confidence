const { chromium } = require('playwright');
(async () => { const b = await chromium.launch(); const p = await b.newPage({deviceScaleFactor:2});
  await p.goto('file://' + process.argv[2] + '/figures/figures.html');
  for (const id of ['plddt','shift']) await p.locator('#'+id).screenshot({path: process.argv[2] + `/figures/${id}.png`});
  await b.close(); })();
