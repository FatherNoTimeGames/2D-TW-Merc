const headcount=s=>s.units.reduce((n,u)=>n+u.n,0)
function offers(s){
  const jobs=[]
  for(let k=0;k<3;k++){
    const edges=fronts(s,k)
    for(const defend of [false,true]){
      const rank=({a,b})=>defend?b.g-defense(a)+income(a):a.g-defense(b)+(b.old===k?14:0)+income(b)
      const edge=edges.sort((a,b)=>rank(b)-rank(a))[0]
      if(!edge)continue
      const {a,b}=edge,t=defend?a:b
      const verb=defend?'Hold':b.old===k?'Reclaim':'Take'
      const pay=Math.min(s.cash[k],Math.max(14,(defend?16:22)+b.g+3*s.rep[k]+(verb==='Reclaim'?10:0)))
      if(pay<10)continue
      jobs.push({k,enemy:b.k,defend,verb,pay,id:t.i,from:a.i,foe:b.i,
        battle:forces(s,a,b,defend)})
    }
  }
  return jobs
}
function purchase(s,i,gear){
  const unit=s.units[i],cost=gear?55:12
  if(s.gold<cost||(gear?unit.gear:unit.n>=12))return
  if(gear)unit.gear=true
  else unit.n=Math.min(12,unit.n+3)
  s.gold-=cost
  note(s,(gear?'Equipped ':'Recruited for ')+types[i]+' for '+cost+' gold.')
}
function turn(s,job,destination){
  let report='Stood down. Earned 8 gold on local guard duty.'
  if(job){
    if(job.id!==s.pos || (s.contract && job!==s.contract))return
    if(s.contract){ s.cash[job.k]+=job.pay; s.contract=null }
    const {k,enemy,defend,id,pay,battle,from,foe}=job
    const {won,losses}=resolveBattle(battle,()=>roll(s))
    s.units.forEach((u,i)=>{
      u.n-=losses[i]
      u.xp=u.n?Math.min(5,u.xp+Number(won)):0
    })
    const a=s.map[from],b=s.map[foe]
    if(won){
      s.gold+=pay
      s.cash[k]-=pay
      s.rep[enemy]=Math.max(-5,s.rep[enemy]-1)
      if(defend){
        a.g=Math.min(19,a.g+4)
        b.g=Math.max(2,b.g-6)
      }else capture(s,b,k,8)
    }else if(defend)capture(s,a,enemy,7)
    else a.g=Math.max(2,a.g-5)
    s.rep[k]=Math.max(-5,Math.min(5,s.rep[k]+(won?1:-1)))
    const result=defend?(won?a.name+' reinforced, '+b.name+' weakened.':a.name+' fell to '+crowns[enemy]+'.'):
      (won?b.name+' seized for '+crowns[k]+'.':a.name+' lost 5 garrison.')
    report=(won?'Victory':'Defeat')+' • '+result+' '+(won?'+'+pay:'0')+' gold. Losses '+losses.map((n,i)=>n+' '+types[i]).join(', ')+'.'
  }else if(destination!==undefined){
    if(!adjacent(s,s.map[s.pos]).some(t=>t.i===destination))return
    s.pos=destination
    report="Marched to "+s.map[destination].name+"."
  }else s.gold+=8
  note(s,report)
  advance(s,job?.id)
  s.report=report
  refresh(s)
}
