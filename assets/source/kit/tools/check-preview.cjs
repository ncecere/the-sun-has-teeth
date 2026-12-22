// Run with Node. A minimal output sink lets combat tests run without a browser.
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict');
const ctx=vm.createContext({document:{getElementById(){return {}}},assert,console});
vm.runInContext(fs.readFileSync(path.join(__dirname,'../preview/fight.js'),'utf8'),ctx);
vm.runInContext(`
choose(1);feed(0);assert.equal(s.stolen,-1);
choose(0);feed(0);assert.equal(s.stolen,0);assert.equal(s.energy,3);
choose(0);feed(1);assert.equal(s.stolen,0);
end();assert.equal(s.hp,72);assert.equal(s.armor,4);recall();assert.equal(s.foe,34);recall();assert.equal(s.foe,34);
start();play(3);assert.equal(s.surge,2);play(3);assert.equal(s.foe,20);assert.equal(s.energy,0);assert.equal(s.surge,0);
start();s.hunger=2;guard(10);choose(0);feed(0);assert.equal(s.hp,67);assert.equal(s.hunger,0);
start(true);s.foe=63;end();assert.equal(s.phase,2);assert.equal(s.tiles[0].v,12);
start();while(!s.done)end();assert.equal(s.hp,0);
for(const boss of [false,true]){
 start(boss);
 while(!s.done&&s.turn<36){
  recall();
  const t=s.tiles.map((o,i)=>[o,i]).filter(([o])=>o.type==='F'&&!o.lock).sort((a,b)=>b[0].v-a[0].v)[0];
  const idx=s.hand.findIndex(c=>c===0||c===2);
  if(t&&idx>=0&&s.foe>14){choose(idx);feed(t[1]);}
  for(const id of [2,4,5,0,0,1,3,5,0,1])play(s.hand.indexOf(id));
  end();
 }
 console.log({boss,turn:s.turn,hp:s.hp,enemy:s.foe});assert.equal(s.foe,0);
}
`,ctx);
console.log('Preview rules passed');
