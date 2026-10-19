const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
const {chromium}=require('%USERPROFILE%/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const root=__dirname,checks=[],errors=[];
function check(ok,label){if(!ok)throw Error(label);checks.push(label)}
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe'});
 try{
  const page=await browser.newPage({viewport:{width:1500,height:1000}});
  page.on('pageerror',e=>errors.push(e.message));
  await page.goto(pathToFileURL(path.join(root,'Terrain-Fit-Review.html')).href);
  check(await page.evaluate(()=>TERRAIN_REVIEW.records.length===1098),'All surveyed records loaded');
  await page.fill('#search','SITE_OPEN_INN');
  await page.locator('#rows details').first().click();
  check((await page.locator('#rows').innerText()).includes('-1024'),'Corrected dry inn position visible');
  await page.fill('#search','');await page.selectOption('#filter','consolidated_source');
  check(await page.locator('#rows details').count()===20,'Twenty rejected patch replacements inspectable');
  await page.selectOption('#filter','engineered_floor_fit');
  check(await page.locator('#rows details').count()===44,'All engineered floors inspectable');
  check(await page.locator('img').evaluate(im=>im.complete&&im.naturalWidth>1000),'Opening survey image loads');
  await page.setViewportSize({width:390,height:844});
  check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Terrain review fits phone width');
  await page.screenshot({path:path.join(root,'production/terrain-fit/review-mobile.png'),fullPage:false});
  await page.setViewportSize({width:1500,height:1000});
  await page.goto(pathToFileURL(path.join(root,'World-Visual-Atlas.html')).href);
  await page.waitForFunction(()=>window.ATLAS_REVIEW);
  for(const id of ['SITE_OPEN_INN','SET01_BLOCK03','OPEN_WAGON_BAY_B','SET04_BLOCK06','SET12_BLOCK01','SET12_BLOCK05','D12']){
   await page.evaluate(id=>ATLAS_REVIEW.select(id,false),id);
   await page.locator('[data-tab="layout"]').click();
   check((await page.locator('#detail').innerText()).includes('Installed terrain fitting'),id+' survey panel');
   check(await page.evaluate(id=>{const r=ATLAS_REVIEW.data.records.find(v=>v.id===id),p=r.local.terrain_fit.survey_xyz;return r.x===p[0]&&r.z===p[2]},id),id+' map uses fitted position');
  }
  check(await page.evaluate(()=>ATLAS_REVIEW.data.records.filter(r=>r.kind==='terrain_route').length===109),'All terrain connections on atlas');
  check(await page.evaluate(()=>ATLAS_REVIEW.data.records.filter(r=>r.local.terrain_fit?.status==='consolidated_source').every(r=>r.map_unplaced)),'Consolidated patches have no duplicate physical markers');
  await page.evaluate(()=>ATLAS_REVIEW.select('SITE_OPEN_INN',false));
  await page.locator('[data-tab="layout"]').click();
  await page.screenshot({path:path.join(root,'production/terrain-fit/atlas-inn.png'),fullPage:false});
  check(errors.length===0,'No browser script errors');
  fs.writeFileSync(path.join(root,'production/terrain-fit/browser-review.json'),JSON.stringify({passed:checks.length,checks,errors,evidence:'Documentation browser checks only'},null,2));
  console.log(JSON.stringify({passed:checks.length,errors}));
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
