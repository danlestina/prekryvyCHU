#!/usr/bin/env node
// Regrese skutečné funkce ze stejné šablony, nikoli její opsané kopie.
const fs=require('fs'),vm=require('vm'),assert=require('assert');
const html=fs.readFileSync('web/index_template.html','utf8');
const first='const selectedOverlapItems=row=>{',last='const overlapItemsForColumn=';
const a=html.indexOf(first),b=html.indexOf(last,a);
assert(a>=0 && b>a,'Funkce vybraných překryvů chybí ve webové šabloně');
const script=html.slice(a,b)+'\nthis.testSelected=selectedOverlapItems;';
const state={colCats:new Set(['EVL'])},r={
  pocet:3,
  prekryvy_detaily:[
    {typ:'CHKO',nazev:'CHKO 1',ha:1,pct:10},
    {typ:'EVL',nazev:'EVL 2',ha:2,pct:20},
    {typ:'PO',nazev:'PO 3',ha:3,pct:30}
  ],
  rp_aopk_detaily:[{typ:'RP_AOPK',nazev:'AOPK ČR – RP B',ha:5,pct:50}]
};
const categories=['CHKO','EVL','PO','RP_AOPK'];
const sandbox={state,catIndex:x=>categories.indexOf(x),csCollator:new Intl.Collator('cs',{sensitivity:'base'})};
vm.createContext(sandbox);vm.runInContext(script,sandbox);
const selected=()=>Array.from(sandbox.testSelected(r), x=>x.nazev);
assert.deepStrictEqual(selected(),['EVL 2']);
state.colCats.clear();assert.deepStrictEqual(selected(),[]);
state.colCats.add('PO');state.colCats.add('RP_AOPK');assert.deepStrictEqual(selected(),['PO 3','AOPK ČR – RP B']);
assert.equal(r.pocet,3,'Celkový počet překryvů CHÚ musí být nezměněn');
assert.equal(r.prekryvy_detaily.length,3,'RP nesmí být přidáno k překryvům CHÚ');
assert(html.includes("base:new Set(basics.map(x=>x[0]).filter(x=>x!=='selected'))"),'Výpis vybraných má být defaultně vypnut');
assert(html.includes("colCats:new Set(targetCategories)"),'RP AOPK má být defaultně vypnuté');
console.log('Web: výpis vybraných, RP AOPK, nezměněné počty a defaulty OK');
