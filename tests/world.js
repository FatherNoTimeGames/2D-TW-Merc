let held=0,canceled=0,battles=0,collapsed=0,peace=0
for(let i=0;i<200;i++){
  const s=generate(i*99999)
  assert.deepEqual(s,generate(s.seed))
  for(const t of s.map)assert.equal(route(s,t.i).length,Math.abs(t.i%5-2)+Math.abs(Math.floor(t.i/5)-1))
  for(let t=0;t<80;t++){
    const jobs=offers(s)
    for(const j of jobs){
      assert(s.war[pair(j.k,j.enemy)])
      assert(adjacent(s,s.map[j.from]).includes(s.map[j.foe]))
    }
    if(!s.contract){
      const j=jobs.find(j=>eligible(s,j))
      if(j)reserve(s,j)
    }
    const j=s.contract
    if(j){
      const path=route(s,j.id),price=j.pay
      if(path.length){
        turn(s,null,path[0])
        if(s.contract){held++;assert.equal(s.contract.pay,price)}
        else canceled++
      }else{
        if(!headcount(s))purchase(s,0,false)
        if(headcount(s)){turn(s,j);battles++}
        else turn(s)
      }
    }else turn(s)
    assert(s.cash.every(x=>x>=0))
    assert(s.map.every(t=>t.g>0&&t.g<=19))
    assert(s.units.every(u=>u.n>=0&&u.n<=12))
    if(![0,1,2].some(k=>fronts(s,k).length))peace++
  }
  if(new Set(s.map.map(t=>t.k)).size<3)collapsed++
}
assert(held&&canceled&&battles&&collapsed&&peace)
console.log({held,canceled,battles,collapsed,peace})
const state=generate(53),j=offers(state).find(j=>eligible(state,j))
const funds=state.cash[j.k]
reserve(state,j)
assert.equal(state.cash[j.k],funds-j.pay)
state.war[pair(j.k,j.enemy)]=false
refresh(state)
assert.equal(state.cash[j.k],funds)
assert.equal(state.contract,null)
