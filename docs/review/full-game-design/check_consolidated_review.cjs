const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
const {chromium}=require('%USERPROFILE%/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const root=__dirname, checks=[],errors=[];
function check(ok,label){if(!ok)throw Error(label);checks.push(label)}
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe'});
 try{
 const page=await browser.newPage({viewport:{width:1500,height:1000}});page.on('pageerror',e=>errors.push(e.message));
 const go=async n=>page.goto(pathToFileURL(path.join(root,n)).href);
 await go('Design-Review.html');
 const options=await page.locator('#catalog option').evaluateAll(es=>es.map(e=>e.value));
 for(const name of options){await page.selectOption('#catalog',name);check(await page.locator('#rows details').count()>0,'catalog renders '+name)}
 await page.selectOption('#catalog','recipes');await page.fill('#search','REC_EQ_01_LONGSWORD');await page.locator('#rows details').first().click();
 check((await page.locator('#rows').innerText()).includes('MAT_01_BLADE'),'forged weapon shows actual new components');
 await page.fill('#search','<script>no such item</script>');check(await page.locator('#rows details').count()===0,'search handles markup as text');
 await go('Skill-Book.html');
 const classes=JSON.parse(fs.readFileSync(path.join(root,'data/classes.json')));
 for(const c of classes){await page.selectOption('#classSelect',c.id);check(await page.locator('#content>details').count()===100,c.name+' 100 level rows');await page.getByRole('button',{name:'Abilities and spells',exact:true}).click();check(await page.locator('#content>details').count()===24,c.name+' all techniques');await page.getByRole('button',{name:'All levels',exact:true}).click()}
 const skills=JSON.parse(fs.readFileSync(path.join(root,'data/skills.json')));
 for(let i=0;i<skills.length;i++){await page.locator('#tiles button').nth(i+1).click();check(await page.locator('#content>details').count()===100,skills[i].name+' 100 levels');await page.getByRole('button',{name:'Crafting list',exact:true}).click();check((await page.locator('#content').innerText()).length>60,skills[i].name+' production or field-action explanation');await page.getByRole('button',{name:'All levels',exact:true}).click()}
 await go('World-Visual-Atlas.html');await page.waitForFunction(()=>window.ATLAS_REVIEW);
 check(await page.evaluate(()=>ATLAS_REVIEW.data.records.filter(r=>r.kind==='dungeon').length===16),'sixteen canonical dungeons on atlas');
 check(await page.locator('#roads-layer > *').count()===0,'legacy straight roads hidden by default');
 for(const id of ['R01','R06','R09','R11','D13','D14','D15','D16']){
  await page.evaluate(id=>ATLAS_REVIEW.select(id,false),id);
  for(const tab of ['look','life','layout','story','refs']){await page.locator(`[data-tab="${tab}"]`).click();check((await page.locator('#detail').innerText()).length>70,id+' '+tab+' panel')}
 }
 const nid=await page.evaluate(()=>ATLAS_REVIEW.data.records.find(r=>r.kind==='resource'&&!r.map_unplaced).id);
 await page.evaluate(id=>ATLAS_REVIEW.select(id,false),nid);await page.locator('[data-tab="story"]').click();check((await page.locator('#detail').innerText()).includes('Exact gathering contract'),'clickable node requirements and source operations');
 await page.evaluate(()=>ATLAS_REVIEW.select('CELL_68_FISHING_1',false));check(await page.evaluate(()=>ATLAS_REVIEW.data.records.find(r=>r.id==='CELL_68_FISHING_1').map_unplaced),'retired fishing marker remains unplaced');
 await page.evaluate(()=>ATLAS_REVIEW.select('R09',false));await page.locator('[data-tab="layout"]').click();
 await page.screenshot({path:path.join(root,'production/design-consolidation/atlas-desktop.png'),fullPage:false});
 await page.setViewportSize({width:390,height:844});await go('Design-Review.html');
 check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'catalog mobile fits viewport');
 await page.screenshot({path:path.join(root,'production/design-consolidation/catalog-mobile.png'),fullPage:false});
 check(errors.length===0,'no browser script errors');
 fs.writeFileSync(path.join(root,'production/design-consolidation/browser-review.json'),JSON.stringify({revision:'2026-10-18-consolidated-v1',passed:checks.length,checks,errors,scope:'Documentation viewers only; no game runtime acceptance'},null,2));
 console.log(JSON.stringify({passed:checks.length,errors}));
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
