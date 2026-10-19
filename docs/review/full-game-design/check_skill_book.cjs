const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const crypto=require('node:crypto');
const assert=require('node:assert/strict');
const {chromium}=require('%USERPROFILE%/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const root=__dirname;
const load=n=>JSON.parse(fs.readFileSync(path.join(root,'data',n+'.json'),'utf8'));
const checks=[];
function check(name,value){assert(value,name);checks.push(name)}
async function run(){
  for(const file of ['Skill-Book.html','Design-Review.html','Interface-Review.html','Map-Design-Atlas.html','Production-Board.html','Dragonite-Reference-Review.html']){
    const html=fs.readFileSync(path.join(root,file),'utf8');
    for(const [i,m] of [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].entries())new vm.Script(m[1],{filename:file+'#'+i});
    check(file+' scripts parse',true);
  }
  // Simulate standard recipe paths independently of the path builder.
  const recipes=new Map(load('recipes').map(r=>[r.id,r]));
  for(const p of load('crafting_paths')){
    const stock={...p.raw_inputs};
    for(const step of p.preparation_steps){const r=recipes.get(step.recipe);for(const [id,n] of Object.entries(r.inputs)){check(p.id+' input '+id,(stock[id]||0)>=n*step.batches);stock[id]-=n*step.batches}stock[r.output]=(stock[r.output]||0)+r.count*step.batches}
    check(p.id+' produces stated batch',(stock[p.output]||0)>=p.output_count);
  }
  const browser=await chromium.launch({headless:true,executablePath:'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'});
  const errors=[];
  try{
    const page=await browser.newPage({viewport:{width:1440,height:1000}});
    page.on('pageerror',e=>errors.push(e.message));
    await page.goto('file:///'+root.replaceAll('\\','/')+'/Skill-Book.html');
    check('eighteen panel tiles',await page.locator('#tiles button').count()===18);
    for(const c of load('classes')){
      await page.selectOption('#classSelect',c.id);
      check(c.name+' hundred levels',await page.locator('#content>details').count()===100);
      await page.getByRole('button',{name:'Abilities and spells',exact:true}).click();
      check(c.name+' twenty-four abilities',await page.locator('#content>details').count()===24);
      if(c.id==='CL01'){
        await page.locator('#content>details>summary').first().click();
        await page.waitForFunction(()=>document.querySelector('#content').innerText.includes('selected_hostile'));
        check('ability targeting policy visible',(await page.locator('#content').innerText()).includes('selected_hostile'));
      }
      await page.getByRole('button',{name:'Buffs and auras',exact:true}).click();
      check(c.name+' support visible',(await page.locator('#content').innerText()).includes('aura'));
      await page.getByRole('button',{name:'Combos and triggers',exact:true}).click();
      check(c.name+' three explicit interaction tests',await page.locator('#content>.card').count()===3);
      await page.getByRole('button',{name:'Gear and recipes',exact:true}).click();
      check(c.name+' gear visible',await page.locator('#content .card').count()>0);
    }
    for(const s of load('skills')){
      await page.locator('#tiles button').filter({hasText:s.name}).first().click();
      check(s.name+' hundred levels',await page.locator('#content>details').count()===100);
      await page.getByRole('button',{name:'Actions and tools',exact:true}).click();
      check(s.name+' three field techniques',await page.locator('#content>.card').count()===4);
      await page.getByRole('button',{name:'Crafting list',exact:true}).click();
      const expected=load('recipes').filter(r=>r.skill===s.id).length;
      check(s.name+' complete recipe list',await page.locator('#content>details').count()===expected);
    }
    await page.selectOption('#classSelect','CL01');
    await page.locator('#tiles button').filter({hasText:'Crafting'}).first().click();
    await page.getByRole('button',{name:'Crafting list',exact:true}).click();
    await page.locator('#level').fill('9');
    await page.locator('#search').fill('workbench');
    check('first workbench recipe found',await page.locator('#content>details').count()===1);
    await page.locator('#content>details>summary').click();
    await page.locator('#content').getByRole('heading',{name:'Recipe inputs',exact:true}).waitFor();
    const recipe=await page.locator('#content').innerText();
    check('workbench native ingredients readable',recipe.includes('Thaelun')&&recipe.includes('Veyrite Stock')&&recipe.includes('Teral Assembly Kit'));
    check('workbench first public access readable',recipe.includes('family bench')&&recipe.includes('public bench'));
    await page.locator('#content button').filter({hasText:'Thaelun'}).first().click();
    check('ingredient dialog opens',await page.locator('#detail').evaluate(d=>d.open));
    await page.locator('#closeDetail').click();
    await page.setViewportSize({width:390,height:844});
    check('mobile no horizontal overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await page.screenshot({path:path.join(root,'references','skill-book-mobile-review.png'),fullPage:true});
    await page.setViewportSize({width:1440,height:1000});
    await page.screenshot({path:path.join(root,'references','skill-book-desktop-review.png'),fullPage:true});
    await page.goto('file:///'+root.replaceAll('\\','/')+'/Design-Review.html');
    await page.getByRole('button',{name:'Skills and classes',exact:true}).click();
    await page.locator('.skill').filter({hasText:'Mining'}).click();
    const frame=page.frameLocator('#skillDetail iframe');
    await frame.locator('#entryTitle').waitFor();
    check('main review tile opens detailed book',await frame.locator('#entryTitle').innerText()==='Mining');
    const uiStart=checks.length;
    await page.goto('file:///'+root.replaceAll('\\','/')+'/Interface-Review.html');
    check('all interface screens visible',await page.locator('#list button').count()===load('ui_screens').length);
    for(const s of load('ui_screens')){
      await page.locator('#list').getByRole('button',{name:s.name,exact:true}).click();
      check(s.id+' controls and recovery rendered',(await page.locator('#detail').innerText()).includes(s.recovery));
    }
    await page.getByRole('button',{name:'Data models',exact:true}).click();
    check('all typed data models visible',await page.locator('#list button').count()===load('ui_models').length);
    for(const m of load('ui_models')){
      await page.locator('#list button').getByText(m.name,{exact:true}).click();
      check(m.id+' all typed fields visible',await page.locator('#detail table tr').count()===m.fields.length+1);
    }
    for(const [label,set] of [['Field types','ui_value_types'],['Action fields','ui_command_payloads']]){
      await page.getByRole('button',{name:label,exact:true}).click();
      for(const r of load(set)){
        await page.locator('#list').getByRole('button',{name:r.name||r.id,exact:true}).click();
        check(r.id+' typed fields rendered',await page.locator('#detail table tr').count()===r.fields.length+1);
      }
    }
    await page.getByRole('button',{name:'Screens',exact:true}).click();
    await page.locator('#list button').getByText('Buffs auras and combo windows',{exact:true}).click();
    await page.locator('#detail button').getByText('Data: Visible single-use combo opportunity',{exact:true}).click();
    check('screen links to correct typed combo model',(await page.locator('#detail').innerText()).includes('trigger_event_id'));
    await page.getByRole('button',{name:'Feature routes',exact:true}).click();
    check('all source feature routes visible',await page.locator('#list button').count()===129);
    await page.locator('#search').fill('nonexistent-exact-marker-12345');
    check('empty search explains recovery',(await page.locator('#detail').innerText()).includes('No matching records'));
    await page.locator('#search').fill('');
    await page.getByRole('button',{name:'Acceptance cases',exact:true}).click();
    check('all documented acceptance cases visible',await page.locator('#list button').count()===load('ui_acceptance_cases').length);
    await page.getByRole('button',{name:'Screens',exact:true}).click();
    await page.locator('#list button').getByText('Adventure HUD',{exact:true}).click();
    await page.setViewportSize({width:390,height:844});
    check('interface phone layout has no horizontal overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await page.screenshot({path:path.join(root,'references','interface-mobile-review.png'),fullPage:true});
    await page.setViewportSize({width:1440,height:1000});
    await page.screenshot({path:path.join(root,'references','interface-desktop-review.png'),fullPage:true});
    const interfaceResult={status:'passed',checks:checks.length-uiStart,interface_sha256:crypto.createHash('sha256').update(fs.readFileSync(path.join(root,'Interface-Review.html'))).digest('hex'),errors,scope:'Documentation explorer navigation, record visibility, search and responsive layout. Gameplay acceptance cases are specified, not executed.'};
    fs.writeFileSync(path.join(root,'INTERFACE-QA.json'),JSON.stringify(interfaceResult,null,2));
    const mapStart=checks.length;
    await page.goto('file:///'+path.join(root,'Map-Design-Atlas.html').replaceAll('\\','/'));
    const townSelect=page.locator('select').filter({has:page.locator('option[value="SET12"]')});
    check('atlas exposes all twelve revised settlements',await townSelect.locator('option').count()===13);
    await townSelect.selectOption('SET12');
    check('northern city candidate plan appears',(await page.locator('#detail').innerText()).includes('Neravel') && await page.locator('#detail svg rect').count()===8);
    await townSelect.selectOption('SET04');
    check('southern city candidate plan appears',(await page.locator('#detail').innerText()).includes('Stillwater') && await page.locator('#detail svg rect').count()===9);
    await townSelect.selectOption('SET08');
    check('Dragonite ridge settlement uses new mountain anchor',(await page.locator('#detail').innerText()).includes('P17') && await page.locator('#detail svg rect').count()===7);
    check('atlas current map image loads',await page.locator('#map img').evaluate(n=>n.complete&&n.naturalWidth===1800));
    await page.goto('file:///'+path.join(root,'Production-Board.html').replaceAll('\\','/'));
    check('all twelve future jobs render',await page.locator('#content article').count()===12);
    await page.getByRole('button',{name:'Asset requirements',exact:true}).click();
    await page.locator('#search').fill('Neravel underwater architecture');
    check('asset register search finds northern city kit',await page.locator('#content article').count()===1);
    check('asset row does not invent delivered files',(await page.locator('#content').innerText()).includes('Not assigned / not supplied'));
    await page.getByRole('button',{name:'Gap ledger',exact:true}).click();
    check('twelve gap dispositions visible',await page.locator('#content article').count()===12);
    await page.getByRole('button',{name:'Build gates',exact:true}).click();
    check('four separate build gates visible',await page.locator('#content article').count()===4);
    await page.setViewportSize({width:390,height:844});
    check('production board mobile does not overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    const mapResult={status:'passed',checks:checks.length-mapStart,errors,scope:'Atlas settlement selection and production documentation board only; no game execution.',files:Object.fromEntries(['Map-Design-Atlas.html','Production-Board.html'].map(f=>[f,crypto.createHash('sha256').update(fs.readFileSync(path.join(root,f))).digest('hex')]))};
    fs.writeFileSync(path.join(root,'MAP-WORKFLOW-QA.json'),JSON.stringify(mapResult,null,2));
    await page.goto('file:///'+path.join(root,'Dragonite-Reference-Review.html').replaceAll('\\','/'),{waitUntil:'domcontentloaded'});
    check('three architecture preview cards rendered',await page.locator('#images article').count()===3);
    check('ten evidence-labeled reference sources rendered',await page.locator('#sources article').count()===10);
    check('architecture brief and production journal linked',await page.locator('header a').count()===2);
    check('reference viewer mobile does not overflow',await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await page.locator('#images img').evaluateAll(images=>images.forEach(im=>im.loading='eager'));
    await page.waitForFunction(()=>Array.from(document.querySelectorAll('#images img')).every(im=>im.complete),{},{timeout:15000}).catch(()=>{});
    const referenceImages=await page.locator('#images article').evaluateAll(rows=>rows.map(r=>({title:r.querySelector('h2').textContent,preview_loaded:!!r.querySelector('img')?.naturalWidth,fallback_shown:r.textContent.includes('Preview unavailable'),source_links:r.querySelectorAll('a').length})));
    check('every preview has image and source fallback links',referenceImages.every(r=>r.source_links===2));
    fs.writeFileSync(path.join(root,'REFERENCE-PREVIEW-QA.json'),JSON.stringify({status:'viewer checks passed',images:referenceImages,viewer_sha256:crypto.createHash('sha256').update(fs.readFileSync(path.join(root,'Dragonite-Reference-Review.html'))).digest('hex'),scope:'Reference viewer DOM and current remote preview availability. Images remain remote and may be unavailable offline.'},null,2));
    check('no browser script errors',errors.length===0);
    const result={status:'passed',checks:checks.length,desktop:[1440,1000],mobile:[390,844],browser:'Headless Microsoft Edge via Playwright',skill_book_sha256:crypto.createHash('sha256').update(fs.readFileSync(path.join(root,'Skill-Book.html'))).digest('hex'),errors,scope:'Design HTML interactions and recipe-path accounting only; not game testing.'};
    fs.writeFileSync(path.join(root,'SKILL-BOOK-QA.json'),JSON.stringify(result,null,2));
    console.log(JSON.stringify(result));
  }finally{await browser.close()}
}
run().catch(e=>{fs.writeFileSync(path.join(root,'SKILL-BOOK-QA.json'),JSON.stringify({status:'failed',error:e.stack,checks_completed:checks.length},null,2));console.error(e.stack);process.exitCode=1});
