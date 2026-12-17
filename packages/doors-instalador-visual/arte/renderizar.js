const { chromium } = require('playwright'); const fs=require('fs'); const path=require('path');
(async()=>{ const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1000,height:1000}});
 const dir=process.argv[2], out=process.argv[3]; fs.mkdirSync(out,{recursive:true});
 for (const f of fs.readdirSync(dir).filter(f=>f.endsWith('.svg'))){
   await p.goto('file://'+path.join(dir,f)); await p.screenshot({path:path.join(out,f.replace('.svg','.png')),omitBackground:true});
 } await b.close(); })();
