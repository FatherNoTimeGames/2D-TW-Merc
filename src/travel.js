function route(s,id){
  const queue=[[s.pos]],seen=new Set([s.pos])
  for(const path of queue){
    const here=path[path.length-1]
    if(here===id)return path.slice(1)
    for(const t of adjacent(s,s.map[here])){
      if(!seen.has(t.i)){
        seen.add(t.i)
        queue.push([...path,t.i])
      }
    }
  }
}
function refresh(s){
  const job=s.contract
  if(!job)return
  const {k,enemy,defend,id}=job
  const edge=fronts(s,k).filter(({a,b})=>b.k===enemy&&(defend?a:b).i===id)
    .sort((x,y)=>defend?y.b.g-x.b.g:y.a.g-x.a.g)[0]
  if(!edge){
    s.cash[k]+=job.pay
    s.contract=null
    const msg='Released from '+job.verb+' '+s.map[id].name+' because the border or war changed. No penalty.'
    s.report+=' '+msg
    note(s,msg)
    return
  }
  const {a,b}=edge
  job.from=a.i
  job.foe=b.i
  job.battle=forces(s,a,b,defend)
}
function forces(s,a,b,defend){
  return {units:s.units,land:(defend?a:b).land,enemy:20+(defend?b.g:defense(b)),support:Math.floor((defend?defense(a):a.g)/2)}
}
function reserve(s,job){
  if(s.contract||!eligible(s,job))return
  s.contract=job
  s.cash[job.k]-=job.pay
  note(s,crowns[job.k]+' set aside '+job.pay+' gold for '+job.verb+' '+s.map[job.id].name+'.')
}
function release(s){
  const j=s.contract
  s.cash[j.k]+=j.pay
  note(s,'Released '+j.verb+' '+s.map[j.id].name+'.')
  s.contract=null
}
// A positive score means the employer will commit funds before arrival.
function terms(s,j){
  const urgent=j.defend||j.verb==='Reclaim'
  const danger=s.map[j.foe].g>=s.map[j.from].g
  const solvent=s.cash[j.k]-j.pay>=35
  const policy=[1,0,-1][j.k]
  const score=policy+Number(urgent)+Number(danger)+Number(solvent)+s.rep[j.k]
  return {allow:score>=2,why:[['Flexible','Pragmatic','Strict'][j.k],urgent?'urgent':'routine',danger?'high threat':'low threat',solvent?'funded':'tight funds','rep '+s.rep[j.k]].join(' · ')}
}
const eligible=(s,j)=>terms(s,j).allow
