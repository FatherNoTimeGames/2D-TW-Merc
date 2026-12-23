function atlas(){
  const path=route(s,focusId)
  el('atlas').innerHTML='<canvas width="360" height="210"></canvas>'+s.map.map(t=>
    '<button class="pin '+(focusId===t.i?'selected':'')+'" style="left:'+t.x/7.2+'%;top:'+t.y/4.2+'%" onclick="selectPlace('+t.i+')">'+
    (t.i===s.pos?'<strong>⚑</strong> ':'')+t.name+'<span style="color:'+colors[t.k]+'">'+crowns[t.k][0]+' · '+t.g+'</span></button>').join('')
  const c=document.querySelector('canvas').getContext('2d')
  const img=c.createImageData(360,210)
  const cells=[]
  for(let y=0;y<210;y++)for(let x=0;x<360;x++){
    const i=y*360+x
    const col=Math.max(0,Math.min(4,Math.floor((x+5*Math.sin(y*.12+s.seed)+2*Math.sin(y*.41))/72)))
    const row=Math.max(0,Math.min(2,Math.floor((y+4*Math.sin(x*.09+s.seed)+2*Math.sin(x*.33))/70)))
    const id=col+row*5,t=s.map[id]
    cells[i]=id
    const edge=(x&&cells[i-1]!==id)||(y&&cells[i-360]!==id)
    const shade=(id===focusId?.68:.48)+((x*13^y*73)%17)/270
    const rgb=colors[t.k].slice(1).match(/../g).map(v=>parseInt(v,16)*shade)
    img.data.set(edge?[15,30,33,255]:[...rgb,255],i*4)
  }
  c.putImageData(img,0,0)
  const sprites=[
    ['00100100','10100101','01100110','00111100','00100100'],
    ['00100010','01110111','00100010','01110111','11111111','00100010'],
    ['10100101','11111111','01111110','01100110','01100110']]
  for(const t of s.map){
    c.fillStyle=colors[t.k]
    sprites[t.land].forEach((line,y)=>[...line].forEach((v,x)=>{
      if(v==='1')c.fillRect((t.i%5)*72+28+x*2,Math.floor(t.i/5)*70+5+y*2,2,2)
    }))
  }
  c.strokeStyle='#ffdf91'
  c.lineWidth=1.6
  c.setLineDash([3,3])
  c.beginPath()
  for(const i of [s.pos,...path])c.lineTo(s.map[i].x/2,s.map[i].y/2)
  c.stroke()
  const t=s.map[focusId]
  el('place').innerHTML='<div class="row"><div><h3>'+t.name+' · '+terrain[t.land]+'</h3><small>'+crowns[t.k]+' · '+t.g+' troops · +'+income(t)+' gold/turn · favors '+types[t.land]+'</small></div>'+
    (path.length?'<button class="primary" onclick="act('+path[0]+')">March to '+s.map[path[0]].name+' · 1 turn</button>':'<b>⚑ Camp here</b>')+'</div>'
}
