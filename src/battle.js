// Pure resolver. No treasury, map or faction references.
function forecast({units,land,enemy,support}){
  const power=units.reduce((v,u,i)=>v+u.n*(1+(land===i?.65:0)+u.xp*.06+(u.gear?.25:0)),0)
  return Math.round(Math.max(10,Math.min(95,50+(power+support-enemy)*3)))
}
function resolveBattle(input,random){
  const won=random()*100<forecast(input)
  const losses=input.units.map((u,i)=>Math.min(u.n,Math.floor(random()*(won?2.2:3.7)*(i===input.land?.65:1))))
  return {won,losses}
}
