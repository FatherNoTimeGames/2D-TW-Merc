const crowns = ['Alder','Kest','Vesper']
const colors = ['#83c8bc','#efa18c','#b5a3ef']
const terrain = ['Fields','Forest','Fort']
const types = ['Riders','Bows','Pikes']
const pair = (a,b) => Math.min(a,b)*3+Math.max(a,b)
const pairs = [[0,1],[0,2],[1,2]]
function roll(s){
  s.rng = (Math.imul(s.rng,1664525)+1013904223)>>>0
  return s.rng/4294967296
}
const pick = (s,list) => list[Math.floor(roll(s)*list.length)]
const owned = (s,k) => s.map.filter(t=>t.k===k)
const adjacent = (s,t) => s.map.filter(u=>Math.abs(u.i%5-t.i%5)+Math.abs(Math.floor(u.i/5)-Math.floor(t.i/5))===1)
function note(s,msg){
  s.log.unshift({turn:s.turn,msg})
  s.log.length=Math.min(180,s.log.length)
}
function generate(seed){
  const s={seed,rng:seed>>>0,turn:1,pos:7,log:[],map:[],gold:105,rep:[0,0,0],
    units:types.map(()=>({n:8,xp:0,gear:false})),cash:[100,100,100],war:{1:true,2:false,5:true},age:{1:0,2:0,5:0}}
  const names='Harrow Tarn Briar Flint Redwick Wold Mossgate Cairn Dunlin Ashfell Merrow Harth Rook Westmere Bell'.split(' ')
  const layout=pick(s,[[0,0,1,2,2,0,0,1,2,2,0,1,1,1,2],[0,0,0,1,1,0,0,2,1,1,2,2,2,2,1],[0,0,1,1,1,0,0,1,1,2,0,2,2,2,2]])
  const offset=Math.floor(roll(s)*3)
  for(let i=0;i<15;i++){
    const k=(layout[i]+offset)%3
    s.map.push({i,k,name:names.splice(Math.floor(roll(s)*names.length),1)[0],
      land:Math.floor(roll(s)*3),g:9+Math.floor(roll(s)*10),old:null,
      x:72+144*(i%5)+Math.round(roll(s)*28-14),y:70+140*Math.floor(i/5)+Math.round(roll(s)*26-13)})
  }
  note(s,'Kest is at war with Alder and Vesper. Choose a border to influence, or let the crowns fight.')
  return s
}
const income=t=>[8,6,4][t.land]
const defense=t=>t.g+[0,2,5][t.land]
function fronts(s,k){
  return owned(s,k).flatMap(a=>adjacent(s,a).filter(b=>s.war[pair(k,b.k)]).map(b=>({a,b})))
}
function capture(s,t,k,g){
  const old=t.k
  t.old=old
  t.k=k
  t.g=g
  note(s,crowns[k]+' took '+t.name+' from '+crowns[old]+'.')
  if(!owned(s,old).length) {
    note(s,crowns[old]+' lost its last holding and fell.')
    for(const other of [0,1,2])s.war[pair(old,other)]=false
  }
}
function advance(s,protectedId){
  for(const [a,b] of pairs){
    if(!owned(s,a).length||!owned(s,b).length)continue
    const p=pair(a,b)
    const border=owned(s,a).some(t=>adjacent(s,t).some(u=>u.k===b))
    const tired=Math.min(s.cash[a],s.cash[b])<35
    if(++s.age[p]>=4 && (s.war[p]? !border||roll(s)<(tired?.38:.12):border&&roll(s)<.24)){
      s.war[p]=!s.war[p]
      s.age[p]=0
      note(s,crowns[a]+' and '+crowns[b]+(s.war[p]?' went to war.':' signed a truce.'))
    }
  }
  const busy=new Set([protectedId])
  for(let j=0;j<3;j++){
    const k=(s.turn+j)%3, lands=owned(s,k)
    if(!lands.length)continue
    s.cash[k]=Math.min(260,s.cash[k]+lands.reduce((x,t)=>x+income(t),0))
    const edges=fronts(s,k)
    for(const t of lands.sort((a,b)=>a.g-b.g)){
      const n=Math.min(19-t.g,Math.floor(s.cash[k]/4),edges.some(e=>e.a===t)?2:1)
      t.g+=n
      s.cash[k]-=4*n
    }
    const score=({a,b})=>a.g-defense(b)+income(b)+(b.old===k?4:0)
    const e=edges.filter(({a,b})=>!busy.has(a.i)&&!busy.has(b.i)&&a.g>=10).sort((a,b)=>score(b)-score(a))[0]
    if(!e||roll(s)>.55||s.cash[k]<8)continue
    const {a,b}=e
    busy.add(a.i); busy.add(b.i)
    s.cash[k]-=8
    if(roll(s)<Math.max(.12,Math.min(.8,.38+(a.g-defense(b))*.035))){
      a.g-=8
      capture(s,b,k,6)
    }else{
      a.g-=5
      b.g=Math.max(2,b.g-3)
      note(s,crowns[k]+' failed to take '+b.name+'.')
    }
  }
  s.turn++
}
