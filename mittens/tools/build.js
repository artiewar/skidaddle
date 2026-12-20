const fs=require('fs');
const inner=f=>fs.readFileSync(f,'utf8').replace(/stroke-width="0"/g,'stroke-width="2" stroke-linejoin="round"').replace(/^[\s\S]*?<svg[^>]*>/,'').replace(/<\/svg>\s*$/,'');
const earnest=`<svg viewBox="0 0 800 800" xmlns="http://www.w3.org/2000/svg"><rect width="800" height="800" fill="#fff"/>${inner('earnest.svg')}</svg>`;
const smirk=`<svg viewBox="0 0 772 823" xmlns="http://www.w3.org/2000/svg"><defs>
<linearGradient id="bgv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1d4f58"/><stop offset=".45" stop-color="#2b6c76"/><stop offset="1" stop-color="#1f4258"/></linearGradient>
<radialGradient id="glow" cx="45%" cy="48%" r="55%"><stop offset="0" stop-color="#3d8f8c" stop-opacity=".9"/><stop offset="1" stop-color="#3d8f8c" stop-opacity="0"/></radialGradient>
<linearGradient id="bgr" x1="0" y1="0" x2="1" y2="0"><stop offset=".75" stop-color="#2a5470" stop-opacity="0"/><stop offset="1" stop-color="#2a5470" stop-opacity=".7"/></linearGradient>
<filter id="soft"><feGaussianBlur stdDeviation="6"/></filter></defs>
<rect width="772" height="823" fill="url(#bgv)"/><rect width="772" height="823" fill="url(#glow)"/><rect width="772" height="823" fill="url(#bgr)"/>
<g fill="#5fa7a6" opacity=".18"><rect x="15" y="250" width="105" height="105"/><rect x="40" y="500" width="110" height="110"/><rect x="140" y="620" width="70" height="90"/><rect x="690" y="380" width="82" height="110"/><rect x="300" y="10" width="90" height="70"/></g>
<g filter="url(#soft)" fill="#4a7f95" opacity=".55"><path d="M0 330 C30 360 40 420 30 470 C15 520 0 530 0 530 Z"/><path d="M0 560 C40 520 90 540 95 600 C100 680 60 760 0 790 Z"/><path d="M772 380 C735 400 705 450 708 520 C710 600 740 640 772 650 Z"/></g>
${inner('smirk_cat.svg')}</svg>`;
fs.writeFileSync('/home/user/skidaddle/mittens/index.html',`<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Mittens – Smirk &amp; Earnest</title>
<style>body{margin:0;min-height:100vh;display:flex;flex-wrap:wrap;gap:32px;justify-content:center;align-items:center;background:#1c2430;font-family:system-ui,sans-serif;color:#eee;padding:32px;box-sizing:border-box}
figure{margin:0;text-align:center}svg{width:min(42vw,480px);height:auto;border-radius:16px;display:block}figcaption{margin-top:10px;font-size:18px;letter-spacing:.05em}</style></head><body>
<figure>${earnest}<figcaption>Earnest</figcaption></figure>
<figure>${smirk}<figcaption>Smirk</figcaption></figure>
</body></html>`);
