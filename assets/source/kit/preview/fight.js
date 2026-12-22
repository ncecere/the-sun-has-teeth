"use strict";
// Two-encounter offline combat study. No services, persistence or build step.
const $=id=>document.getElementById(id);
const cards=[
 ['Sounding','F',1,0,'Deal 6.'],['Salt Wall','S',1,1,'Gain 5 Guard.'],
 ['Milk Tooth','F',0,2,'Deal 3. If fed this turn, draw 1.'],
 ['Rook Post','T',1,7,'Draw 2.'],['Brace','S',1,1,'Gain 6 Guard and 1 Surge.'],
 ['Riptide','F',2,3,'Spend all Surge. Deal 12 + 3 per Surge.']
];
const suits={F:'Fang',S:'Shell',T:'Star'};
const patterns=[['F8 S4','F5 F6','S6 F9'],['F9 S7','T2 F12','F16 F6!','S12 F9'],['F12 T2','S8 F12','F19 F7!','F7 F10']];
let s;
function start(boss=false){
 s={boss,phase:boss?1:0,seed:218,hand:[],pile:[0,1,2,4,5,0,1,0,3,1],discard:[],hp:72,max:boss?126:38,
 foe:boss?126:38,armor:0,guard:0,turn:0,surge:0,hunger:0,power:0,queued:null,pos:0,done:false};
 $('finish').hidden=true;
 $('beast').src=boss?'../art/07-leviathan.png':'../art/05-tithe-crab.png';
 $('beast').className=boss?'whale':'';
 begin('Feed a Fang, then choose the enemy strike to steal it.');
}
function draw(n){
 for(let i=0;i<n&&s.hand.length<8;i++){
  if(!s.pile.length){
   s.pile=s.discard;s.discard=[];
   for(let j=s.pile.length-1;j>0;j--){
    s.seed=(Math.imul(s.seed,1664525)+1013904223)>>>0;
    const k=Math.floor(s.seed/4294967296*(j+1));
    [s.pile[j],s.pile[k]]=[s.pile[k],s.pile[j]];
   }
  }
  if(!s.pile.length)return;
  s.hand.push(s.pile.shift());
 }
}
function begin(msg){
 s.turn++;s.energy=3;s.guard=0;s.proc=false;s.selected=-1;s.stolen=-1;
 s.ready=s.queued;s.queued=null;
 if(s.phase===1&&s.foe<=63){s.phase=2;s.pos=0;msg+=' • High tide';}
 const p=patterns[s.phase];
 s.tiles=p[s.pos++%p.length].split(' ').map(t=>({type:t[0],v:parseInt(t.slice(1))+(t[0]==='F'?s.power:0),lock:t.endsWith('!')}));
 draw(5);render(msg);
}
function guard(n){s.guard+=n;if(!s.proc&&s.guard>=5){s.proc=true;s.surge=Math.min(4,s.surge+1);}}
function hit(n){s.foe=Math.max(0,s.foe-Math.max(0,n-s.armor));s.armor=Math.max(0,s.armor-n);}
function play(i){
 if(s.done||!cards[s.hand[i]])return;
 const id=s.hand[i],c=cards[id];
 if(s.energy<c[2])return;
 s.selected=-1;s.energy-=c[2];s.hand.splice(i,1);
 const damage=12+3*s.surge;
 switch(id){
 case 0:hit(6);break;
 case 1:guard(5);break;
 case 2:hit(3);if(s.stolen>=0)draw(1);break;
 case 3:draw(2);break;
 case 4:guard(6);s.surge=Math.min(4,s.surge+1);break;
 case 5:hit(damage);s.surge=0;break;
 }
 s.discard.push(id);render(c[0]+(id===5?' • '+damage+' damage':' played'));
}
function memory(t){return t.type==='F'?'Deal '+Math.min(14,t.v):t.type==='S'?'Gain '+Math.min(12,t.v)+' Guard':'Draw 1 and gain 1 Spark';}
function recall(){
 if(s.done||!s.ready)return;
 const t=s.ready;s.ready=null;s.selected=-1;
 if(t.type==='F')hit(Math.min(14,t.v));
 if(t.type==='S')guard(Math.min(12,t.v));
 if(t.type==='T'){draw(1);s.energy++;}
 render('Memory • '+memory(t));
}
function legal(i,t){return !s.done&&i>=0&&cards[s.hand[i]]&&s.stolen<0&&s.pile.length+s.hand.length+s.discard.length>4&&t&&!t.lock&&cards[s.hand[i]][1]===t.type;}
function choose(i){
 if(!s.tiles.some(t=>legal(i,t)))return;
 s.selected=s.selected===i?-1:i;
 render(s.selected===-1?'Feed cancelled':'Choose a matching move above'+(s.hunger===2?' • You will lose 5 HP':''));
}
function feed(j){
 const t=s.tiles[j];if(!legal(s.selected,t))return;
 s.hand.splice(s.selected,1);s.selected=-1;s.queued=t;s.stolen=j;
 if(++s.hunger===3){s.hp=Math.max(0,s.hp-5);s.hunger=0;}
 render('Stolen • '+memory(t)+' next turn');
}
function end(){
 if(s.done)return;
 s.armor=0;const before=s.hp;
 s.tiles.forEach((t,j)=>{
  if(s.stolen===j||!s.hp)return;
  if(t.type==='F'){s.hp=Math.max(0,s.hp-Math.max(0,t.v-s.guard));s.guard=Math.max(0,s.guard-t.v);}
  if(t.type==='S')s.armor+=t.v;
  if(t.type==='T')s.power+=t.v;
 });
 s.discard.push(...s.hand);s.hand=[];
 if(!s.hp)return render('Drowned');
 begin((before-s.hp)+' HP lost'+(s.queued?' • Your stolen move is ready on the left':''));
}
function panel(name,h,m,g,line){
 return '<h2>'+name+'</h2><div class="row">'+h+' / '+m+' HP <b>'+g+' Guard</b></div><div class="bar"><i style="width:'+100*h/m+'%"></i></div><small>'+line+'</small>';
}
function button(label,fn,enabled=true,cls=''){
 return '<button class="'+cls+'" onclick="'+fn+'" '+(enabled?'':'disabled')+'>'+label+'</button>';
}
function render(msg){
 $('log').textContent=msg;
 $('player').innerHTML=panel('Orrin, the Breakwater',s.hp,72,s.guard,'SURGE  '+s.surge+' / 4   ·   Reach 5 Guard for +1 each turn');
 $('enemy').innerHTML=panel(s.boss?'The City That Swims':'Tithe Crab',s.foe,s.max,s.armor,'SALT ROADS   /   TURN '+s.turn+'   ·   POWER +'+s.power);
 $('middle').innerHTML='<small>ENEMY MOVES</small><div id="intents">'+s.tiles.map((t,j)=>button(suits[t.type]+' · '+({F:'Hit ',S:'Guard ',T:'Power +'})[t.type]+t.v+(t.lock?' locked':''),'feed('+j+')',legal(s.selected,t),j===s.stolen?'gone':'')).join('')+'</div>'+
 (s.selected===-1?'Match a suit to steal one move per turn.':'Steal → '+memory(s.tiles.find(t=>legal(s.selected,t))))+'<br><b>Hunger '+s.hunger+'/3</b> · Third feed costs 5 HP';
 $('stats').innerHTML='<small>SPARK</small><h2>'+s.energy+' / 3</h2>'+(s.ready?button('FREE<br>'+memory(s.ready),'recall()'):'<b>'+(s.queued?'Stolen':'Memory')+'</b><br>'+(s.queued?'Next turn':'Empty'));
 $('controls').innerHTML=button('End turn','end()',true,'primary')+button('Restart','start('+s.boss+')')+button(s.boss?'Try crab':'Try boss','start('+(!s.boss)+')')+'<br>Draw '+s.pile.length+' · Used '+s.discard.length;
 $('hand').innerHTML=s.hand.map((id,i)=>{
 const [name,suit,cost,cell,desc]=cards[id];
 return '<div class="card '+(s.selected===i?'chosen':'')+'"><div class="row"><span>'+cost+'</span>'+name+'</div><div class="pic" style="background-position:'+cell%3*50+'% '+[10,50,90][Math.floor(cell/3)]+'%"></div><div class="desc"><strong>'+suits[suit]+'</strong> · '+desc+'</div><div class="actions">'+button('Play','play('+i+')',cost<=s.energy)+button(s.selected===i?'Back':'Feed','choose('+i+')',s.tiles.some(t=>legal(i,t)),'feed')+'</div></div>';
 }).join('');
 if(!s.foe||!s.hp){
 s.done=true;$('finish').hidden=false;
 $('finish').innerHTML='<section><small>THE SUN HAS TEETH  /  COMBAT STUDY</small><h2>'+(s.hp?'The tide turns.':'The sea takes you.')+'</h2><p>Turn '+s.turn+' · '+s.hp+' HP left</p>'+button('Fight the crab','start()')+button('Fight the leviathan','start(true)')+'</section>';
 }
}
start();
