const el=id=>document.getElementById(id)
const newSeed=()=>Math.floor(Math.random()*4294967296)
let s=generate(newSeed()),focusId=s.pos,tab=0,jobs=[]
function selectPlace(i){focusId=i;render();showMap()}
function switchTab(i){tab=i;render()}
function act(dest,job){
  turn(s,job,dest)
  if(job||dest===undefined)focusId=s.contract?.id??s.pos
  render()
}
function sign(i){reserve(s,jobs[i]);focusId=s.contract.id;render();showMap()}
function save(){
  try{
    localStorage.setItem('brass1',JSON.stringify(s))
    el('notice').textContent='Saved turn '+s.turn+' in this browser.'
  }catch{el('notice').textContent='Browser storage unavailable. Allow local storage to save.'}
}
function restore(){
  try{
    const data=localStorage.getItem('brass1')
    if(!data){el('notice').textContent='No save yet in this browser.';return}
    if(!confirm('Replace this campaign with your manual save?'))return
    s=JSON.parse(data)
    refresh(s)
    focusId=s.contract?.id??s.pos
    tab=0
    render()
    el('notice').textContent='Loaded turn '+s.turn+'.'
  }catch{el('notice').textContent='Could not read the save in this browser.'}
}
function openNew(){el('number').value=newSeed();el('newgame').showModal()}
function start(){
  if(!el('number').reportValidity())return
  s=generate(Number(el('number').value)>>>0)
  focusId=s.pos
  tab=0
  el('newgame').close()
  render()
}
function card(j,i){
  const t=s.map[j.id],a=s.map[j.from],b=s.map[j.foe]
  const d=route(s,j.id).length
  const info=terms(s,j)
  const atRisk=j.defend?'Win reinforces '+a.name+' and weakens '+b.name+'. Lose the holding on defeat.':
    'Win transfers '+b.name+' to '+crowns[j.k]+'. Defeat costs '+a.name+' 5 troops.'
  const marked=s.contract===j
  const action=!d?'<button class="primary" '+(!headcount(s)?'disabled':'')+' onclick="act(undefined,jobs['+i+'])">Fight · 1 turn</button>':
    !marked&&info.allow?'<button class="primary" onclick="sign('+i+')">Reserve &amp; route</button>':''
  return '<article style="--c:'+colors[j.k]+'"><div class="row"><small style="color:'+colors[j.k]+'">'+crowns[j.k]+' vs '+crowns[j.enemy]+'</small><b>+'+j.pay+' gold</b></div>'+
    '<h3>'+j.verb+' '+t.name+' · '+forecast(j.battle)+'% now</h3>'+
    '<p>'+atRisk+'</p><small style="display:block">'+(marked?'Reserved · price locked':(info.allow?'Reservable':'Sign on arrival')+' · '+info.why)+'</small>'+
    '<div class="row"><button onclick="selectPlace('+j.id+')">'+(d?'Route · '+d+(d===1?' move':' moves'):'Locate camp')+'</button>'+action+
    (marked?'<button onclick="release(s);render()">Release</button>':'')+'</div></article>'
}
function board(){
  if(!jobs.length)return '<h2>'+([0,1,2].filter(k=>owned(s,k).length).length===1?'One crown remains. Start a new campaign.':'No funded border jobs. Wait or refit while the crowns regroup.')+'</h2>'
  return '<p class="muted">'+(s.contract?'One reservation at a time. Release freely. A truce or changed front can cancel the job.':'Select a route, then march one holding per turn. Reserve to lock pay or risk a changing offer.')+' Odds change as troops move.</p>'+jobs.map(card).join('')
}
function company(){
  return '<p class="muted">All regiments deploy. Matching terrain adds 65% base strength, each veteran rank adds 6%, and gear adds 25%. Wiped units lose ranks.</p>'+
  s.units.map((u,i)=>'<article><div class="row"><h3>'+types[i]+' · '+u.n+'/12</h3><b>Rank '+u.xp+'/5</b></div><p>'+terrain[i]+' specialist</p><div class="row"><button '+(s.gold<12||u.n===12?'disabled':'')+' onclick="purchase(s,'+i+',false);render()">Hire '+Math.min(3,12-u.n)+' · 12 gold</button><button '+(s.gold<55||u.gear?'disabled':'')+' onclick="purchase(s,'+i+',true);render()">'+(u.gear?'Equipped':'Equip · 55 gold')+'</button></div></article>').join('')+
  '<p class="muted">Victory earns one rank for survivors, +1 employer reputation and −1 with their enemy. Defeat costs 1 employer reputation. Standing affects pay and reservations.</p>'
}
function render(){
  el('notice').textContent=''
  jobs=s.contract?[s.contract]:offers(s).sort((a,b)=>route(s,a.id).length-route(s,b.id).length)
  el('stats').innerHTML='<b>Turn '+s.turn+'</b> • '+headcount(s)+' troops • <b>'+s.gold+' gold</b>'
  el('seed').textContent='Seed '+s.seed
  el('legend').innerHTML=crowns.map((name,k)=>{
    const lands=owned(s,k)
    return '<div style="--c:'+colors[k]+'"><strong style="color:'+colors[k]+'">'+name+'</strong><small>'+(lands.length?lands.length+' lands · '+lands.reduce((n,t)=>n+t.g,0)+' troops<br>'+s.cash[k]+' gold · Rep '+s.rep[k]:'Fallen')+'</small></div>'
  }).join('')
  el('dip').textContent='At war • '+(pairs.filter(([a,b])=>s.war[pair(a,b)]).map(([a,b])=>crowns[a]+' / '+crowns[b]).join(' · ')||'None')
  el('report').textContent=s.report||s.log[s.log.length-1].msg
  el('tabs').innerHTML=['Contracts','Company','History'].map((name,i)=>'<button class="'+(i===tab?'active':'')+'" onclick="switchTab('+i+')">'+name+'</button>').join('')
  el('body').innerHTML=tab===0?board():tab===1?company():'<div id="history">'+s.log.map(e=>'<p><b>T'+e.turn+'</b> '+e.msg+'</p>').join('')+'</div>'
  atlas()
}
render()
function showMap(){
  el('place').scrollIntoView({block:'nearest'})
  el('scroll').scrollLeft=s.map[focusId].x/720*el('atlas').offsetWidth-el('scroll').offsetWidth/2
}
