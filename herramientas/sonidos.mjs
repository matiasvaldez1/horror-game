// Run with node herramientas/sonidos.mjs. All music and foley are synthesized here.
// 16-bit little-endian PCM. No external samples, packages, or network required.
import { writeFileSync, mkdirSync, readFileSync, existsSync } from 'node:fs'
const dir = new URL('../juego/sonidos/',import.meta.url)
mkdirSync(dir,{recursive:true})
let seed = 3170330
const rng = () => ((seed = Math.imul(1664525,seed) + 1013904223 >>> 0) / 4294967296)
const rate = 22050, tau = Math.PI*2, len = t => Math.round(rate*t)
const mix = (a,b,t) => a+(b-a)*t
let out
function start(seconds) { out = new Float64Array(len(seconds)) }
function add(at,duration,gain,fn,attack=.003,tail=.03){
  const start=len(at), n=len(duration), a=Math.max(1,len(attack)), b=Math.max(1,len(tail))
  for(let i=0; i<n; i++){
    const idx = i+start
    if(idx < out.length && idx >= 0)
      out[idx] += fn(i/rate, i/n)*gain*Math.min(1,i/a,(n-1-i)/b)
  }
}
function tone(at,duration,gain,f,end=f,decay=0,attack=.003,tail=.03){
  add(at,duration,gain,(t,u)=>Math.sin(tau*t*mix(f,end,u/2))*Math.exp(-t*decay),attack,tail)
}
function noise(at,duration,gain,freq,q=1,decay=0,attack=.003,tail=.03) {
  // Resonant bandpass driven by white noise.
  const w=tau*freq/rate, alpha=Math.sin(w)/(2*q)
  const b=alpha/(1+alpha), a=2*Math.cos(w)/(1+alpha), c=(alpha-1)/(1+alpha)
  let x1=0,x2=0,y1=0,y2=0
  add(at,duration,gain,(t)=>{
    const x=rng()*2-1
    const y=b*(x-x2)+a*y1+c*y2
    x2=x1; x1=x; y2=y1; y1=y
    return y*Math.exp(-t*decay)
  },attack,tail)
}
function impulse(at,base,metal=0,amp=1){
  noise(at,.084,.85*amp,1530,1,51,.001)
  noise(at,.135,.7*amp,378,.8,35,.001)
  tone(at,.17,.22*amp,base,base*.63,26,.001)
  if(metal) [1.37,2.07,3.74,5.12].forEach((r,i)=>{
    const f=base*r
    tone(at,.5,amp*metal/(i+2),f,f*.99,10+i*6,.001)
  })
}
// Las capas de tensión y los golpes de música de antes: los reemplazó la música de la 4.0
// (herramientas/musica.mjs, juego/musica.gd). Sus pasos quedan donde estaban para no mover la semilla
// de los sonidos que se sintetizan después; lo único que cambia es que ya no se escriben.
const RETIRADOS=new Set(['tension_drone','tension_pulso','tension_cuerdas','golpe_tension','latido_rapido'])
function save(name,peak=.74,blend=0){
  if(RETIRADOS.has(name)) return
  // Crossfade the first samples into the tail for seamless room loops.
  const fade=len(blend), n=out.length-fade
  for(let i=0;i<fade;i++) out[i+n]=out[i+n]*Math.cos(i/fade*Math.PI/2)+out[i]*Math.sin(i/fade*Math.PI/2)
  const pcm = out.subarray(fade)
  let max=0,avg=0
  for(const s of pcm){max=Math.max(max,Math.abs(s)); avg+=s*s}
  if(!max || !isFinite(avg)) throw Error(name)
  const file=Buffer.alloc(44+n*2)
  file.write('RIFF');file.writeUInt32LE(36+n*2,4);file.write('WAVEfmt ',8)
  file.writeUInt32LE(16,16);file.writeUInt16LE(1,20);file.writeUInt16LE(1,22)
  file.writeUInt32LE(rate,24);file.writeUInt32LE(rate*2,28);file.writeUInt16LE(2,32)
  file.writeUInt16LE(16,34);file.write('data',36);file.writeUInt32LE(n*2,40)
  for(let i=0;i<n;i++) file.writeInt16LE(Math.round(32767*peak*pcm[i]/max),44+i*2)
  console.log(name, (n/rate).toFixed(2)+'s', (20*Math.log10(Math.sqrt(avg/n)*peak/max)).toFixed(1)+'dB RMS')
  const target=new URL(name+'.wav',dir)
  if (!existsSync(target) || !readFileSync(target).equals(file)) writeFileSync(target,file)
}
// Rain on concrete and muffled through panes have different bandwidths.
for(const interior of [false,true]){
  const d=14.5
  start(d)
  noise(0,d,.9,interior?275:540,.6)
  noise(0,d,interior?.21:.37,interior?690:1980,.48)
  noise(0,d,interior?.026:.092,5310,.65)
  for(let i=0;i<2800;i++){
    let t=rng()*d, f=interior?420+rng()*820:970+rng()*4120
    noise(t,.08,.04+rng()*.42,f,2+rng()*4,59,.001)
  }
  for(let i=0;i<d;i+=1+rng()*2)noise(i,3,.33,135,.81,0,1.3,1.5)
  save(interior?'ventana':'lluvia',.73,.5)
}
start(9.4)
for(let t=.1;t<9.25;t+=.23+rng()*1.8){
  noise(t,.115,.33,2120,.7,64,.001)
  tone(t,.065,.093,610+rng()*100,1100,72,.0006)
  tone(t,.18,.026,375,358,19)
}
save('gotera',.62,.4)
start(7.5)
for(let [f,a] of [[50,.04],[100,.07],[152,.016],[200,.018],[300,.01]])
  add(0,7.5,a,t=>Math.sin(tau*f*t+.13*Math.sin(tau*4*t))*(1+.15*Math.sin(tau*.57*t)))
noise(0,7.5,.3,124,1.3);noise(0,7.5,.09,415,1)
save('heladera',.56,.5)
start(6.5)
for(let [f,a] of [[100,.08],[200,.18],[300,.07],[600,.016],[1200,.008]])
  add(0,6.5,a,t=>Math.sin(tau*f*t)*(1+.09*Math.sin(tau*3*t)))
noise(0,6.5,.16,780,1.1)
save('tubos',.42,.5)
// El camión es un motor en bucle sin distancia: la pone el AudioStreamPlayer3D de audio.gd.
// La semilla queda como estaba antes para que no cambie ningún sonido de abajo.
const semilla_camion=seed
start(6.5)
let phase=0
add(0,6.5,.4,t=>{
  phase+=tau*(50+1.2*Math.sin(tau*.31*t))/rate
  return (Math.sin(phase)+.48*Math.sin(phase*2)+.32*Math.sin(phase*3)+.11*Math.sin(phase*5))*(1+.08*Math.sin(tau*2.3*t))
},.003,.003)
noise(0,6.5,.42,123,.62,0,.003,.003)
noise(0,6.5,.16,1070,.6,0,.003,.003)
noise(0,6.5,.06,1885,.54,0,.003,.003)
save('camion',.74,.5)
seed=semilla_camion
for(let i=len(9.2)+len(6.3)+len(2.55);i>0;i--) rng()
for(let i=0;i<4;i++)for(let inside of [true,false]){
  start(.43)
  let base=112+rng()*26
  tone(.023,.11,.12,base,58,28)
  noise(.016,.17,.55,154+rng()*44,.69,25,.009)
  noise(.015,.11,.19,1020,1.6,35,.002)
  noise(.103,.20,.4,306+rng()*100,.71,23,.021)
  noise(.125,.16,.072,1770,1,20,.01)
  if(!inside){
    for(let k=0;k<37;k++)noise(.013+.25*rng(),.045,.08+rng()*.25,800+rng()*4700,1+rng()*4,89,.0008)
    noise(.12,.25,.085,2200,.9,10,.041)
  }
  save((inside?'baldosa':'piedra')+i,.64)
}
// Doors
start(1.4)
impulse(.02,263,.065,.8);impulse(.12,215,.07,.5)
for(let i=0;i<2;i++)for(let [f,v] of [[1425,.09],[2090,.042],[2830,.018]])tone(.148+.12*i,1,.84*v,f,f,4,.002)
noise(.19,.53,.09,460,1.2,0,.16,.16);save('vidrio')
start(.9)
impulse(.02,147,.21);impulse(.15,220,.14,.65)
noise(.11,.47,.14,207,1,0,.15,.15)
tone(.24,.3,.025,426,522,0,.06,.1);impulse(.64,110,.35,.66)
save('chapa')
start(.85)
impulse(.016,145,0);impulse(.08,127,.08,.42)
add(.11,.51,.055,(t,u)=>Math.sin(tau*(211*t+57*t*t)+.7*Math.sin(tau*37*t))*(1-u),.05,.2)
noise(.13,.55,.2,281,4,0,.06,.18);impulse(.66,104,.013,.53)
save('madera')
// Props
start(1.48);impulse(.01,315,0,.62);tone(.092,.064,.076,970)
impulse(.208,150,.035)
for(let k=0;k<7;k++)tone(.24+rng()*.15,.23,.024,1310+k*313,1310+k*313,21)
for(let i=0;i<13;i++)impulse(.455+.046*i,261+.7*i,0,.19)
noise(.43,.66,.06,1180,.7);noise(1.17,.149,.17,2470,.6,6)
save('caja')
start(1.3);noise(.04,1,.12,1410,1.5,0,.2,.25);noise(.1,.65,.2,421,3,0,.1,.14)
for(let i=0;i<30;i++){let f=390+310*rng();tone(.24+.69*rng(),.055,.017,f,f*1.62,44)}
impulse(1.12,151,0,.33);save('mate')
start(1.5);impulse(.012,288,0,.56);impulse(.111,305,0,.4)
tone(.245,1.19,.055,425,425,0,.018,.11);noise(.202,1.29,.013,1500,.71)
save('fijo')
start(2.45);impulse(.01,244,.07,.41)
noise(.29,1.79,.106,1600,.44,0,.32,.4)
for(let i=0;i<77;i++){let f=320+180*rng();tone(.33+1.65*rng(),.076,.029,f,f*1.74,43)}
tone(.2,1.69,.031,112,107,0,.08,.07);impulse(2.092,222,.12,.61)
save('cafe')
start(2.4);impulse(.021,177,.14);impulse(.11,243,.17,.48)
for(let i=0;i<24;i++)impulse(.26+.075*i,158,0,.139)
noise(.16,1.93,.19,430,.92);tone(.16,1.87,.038,83,92,0,.13,.06)
impulse(2.07,165,.11);save('surtidor')
start(.82)
for(let i=0;i<38;i++)noise(.013+.41*rng(),.116,.03+.092*rng(),1350+4000*rng(),.6+rng(),21,.001)
noise(.335,.38,.116,1500,.82,0,.11,.2);save('papel')
start(1.35)
for(let t of [.02,.51,1])for(let [delay,f] of [[0,784],[.135,1046]])for(let k of [1,3,5])tone(t+delay,.11,1/(k*k),k*f,k*f,1,.004,.017)
save('alarma',.45)
start(.134);impulse(.005,450,.08,.36);impulse(.053,328,0,.27);save('clic',.5)

// Segunda visita. Mantener la semilla independiente de los ambientes anteriores.
seed=20061114
function resonator(hz,q){
  const w=tau*hz/rate, k=Math.sin(w)/(2*q)
  const b=k/(1+k), a=2*Math.cos(w)/(1+k), c=(k-1)/(1+k)
  let x1=0,x2=0,y1=0,y2=0
  return x=>{
    const y=b*(x-x2)+a*y1+c*y2
    x2=x1;x1=x;y2=y1;y1=y
    return y
  }
}
function curve(points){
  let i=0
  return t=>{
    while(i<points.length-2 && t>points[i+1][0]) i++
    const [t1,v1]=points[i], [t2,v2]=points[i+1]
    const u=Math.max(0,Math.min(1,(t-t1)/(t2-t1)))
    return mix(v1,v2,u*u*(3-2*u))
  }
}
function echoes(delays){
  // Reflexiones cortas del techo de la playa y las paredes del local.
  const dry=out.slice()
  for(const [time,gain] of delays) for(let i=len(time);i<dry.length;i++)
    out[i]+=dry[i-len(time)]*gain
}
start(4.5)
impulse(.03,183,.08,.52)
noise(.062,.47,.37,628,2.6,0,.052,.084)
for(const t of [.09,.183,.32,.4]){
  tone(t,.118,.048,458,287,10)
  noise(t,.09,.49,158,.96,13)
  impulse(t,166,.048,.139)
}
{
  // Dos encendidos por vuelta, con una pequeña asimetría en cada cilindro.
  const rpm=curve([[0,420],[.26,1380],[.6,930],[1.37,2190],[1.55,2030],
    [1.84,1540],[2.58,2050],[3.45,1140],[3.84,880],[3.99,894],[4.22,170]])
  const throttle=curve([[0,1.2],[.55,.62],[1.23,1.08],[1.67,.6],[2.2,1.0],
    [2.71,.81],[3.5,.68],[4,.46],[4.22,.05]])
  const chamber=resonator(87,2.1),block=resonator(182,3.7),pipe=resonator(310,4.2)
  const hiss=resonator(960,1.5),valves=resonator(2143,2.7)
  const cyl=[.93,1.08,1,.96]
  let cycle=0,drift=0
  add(.32,4.21,.94,t=>{
    drift=.995*drift+.005*(rng()-.5)
    const hz=rpm(t)/30*(1+.6*drift+.012*Math.sin(39*t))
    cycle+=hz/rate
    const u=cycle%1,p=tau*cycle,d=cyl[Math.floor(cycle)%4]
    const burst=d*(Math.exp(-11*u)-.32*Math.exp(-7*Math.abs(u-.31)))
    const x=burst*(1.1+(rng()-.5)*1.6), n=(rng()-.5)*2
    return throttle(t)*(.74*chamber(x)+.52*block(x)+.30*pipe(x)
      +.059*Math.sin(p)+.027*Math.sin(2*p)+.009*Math.sin(p*4)
      +.1*hiss(n*(burst+.27))+.069*valves(n*Math.exp(-50*Math.abs(u-.53))))
  },.05,.2)
}
noise(.53,3.46,.28,243,.87,0,.73,.65)
noise(.86,3,.096,1600,.74,0,1.12,.62)
for(let i=0;i<104;i++) noise(.92+2.76*rng(),.036,.04+.063*rng(),1500+rng()*3000,1.6,111,.001)
impulse(4.22,113,.058,.34)
echoes([[.028,.2],[.075,.102]])
save('motor',.85)

start(.995)
noise(.008,.172,.37,267,.58,0,.14,.01)
noise(.152,.26,.61,157,.74,16,.002)
tone(.154,.33,.4,102,51,15,.001)
impulse(.158,179,.145,.88)
impulse(.187,243,.19,.57)
impulse(.237,287,.067,.19)
for(const f of [458,715,1329]) tone(.17,.54,.04,f,f*.994,13,.001)
echoes([[.034,.27],[.052,.21],[.094,.12],[.145,.076]])
save('portazo',.82)

// La primera confirmación reaparece como motivo de la alarma.
start(.337)
for(const [t,f] of [[.02,784],[.155,1046]]) for(const k of [1,3,5])
  tone(t,.11,1/(k*k),k*f,k*f,1,.004,.017)
save('guardar',.45)
start(.098)
tone(.004,.06,.082,948,948,3,.002,.011)
impulse(.045,361,.024,.134)
save('tecla',.34)
start(.804)
for(const [t,f] of [[.01,1175],[.10,1175],[.245,1568],[.43,1175],[.52,1175]]){
  tone(t,.072,.20,f,f,0,.003,.012)
  tone(t,.072,.024,f*3,f*3,0,.003,.012)
}
save('sms',.43)

// Timbre electrónico del fijo de la caja, distinto del tono de línea al atender.
start(3.75)
for(let i=0;i<18;i++){
  const f=i%2?1083:821
  for(const [k,weight] of [[1,.26],[2,.09],[3,.042],[5,.011]]){
    tone(.018+i*.055,.077,weight,k*f,k*f,7,.003,.019)
  }
}
echoes([[.031,.21],[.052,.13],[.117,.092]])
save('timbre',.55)

// Dejar resonar la chapa. La respuesta del vidrio es seca y más aguda.
for(const metal of [true,false]){
  start(metal?1.38:.88)
  const modes=metal?[[103,.21,11],[159,.27,7],[283,.18,9],[486,.085,8],[712,.061,12],[1173,.024,12]]:
    [[336,.17,27],[663,.09,29],[1047,.045,33],[1669,.036,42],[2249,.033,37]]
  for(const [t,amp] of (metal?[[.025,.88],[.433,1]]:[[.026,.77],[.233,.95],[.46,.86]])){
    noise(t,.084,amp*.47,metal?572:1786,1,48,.0007)
    tone(t,.124,.21*amp,metal?146:307,metal?93:183,33,.001)
    for(const [f,gain,decay] of modes) tone(t,.78,amp*gain,f,f,decay,.0006,.037)
    if(metal) {
      noise(t+.014,.18,.46,2834,3,36,.001)
      impulse(t+.061,427,.115,.129)
    }
  }
  echoes([[.019,.22],[.038,.16],[.077,.077]])
  save(metal?'golpes':'nudillos',.81)
}

start(4.38)
impulse(.002,196,.19,.84)
impulse(.08,154,.097,.31)
for(const [f,amp] of [[50,.032],[100,.052],[200,.027],[300,.018],[700,.009]]){
  tone(.111,3.895,amp,f,f,0,.18,.045)
}
noise(.106,3.884,.36,258,1.42,0,.23,.072)
noise(.235,3.74,.157,764,.91,0,.26,.04)
noise(.49,3.39,.081,1915,1.1,0,.51,.117)
for(let t=.18;t<3.87;t+=.075+.008*rng()) impulse(t,171,.031,.071+rng()*.05)
tone(3.97,.163,.052,212,71,13,.002,.05)
impulse(4,161,.18)
impulse(4.061,284,.12,.37)
save('llenar',.73)

// Objetos sueltos, mate y voces. Semilla propia para no mover lo anterior.
seed=19871203
function sweep(at,duration,gain,curveHz,q,attack,tail){
  // Pasabanda con centro móvil: viento, succión, chorros.
  let x1=0,x2=0,y1=0,y2=0
  add(at,duration,gain,(t,u)=>{
    const w=tau*curveHz(u)/rate, k=Math.sin(w)/(2*q)
    const b=k/(1+k), a=2*Math.cos(w)/(1+k), c=(k-1)/(1+k), x=rng()*2-1
    const y=b*(x-x2)+a*y1+c*y2
    x2=x1;x1=x;y2=y1;y1=y
    return y
  },attack,tail)
}
function seamless(blend){
  // El mismo fundido de save(), para sumar después tonos ya periódicos.
  const fade=len(blend), n=out.length-fade
  for(let i=0;i<fade;i++) out[i+n]=out[i+n]*Math.cos(i/fade*Math.PI/2)+out[i]*Math.sin(i/fade*Math.PI/2)
  out=out.slice(fade)
}
const bubbles=(from,to,count,lo,hi,gain,decay=45)=>{
  for(let i=0;i<count;i++){
    const f=lo+(hi-lo)*rng()
    tone(from+(to-from)*rng(),.06,gain*(.3+.7*rng()),f,f*(1.5+.4*rng()),decay,.001,.01)
  }
}
for(let v=0;v<3;v++){
  const s=.92+.16*rng()
  start(.4)
  for(const [t,amp] of [[.004,1],[.07+.05*rng(),.36],[.15+.07*rng(),.14]]){
    noise(t,.03,.6*amp,4300*s,1.2,95,.0005)
    tone(t,.05,.13*amp,240*s,150*s,40,.0008)
    for(const [f,g,d] of [[1210,.3,22],[2380,.22,28],[3560,.18,30],[5120,.12,40],[6900,.06,45]])
      tone(t,.35,amp*g*(.7+.6*rng()),f*s,f*s*.995,d*(1+amp),.0005,.02)
  }
  save('golpe_lata'+v,.7)
  start(.36)
  noise(.003,.025,.55,3100*s,1,120,.0005)
  tone(.003,.08,.28,180*s,120*s,50,.001)
  for(const [f,g,d] of [[1830,.22,14],[2960,.12,18],[4410,.07,22],[6200,.04,30]])
    tone(.003,.34,g,f*s,f*s,d,.0005,.03)
  if(v===2) noise(.05,.02,.18,3300,1,140,.0005)
  save('golpe_vidrio'+v,.7)
  start(.25)
  tone(.002,.09,.22,95*s,68*s,35,.002)
  noise(.002,.13,.8,190*s,.7,30,.002)
  noise(.002,.09,.35,520*s,1,45,.002)
  for(let k=0;k<9;k++) noise(.002+.05*rng(),.03,.06+.08*rng(),1800+2600*rng(),1,90,.0008)
  save('golpe_carton'+v,.7)
  start(.3)
  const f=(560+90*v)*s
  noise(.003,.02,.4,2200*s,1,110,.0005)
  tone(.003,.2,.35,f,f*.97,28,.0008)
  tone(.003,.12,.1,f*2.31,f*2.28,45,.0008)
  noise(.003,.2,.5,f,7,25,.001)
  noise(.11+.04*rng(),.12,.16,f*1.04,7,40,.001)
  tone(.11,.08,.08,f,f,45,.001)
  save('golpe_plastico'+v,.7)
  start(.3)
  noise(.002,.03,.5,1800*s,1,80,.0005)
  tone(.002,.18,.4,330*s,300*s,35,.0008)
  tone(.002,.12,.15,820*s,815*s,50,.0008)
  tone(.002,.08,.07,1430*s,1430*s,70,.0008)
  noise(.002,.16,.35,380*s,3,40,.001)
  save('golpe_madera'+v,.7)
}
start(1.3)
noise(.01,.25,.9,3500,.5,14,.0005)
noise(.01,.15,.6,1200,.7,25,.0005)
tone(.01,.12,.3,160,90,30,.001)
for(let i=0;i<110;i++){
  const t=.02+rng()**1.8*1.1, f=2400+6200*rng()
  tone(t,.13,(.03+.12*rng())*(1.1-t/1.2),f,f,40+40*rng(),.0005,.01)
  if(rng()<.4) noise(t,.02,.08*(1.1-t/1.2),f*.8,1.4,150,.0005)
}
for(const t of [.19,.33,.52,.78]) noise(t,.05,.25,2100,1,70,.0008)
echoes([[.021,.15],[.047,.08]])
save('rotura_vidrio',.74)
start(.14)
noise(.005,.12,.5,2400,.6,0,.03,.07)
noise(.01,.1,.4,700,.8,0,.02,.06)
for(let k=0;k<12;k++) noise(.01+.09*rng(),.02,.05+.08*rng(),3000+3000*rng(),1.5,120,.0005)
save('agarrar',.55)
start(.18)
noise(.004,.04,.5,1600,1,90,.001)
tone(.004,.08,.3,210,150,45,.001)
noise(.004,.1,.3,420,1.2,40,.001)
save('soltar',.6)
start(.28)
sweep(.005,.27,1,u=>400+1500*Math.sin(Math.PI*u),1.3,.11,.14)
sweep(.005,.27,.4,u=>1200+2600*Math.sin(Math.PI*u),.9,.1,.15)
save('tirar',.6)

// Pava y canilla. Los ciclos usan el mismo fundido que la lluvia.
start(2.4)
noise(0,2.4,.5,1800,.5)
noise(0,2.4,.4,3800,.7)
noise(0,2.4,.4,450,1.2)
noise(0,2.4,.12,1240,12)
noise(0,2.4,.08,2630,14)
bubbles(0,2.4,220,500,2000,.05,50)
for(let i=0;i<60;i++) noise(rng()*2.4,.03,.1+.15*rng(),900+2500*rng(),2,80,.001)
save('canilla_chorro',.7,.4)
start(3.4)
noise(0,3.4,.8,90,.8)
noise(0,3.4,.35,180,1)
noise(0,3.4,.06,3000,.6)
bubbles(0,3.4,260,250,700,.04,40)
bubbles(0,3.4,90,900,1600,.015,70)
for(let i=0;i<6;i++) tone(rng()*3.4,.15,.03,2100+200*rng(),2100,30,.001)
save('pava_hervor',.6,.4)
start(2.4)
noise(0,2.4,.25,1900,6)
noise(0,2.4,.08,3800,5)
noise(0,2.4,.05,1000,1)
seamless(.4)
for(let i=0;i<out.length;i++){
  // Todas las frecuencias completan ciclos enteros en 2 s: el tono no salta.
  const t=i/rate, p=tau*1900*t+3*Math.sin(tau*5.5*t)+10*Math.sin(tau*.5*t)
  out[i]+=(.5*Math.sin(p)+.07*Math.sin(2*p))*(1+.2*Math.sin(tau*7*t))
}
save('pava_silbido',.5)

// Mate.
start(1.3)
noise(.05,1.1,.35,1500,.6,0,.08,.25)
noise(.05,1.1,.3,2800,.8,0,.08,.25)
noise(.1,1,.3,350,2,0,.1,.3)
bubbles(.1,1.15,120,300,900,.07)
save('cebar',.66)
start(1)
sweep(.04,.88,.8,u=>900+600*u,2,.1,.3)
for(let t=.05;t<.85;t+=.03+.04*rng()) noise(t,.06,.2+.3*rng(),1100+600*rng(),1.5,20,.01)
bubbles(.08,.85,50,600,1400,.05)
save('sorbo',.6)
start(.95)
noise(.02,.85,.25,2500,.5,0,.05,.2)
for(let t=.03;t<.85;t+=.018+.012*rng()) noise(t,.03,(.4+.6*rng())*(.5+t),800+2000*rng(),1,60,.001)
bubbles(.03,.88,110,200,600,.08,35)
save('sorbo_fin',.66)
start(1.05)
for(let i=0;i<600;i++) noise(.05+.9*Math.sqrt(rng()),.02,.03+.06*rng(),2500+5000*rng(),1.5,150,.0005)
noise(.05,.9,.15,4500,.6,0,.15,.3)
noise(.05,.9,.05,1300,1,0,.1,.3)
save('yerba',.6)
start(.85)
for(let i=0;i<5;i++){
  const t=.03+i*.16
  noise(t,.1,.5,4000,.7,25,.004)
  for(let k=0;k<40;k++) noise(t+.08*rng(),.015,.04+.05*rng(),2500+5000*rng(),1.5,160,.0005)
  tone(t+.05,.06,.15,180,140,50,.001)
}
save('sacudir',.62)
start(.32)
noise(.003,.01,.4,5000,1,200,.0003)
tone(.003,.06,.2,220,180,50,.001)
for(const [f,g,d] of [[2650,.2,18],[4150,.14,24],[6200,.08,30],[8100,.04,35]]) tone(.003,.3,g,f,f,d,.0004,.02)
for(const [f,g,d] of [[2650,.07,30],[4150,.05,35]]) tone(.045,.2,g,f,f,d,.0004,.02)
save('bombilla',.6)
start(1.55)
noise(.05,1.4,.3,2200,.5,0,.1,.3)
noise(.1,1.3,.3,300,1.5,0,.15,.3)
for(let i=0;i<40;i++) noise(.08+1.3*rng(),.06+.09*rng(),.1+.2*rng(),600+1900*rng(),1,30,.002)
bubbles(.08,1.4,150,400,1500,.05)
save('enjuagar',.66)
start(.62)
tone(.02,.12,.5,110,70,30,.002)
noise(.02,.15,.6,220,.8,25,.002)
sweep(.04,.3,.5,u=>1200-700*u,3,.02,.12)
bubbles(.05,.4,25,300,900,.08,60)
for(let i=0;i<5;i++) noise(.3+.25*rng(),.03,.08,1800,2,90,.001)
save('vaciar',.68)

// Voces de diálogo: un pulso glotal corto por dos o tres formantes.
for(const [name,f0,formants,o] of [
  ['mariana',250,[[800,4],[1900,6]],{breath:.1,soft:1}],
  ['hombre',92,[[480,6],[1050,8]],{ring:37}],
  ['ruben',128,[[600,5],[1200,7],[2500,8]],{jitter:.25,fry:1}],
  ['nico',160,[[700,5],[1250,6],[2600,8]],{jitter:.03}],
  ['diego',140,[[550,5],[1700,7],[2500,8]],{jitter:.05}],
]) for(let v=0;v<3;v++){
  const f=f0*[1,1.13,.89][v], shift=[1,1.08,.93][v]
  const bank=formants.map(([hz,q])=>resonator(hz*shift,q))
  let ph=0
  start(.065)
  add(.003,.058,1,(t,u)=>{
    ph+=f*(1-.08*u)*(1+(o.jitter||0)*(rng()-.5))/rate
    const p=tau*ph
    let x=o.soft?Math.sin(p)+.3*Math.sin(2*p):Math.sin(p)+.5*Math.sin(2*p)+.33*Math.sin(3*p)+.25*Math.sin(4*p)
    if(o.fry) x*=Math.floor(ph)%2?.55:1
    if(o.ring) x*=1+.3*Math.sin(tau*o.ring*t)
    x+=(o.breath||.03)*(rng()-.5)
    return bank.reduce((sum,r)=>sum+r(x),0)+.15*x
  },.008,.03)
  save('voz_'+name+v,.45)
}

// Tensión. Semilla propia: los ciclos de abajo no deben mover lo anterior.
seed=20060321
function layer(fn){
  // Sumar sobre el ciclo ya fundido. Cada frecuencia tiene que cerrar vueltas enteras.
  for(let i=0;i<out.length;i++) out[i]+=fn(i/rate)
}
function latido(at,amp,hz=58){
  // Golpe sordo de pecho: más cuerpo que ataque.
  tone(at,.3,.55*amp,hz,hz*.6,13,.004,.08)
  noise(at,.22,.7*amp,74,.8,18,.004)
  noise(at,.06,.08*amp,420,1,60,.002)
}
start(8.5)
noise(0,8.5,.55,62,.9)
noise(0,8.5,.12,210,1.4,0,.5,.5)
noise(0,8.5,.025,1300,.7)
seamless(.5)
layer(t=>{
  const swell=1+.35*Math.sin(tau*t/8)
  return swell*(.09*Math.sin(tau*41*t)+.08*Math.sin(tau*41.375*t+1)
    +.07*Math.sin(tau*55*t)+.06*Math.sin(tau*55.25*t+2)
    +.03*Math.sin(tau*69.25*t)*(1+Math.sin(tau*.25*t+.6))
    +.012*Math.sin(tau*110.5*t+.3))
})
save('tension_drone',.6)

start(8.5)
noise(0,8.5,.5,55,.9)
noise(0,8.5,.1,180,1.6)
noise(0,8.5,.02,900,.8)
seamless(.5)
layer(t=>(1+.25*Math.sin(tau*.25*t))*(.08*Math.sin(tau*46.25*t)+.07*Math.sin(tau*46.625*t+1.3)
  +.05*Math.sin(tau*65.5*t+.4)+.04*Math.sin(tau*69.375*t)))
for(let k=0;k<8;k++){
  const t=.15+k+.012*(rng()-.5)
  latido(t,1)
  latido(t+.27,.62,52)
}
save('tension_pulso',.62)

start(10.6)
noise(0,10.6,.05,3400,6,0,2,2)
noise(0,10.6,.03,5100,4,0,2,2)
seamless(.6)
for(const [f,gain,swells,off] of [[880,.05,1,0],[932.3,.04,2,1.7],[1318.5,.03,3,.8],[1396.9,.025,1,3.1],[1864.6,.012,2,2.2]]){
  layer(t=>{
    const env=(1-Math.cos(tau*swells*t/10+off))/2
    const p=tau*f*t+.004*f/6*Math.sin(tau*6*t+off)
    return gain*env*env*(Math.sin(p)+.35*Math.sin(2*p)+.18*Math.sin(3*p)+.08*Math.sin(5*p))
  })
}
save('tension_cuerdas',.32)

{
  // Tubo que no termina de prender: el arranque se queda trabado y la luz respira.
  const d=6.5
  start(d+.5)
  noise(0,d+.5,.14,780,1.1)
  noise(0,d+.5,.05,3100,.9)
  seamless(.5)
  const env=new Float64Array(out.length).fill(1)
  for(let i=0;i<7;i++){
    const at=len(d*rng()), n=len(.05+.4*rng()), depth=.4+.5*rng()
    for(let j=0;j<n;j++){
      const k=(at+j)%env.length, u=j/n
      env[k]*=1-depth*Math.sin(Math.PI*u)*(.6+.4*Math.sin(tau*23*u))
    }
    if(at/rate<d-.1) noise(at/rate,.03,.22,2600,1.3,90,.0006)
  }
  let smooth=1
  for(let i=0;i<out.length;i++){
    const t=i/rate
    smooth+=.004*(env[i]-smooth)
    let x=0
    for(const [f,a] of [[100,.07],[200,.2],[300,.09],[400,.03],[600,.025],[1200,.012]])
      x+=a*Math.sin(tau*f*t+.2*Math.sin(tau*2*t))
    out[i]=(out[i]+x*(1+.07*Math.sin(tau*4*t)))*smooth*(1+.05*Math.sin(tau*100*t))
  }
  save('zumbido_tenso',.44)
}

start(3.4)
tone(.005,2.2,.8,74,22,1.4,.002,.4)
noise(.005,.5,.9,95,.7,7,.002)
noise(.005,.12,.3,600,.8,30,.001)
impulse(.01,92,.12,.55)
for(const [f,amp,decay] of [[187,.06,1.2],[263,.05,1.5],[411,.04,1.9],[587,.028,2.3],[853,.016,2.9],[1291,.009,3.5]]){
  tone(.02,3.3,amp,f,f*.985,decay,.004,.2)
  tone(.02,3.3,amp*.7,f*1.006,f*.99,decay,.004,.2)
}
noise(.1,3.2,.12,310,3,1.3,.05,.3)
echoes([[.11,.22],[.24,.13],[.41,.07]])
save('golpe_tension',.7)

start(2.65)
{
  const cut=2.5
  sweep(0,cut,.9,u=>180+3200*u*u,1.8,2.3,.004)
  sweep(0,cut,.4,u=>90+300*u,1.2,2.1,.004)
  add(0,cut,1,(t,u)=>{
    const g=u**2.4, rise=1+.06*u*u
    return g*(.08*Math.sin(tau*220*rise*t)+.07*Math.sin(tau*233.1*rise*t)
      +.05*Math.sin(tau*311.1*rise*t)+.045*Math.sin(tau*329.6*rise*t)
      +.025*Math.sin(tau*466.2*rise*t)+.1*Math.sin(tau*49*t))
  },.2,.004)
}
save('revelacion',.72)

start(4.1)
for(let t=.05;t<3.8;){
  const bpm=90+40*t/3.8, amp=.75+.25*t/3.8
  latido(t,amp)
  latido(t+.21-.05*t/3.8,.6*amp,51)
  t+=60/bpm
}
save('latido_rapido',.7)

start(4.4)
{
  // Inspiraciones cortadas por el temblor; la exhalación es más larga y grave.
  let t=.08
  for(let k=0;k<3;k++){
    const inhale=.42+.1*rng(), exhale=.55+.12*rng()
    for(const [f,q,g] of [[1700,.8,.5],[3200,.9,.22],[620,1.1,.18]]){
      const r=resonator(f*(.95+.1*rng()),q), shake=6+4*rng()
      add(t,inhale,g,(s,u)=>r(rng()*2-1)*u*(1-.55*Math.max(0,Math.sin(tau*shake*s))),.05,.04)
    }
    t+=inhale+.06+.05*rng()
    for(const [f,q,g] of [[950,.8,.5],[2100,.9,.18],[380,1.2,.2]]){
      const r=resonator(f*(.95+.1*rng()),q), shake=4+3*rng()
      add(t,exhale,g,(s,u)=>r(rng()*2-1)*(1-u)**1.3*(1-.35*Math.max(0,Math.sin(tau*shake*s))),.03,.1)
    }
    t+=exhale+.12+.1*rng()
  }
}
save('respiracion',.55)

start(1.2)
{
  const cut=1.02, hi=resonator(6200,.5), mid=resonator(3300,.9), low=resonator(900,.7)
  add(0,cut,1,(t,u)=>{
    const x=rng()*2-1, g=u**3.5
    return g*(.7*hi(x)+.45*mid(x)+.2*low(x))
  },.02,.003)
  sweep(0,cut,.3,u=>2000+5000*u,6,.9,.003)
}
save('silencio_corte',.65)

start(2.6)
{
  // Chapa lejana: el roce se traba y suelta, excitando modos bajos del marco.
  const rateHz=curve([[0,22],[.5,48],[1.1,36],[1.6,64],[2.05,41],[2.3,18]])
  const amp=curve([[0,0],[.25,.7],[1,1],[1.5,.8],[1.9,1],[2.3,0]])
  const modes=[[310,9,.5],[547,11,.4],[812,13,.3],[1149,15,.2],[1607,18,.1]].map(([f,q,g])=>[resonator(f,q),g])
  let cyc=0
  add(.05,2.3,1,t=>{
    const before=cyc
    cyc+=rateHz(t)*(1+.25*(rng()-.5))/rate
    const x=Math.floor(cyc)>Math.floor(before)?1+.6*rng():.02*(rng()-.5)
    return amp(t)*modes.reduce((s,[r,g])=>s+g*r(x),0)
  },.1,.15)
}
noise(.05,2.3,.05,240,.8,0,.6,.6)
impulse(2.38,118,.08,.22)
echoes([[.09,.35],[.21,.2],[.37,.11]])
save('puerta_tension',.6)

start(5.2)
for(let k=0;k<6;k++){
  const t=.12+k*.84+.06*(rng()-.5), s=.9+.2*rng()
  tone(t,.12,.1,88*s,58*s,30,.006)
  noise(t,.16,.4,180*s,.8,22,.006)
  for(let i=0;i<26;i++) noise(t+.02+.16*rng()**1.5,.035,.04+.09*rng(),1200+3400*rng(),1.3,85,.0008)
  sweep(t+.03,.18,.12,u=>700-350*u,4,.02,.08)
  bubbles(t+.04,t+.2,4,400,900,.025,60)
}
echoes([[.07,.22],[.16,.12]])
save('pasos_afuera',.5)

// Tareas del turno. Semilla propia para no mover lo anterior.
seed=19112006

start(.9)
{
  // Bolsa de consorcio: crujidos de plástico grueso y el peso que se asienta.
  for(let i=0;i<34;i++){
    const t=.02+.62*rng()**1.2
    noise(t,.03+.04*rng(),.12+.2*rng(),2400+4200*rng(),1.6,60,.001,.01)
  }
  sweep(.05,.55,.25,u=>900+2200*u*(1-u)*4,1.2,.05,.2)
  impulse(.68,96,0,.35)
}
save('bolsa',.6)

start(1.6)
{
  // Tapa de contenedor de chapa que cae: golpe grave y modos del cajón.
  impulse(.03,74,.35,1)
  for(const [f,d,g] of [[143,7,.3],[229,9,.22],[411,12,.14],[677,15,.08]]) tone(.03,1.4,g,f,f*.985,d,.001,.2)
  noise(.03,.4,.3,260,.7,9,.001,.2)
}
echoes([[.08,.3],[.19,.16]])
save('tapa',.8)

start(1.1)
{
  // Gato asustado: un maullido áspero que sube y se corta, y el salto en la chapa.
  const f=curve([[0,430],[.15,780],[.42,690],[.55,520]])
  add(.05,.55,.5,(t,u)=>{
    const p=Math.sin(tau*t*f(t))
    return (p+.35*Math.sin(2*tau*t*f(t))+.2*(rng()*2-1))*(1-u)**.4
  },.04,.12)
  noise(.05,.55,.25,2600,2,2,.04,.1)
  impulse(.72,180,.25,.6)
  for(let i=0;i<6;i++) noise(.8+.04*i,.03,.12,3000+1500*rng(),2,80,.001,.01)
}
save('gato',.7)

start(.75)
{
  // Trapeador mojado: chirrido de goma, agua que se arrastra.
  sweep(.02,.62,.5,u=>500+700*Math.sin(Math.PI*u),1.3,.05,.15)
  for(let i=0;i<10;i++){const f=1300+900*rng(); tone(.05+.55*rng(),.05,.06,f,f*1.15,40,.002,.01)}
  bubbles(.1,.6,8,500,1400,.05)
}
save('trapear',.5)

start(.6)
{
  // Escoba de paja sobre baldosa o cemento.
  sweep(.02,.5,.6,u=>3200+2500*u,.9,.04,.18)
  for(let i=0;i<40;i++) noise(.02+.48*rng(),.012,.08,4000+3000*rng(),2.5,120,.001,.005)
}
save('barrer',.5)

start(.5)
{
  // Mercadería que se acomoda en el estante: cartón contra chapa pintada.
  impulse(.02,160,.06,.5)
  noise(.02,.12,.3,900,1.2,25,.002,.05)
  impulse(.14,190,.04,.25)
}
save('estante',.6)

start(.7)
{
  // Rejilla sobre vidrio: chirrido intermitente.
  const f=curve([[0,1800],[.3,2300],[.6,1900]])
  add(.03,.6,.25,(t,u)=>Math.sin(tau*t*f(t))*Math.max(0,Math.sin(tau*7*t))**2,.03,.08)
  sweep(.03,.6,.25,u=>2600+800*u,1.5,.05,.1)
}
save('frotar',.45)

start(1.4)
{
  // Varilla de tanque: roce del metal en la boca y el líquido que la moja.
  sweep(.02,.7,.35,u=>1800-900*u,3,.05,.1)
  tone(.02,.9,.08,2100,1900,3,.01,.2)
  bubbles(.75,1.2,10,300,900,.08,30)
  noise(.75,.5,.2,420,1,6,.05,.2)
}
save('varilla',.55)

start(2.4)
{
  // Ráfaga de viento entre las columnas de la playa.
  sweep(.05,2.2,.8,u=>300+900*Math.sin(Math.PI*u)**2,.7,.6,.8)
  sweep(.05,2.2,.3,u=>1800+1400*Math.sin(Math.PI*u*1.3)**2,2,.7,.8)
}
save('rafaga',.6)

start(2.2)
{
  // Perro lejos, del otro lado de la ruta.
  for(const t of [.1,.48,.95,1.45]){
    const f=curve([[0,520],[.06,680],[.16,400]])
    add(t,.2,.5,(s,u)=>(Math.sin(tau*s*f(s))+.5*Math.sin(2*tau*s*f(s))+.3*(rng()*2-1))*(1-u)**.6,.01,.06)
  }
}
echoes([[.21,.35],[.47,.2],[.8,.1]])
save('perro',.5)

start(2.6)
{
  // Bocina de camión que pasa: dos tonos desafinados con efecto Doppler.
  for(const [f,g] of [[233,.5],[311,.4],[466,.15]]) tone(.1,1.6,g,f*1.04,f*.9,.4,.08,.6)
  sweep(.0,2.5,.3,u=>200+300*Math.sin(Math.PI*u),.6,.8,.8)
}
save('bocina',.5)

start(1.5)
{
  // Persiana de chapa que se enrolla: las lamas golpean en las guías y el eje rueda arriba.
  for(let i=0;i<24;i++) impulse(.04+i*.047+.012*rng(),200+70*rng(),.1,.16+.1*rng())
  sweep(.02,1.2,.35,u=>170+110*Math.sin(Math.PI*u),.9,.08,.25)
  noise(.02,1.2,.12,2300,3,0,.1,.3)
  impulse(1.2,118,.3,.7)
}
save('persiana',.7)

start(2.6)
{
  // Compresor de gomería que arranca: golpe del motor, el pistón que toma vuelo y el aire al tanque.
  impulse(.03,68,.2,.9)
  let giro=0
  add(.05,2.3,.32,(t,u)=>{
    giro+=tau*(24+22*Math.min(1,t*2.6))/rate
    return (Math.sin(giro)+.42*Math.sin(2*giro)+.25*Math.sin(3*giro))*(1-.35*u)
  },.05,.4)
  sweep(.2,2.1,.22,u=>650+520*u,1.1,.3,.45)
  noise(.35,2.0,.1,3300,2,0,.4,.45)
}
save('compresor',.7)

// ==== clima: truenos, viento, silbidos y chapa (juego/clima.gd) ====
// Semilla propia: agregar sonidos antes de este bloque no cambia estos ni al revés.
seed=20061115
function retumbo(at,duration,gain,hz,q,golpes,attack=.05){
  // Ruido grave filtrado con tumbos irregulares: el trueno que rueda por el campo.
  const f=resonator(hz,q), g=resonator(hz*2.3,q*.8)
  const env=curve(golpes)
  add(at,duration,gain,(t,u)=>{
    const x=rng()*2-1
    return (f(x)+.35*g(x))*env(u)
  },attack,.6)
}
for(const [i,v] of [{d:6.5,lento:0},{d:7.2,lento:.12}].entries()){
  // Cerca: el latigazo seco, el desgarro y después el retumbo largo.
  start(v.d)
  const at=.02+v.lento
  noise(at,.09,1.0,3200,.5,38,.0006,.02)
  noise(at,.12,.9,900,.4,24,.0006,.03)
  for(let k=0;k<26;k++){
    const t=at+.015+.45*rng()**1.6
    noise(t,.05,.25+.5*rng(),1200+3600*rng(),1.2,70,.0005,.01)
  }
  impulse(at+.03,70+20*i,0,.9)
  retumbo(at,v.d-at,2.4,62+10*i,.7,[[0,1],[.06,.7],[.14,.95],[.25,.55],[.38,.7],[.55,.3],[.75,.12],[1,0]],.01)
  retumbo(at+.05,v.d-at-.1,1.1,140,.9,[[0,1],[.1,.6],[.3,.4],[.6,.12],[1,0]],.02)
  save('clima_trueno_cerca'+i,.92)
}
for(const [i,v] of [9.0,8.0,10.0].entries()){
  // Lejos: solo queda el rumor grave, que entra despacio y tarda en irse.
  start(v)
  const tumbos=[[0,0]]
  let t=.08
  while(t<.9){ tumbos.push([t,.35+.65*rng()]); t+=.06+.12*rng() }
  tumbos.push([1,0])
  retumbo(.05,v-.1,2.2,42+8*i,.8,tumbos,.8)
  retumbo(.2,v-.4,.6,95+15*i,.9,tumbos,1.0)
  save('clima_trueno_lejos'+i,.8)
}
for(const interior of [false,true]){
  // Viento de la pampa: un fondo continuo que sube y baja sin cortes.
  const d=19
  start(d)
  const ciclo=u=>Math.sin(tau*u)
  sweep(0,d,1,u=>(interior?160:260)+(interior?60:160)*(.5+.5*ciclo(u*3)),.55,1,1)
  sweep(0,d,interior?.12:.42,u=>(interior?420:900)+(interior?120:600)*(.5+.5*ciclo(u*5+.3)),1.4,1,1)
  if(!interior) sweep(0,d,.16,u=>2400+900*(.5+.5*ciclo(u*7+.6)),3,1,1)
  for(let k=0;k<d;k+=1.5+rng()*3) sweep(k,3.2,interior?.25:.55,u=>(interior?200:420)+(interior?150:700)*Math.sin(Math.PI*u)**2,.8,1.2,1.4)
  save(interior?'clima_viento_adentro':'clima_viento',.7,1)
}
{
  // Silbido por rendijas: un pasabanda muy angosto que sube y baja de tono.
  const d=13
  start(d)
  sweep(0,d,1,u=>980+260*Math.sin(tau*u*2)+90*Math.sin(tau*u*7),22,1,1)
  sweep(0,d,.5,u=>1630+300*Math.sin(tau*u*3+.8),28,1,1)
  sweep(0,d,.4,u=>500+120*Math.sin(tau*u*4),3,1,1)
  save('clima_silbido',.6,1)
}
{
  // Chapa floja que golpetea con la ráfaga.
  start(1.6)
  let t=.03
  for(let k=0;k<9;k++){ impulse(t,150+60*rng(),.5,.25+.6*rng()*(1-k/12)); t+=.06+.17*rng() }
  noise(.02,1.4,.07,2600,2,1.2,.05,.4)
  save('clima_chapa',.7)
}
// ==== fin clima ====
// Chiquito, el perro del playón. Semilla propia: no mueve nada de lo anterior.
seed=14112412
function ladrido(at,f0,dur,amp,formantes,aspero=.3){
  // Pulso glótico áspero por tres formantes de hocico largo. Sube de golpe y cae.
  const banco=formantes.map(([hz,q])=>resonator(hz,q))
  let fase=0
  add(at,dur,amp,(t,u)=>{
    const f=f0*(u<.16?mix(.78,1.14,u/.16):mix(1.14,.6,(u-.16)/.84))
    fase+=f*(1+aspero*.25*(rng()-.5))/rate
    const p=fase%1
    let x=(1-2*p)+.6*Math.exp(-p*9)
    x*=1+aspero*(rng()-.5)
    x+=.45*(rng()-.5)*Math.exp(-u*5)
    const env=Math.exp(-u*2.6)*(1-Math.exp(-t*160))
    return env*(banco.reduce((s,r)=>s+r(x),0)+.1*x)
  },.004,.05)
}
for(const [v,f0,forms] of [[0,330,[[560,3.5],[1180,5],[2450,6]]],[1,300,[[500,3.2],[1050,4.5],[2300,6]]]]){
  start(.62)
  ladrido(.01,f0,.26,1,forms)
  noise(.01,.05,.25,2200,1.2,60,.001)
  echoes([[.06,.22],[.13,.12]])
  save('perro_ladrido'+v,.82)
}
start(.3)
{
  // Un «buf» corto y con más aire, de los que pide la pelota.
  ladrido(.01,250,.15,.7,[[430,3],[950,4],[2100,5]],.45)
  noise(.01,.14,.4,900,.9,22,.004,.05)
}
save('perro_ladrido_corto',.62)
start(3.4)
{
  // Otro perro, lejos, en el campo: sin agudos y con el eco del descampado.
  for(const [t,f] of [[.1,360],[.55,345],[1.25,370]]) ladrido(t,f,.24,.8,[[480,2.5],[900,3],[1500,3]],.2)
}
echoes([[.32,.3],[.71,.16],[1.2,.08]])
save('perro_lejos',.42)
start(1.5)
{
  // Gemido nasal: dos subidas finas, con vibrato y un poco de aire.
  const f=curve([[0,640],[.22,1050],[.5,880],[.62,700],[.8,1120],[1.25,760]])
  const nariz=resonator(1600,2.2)
  let ph=0
  add(.03,1.3,.7,(t,u)=>{
    ph+=f(t)*(1+.012*Math.sin(tau*6.5*t))/rate
    const p=tau*ph
    const x=Math.sin(p)+.32*Math.sin(2*p)+.1*Math.sin(3*p)+.06*(rng()-.5)
    return (x+.8*nariz(x))*(.55+.45*Math.sin(Math.PI*Math.min(1,u*1.6)))*(u>.5&&u<.56?.3:1)
  },.06,.2)
}
save('perro_gemido',.5)
start(1.9)
{
  // Gruñido grave: pulsos irregulares y un ronquido de pecho.
  const pecho=resonator(290,2.5),boca=resonator(780,3.5)
  let ph=0
  add(.05,1.75,.9,(t,u)=>{
    ph+=(78+9*Math.sin(tau*2.3*t)+14*(rng()-.5))/rate
    const p=ph%1
    const x=(Math.exp(-p*7)-.3)*(1+.6*(rng()-.5))
    const ola=.65+.35*Math.sin(tau*(1.7+.4*u)*t)
    return ola*(pecho(x)+.6*boca(x)+.15*x)
  },.25,.35)
}
save('perro_grunido',.66)
start(1.4)
{
  // Jadeo: aire que entra y sale por la boca abierta, tres veces y media por segundo.
  for(let i=0;i<5;i++){
    const t=i*.28
    noise(t,.15,.55,1550,1.1,4,.03,.06)
    noise(t+.14,.13,.4,1050,1.2,5,.03,.06)
  }
}
save('perro_jadeo',.44,.28)
for(let v=0;v<4;v++){
  start(.16)
  {
    // Almohadilla sobre asfalto mojado: un chasquido de agua y una uña.
    const s=.9+.2*rng()
    noise(.003,.06,.7,2400*s,1.4,70,.001,.02)
    noise(.003,.09,.35,700*s,1.0,45,.002,.03)
    tone(.003,.05,.12,150*s,110*s,60,.001)
    if(rng()<.7) tone(.012+.01*rng(),.02,.08,3900+900*rng(),3600,140,.0005,.005)
    for(let i=0;i<3;i++) tone(.02+.05*rng(),.025,.04,1800+1400*rng(),2600,80,.001,.01)
  }
  save('perro_pata'+v,.5)
}
start(.5)
{
  // Chapita contra la hebilla del collar.
  for(const t of [.01,.09,.16,.27]){
    const s=.95+.1*rng()
    for(const [f,d,g] of [[3150,30,.3],[4720,40,.22],[6380,55,.14],[8100,70,.08]]) tone(t,.2,g*(.5+.5*rng()),f*s,f*s,d,.0005,.03)
  }
}
save('perro_collar',.4)
start(.2)
{
  // Pelota de tenis contra el piso mojado: un «pok» hueco.
  tone(.002,.09,.7,520,360,48,.0008,.02)
  tone(.002,.06,.25,1240,980,70,.0008,.01)
  noise(.002,.04,.4,1700,1.3,90,.0005,.01)
  noise(.004,.06,.18,4200,2,80,.001,.02)
}
save('perro_pique',.6)
start(1.3)
{
  // Sacudida: el pelo y las orejas que flamean y la lluvia que sale volando.
  add(.03,1.0,.8,(t,u)=>{
    const ala=Math.max(0,Math.sin(tau*7.5*t))**2
    return (rng()*2-1)*ala*(1-u)**.6
  },.08,.2)
  sweep(.03,1.0,.4,u=>900+1800*Math.sin(Math.PI*u),1.1,.08,.2)
  for(let i=0;i<70;i++) tone(.1+1.05*rng(),.03,.03+.05*rng(),2000+3500*rng(),1500+3000*rng(),90,.001,.01)
  for(const t of [.15,.34,.52,.7]) tone(t,.15,.05,4720,4720,40,.0005,.03)
}
save('perro_sacudida',.55)
// ── Pava (mate.gd): hervor a borbotones, chirrido en el anafe y pava seca. ──
start(2.4)
{
  // Borbotones: burbujas grandes que revientan abajo y la tapa que golpetea arriba.
  noise(0,2.4,.55,120,.7)
  noise(0,2.4,.18,420,1.1)
  bubbles(0,2.4,170,140,480,.06,22)
  bubbles(0,2.4,60,600,1300,.025,55)
  for(let i=0;i<16;i++) impulse(.05+i*.145+.03*rng(),1250+250*rng(),.45,.05+.05*rng())
}
save('pava_borbotones',.6,.4)
start(.9)
{
  // Chirrido: el agua que cae sobre la resistencia al rojo y se evapora de golpe.
  impulse(.005,2400,0,.25)
  noise(.01,.85,.6,5200,.9,4.5,.004,.35)
  noise(.01,.6,.35,2600,1.4,7,.004,.25)
  for(let i=0;i<22;i++) noise(.02+rng()*.5,.012,.18*rng(),3500+3000*rng(),3,120,.0005)
}
save('pava_chirrido',.55)
start(2.8)
{
  // Pava seca: la chapa del fondo que se dilata con tics y un siseo seco, sin agua.
  noise(0,2.8,.12,3100,.8)
  noise(0,2.8,.2,160,1)
  for(let i=0;i<9;i++) impulse(rng()*2.7,520+400*rng(),.8,.18+.2*rng())
}
save('pava_seca',.55,.4)
// ── Radio del mostrador (radio.gd): cinco estaciones, una frecuencia muerta y el ruido del dial. ──
// Todo inventado: ninguna canción real y ninguna palabra que se entienda. Semilla propia.
seed=7401580
const nota=m=>440*2**((m-69)/12)
function envolver(total){
  // Lo que suena después del último compás vuelve al principio: el bucle no corta colas.
  const n=len(total)
  for(let i=n;i<out.length;i++) out[(i-n)%n]+=out[i]
  out=out.slice(0,n)
}
function cuerda(at,f,dur,gain,apagar=.996){
  // Karplus-Strong: un soplo de ruido que da vueltas en un lazo del largo de la cuerda.
  const n=Math.max(2,Math.round(rate/f)), lazo=new Float64Array(n)
  for(let i=0;i<n;i++) lazo[i]=rng()*2-1
  // Un púa blanda: el ruido inicial se suaviza antes de soltarlo.
  for(let pasada=0;pasada<2;pasada++) for(let i=1;i<n;i++) lazo[i]=.5*(lazo[i]+lazo[i-1])
  let k=0
  add(at,dur,gain,()=>{
    const y=lazo[k], sig=(k+1)%n
    lazo[k]=apagar*.5*(lazo[k]+lazo[sig])
    k=sig
    return y
  },.001,.05)
}
function rasguido(at,acorde,gain,abajo=true,dur=.6){
  const cuerdas=abajo?acorde:[...acorde].reverse()
  cuerdas.forEach((m,i)=>cuerda(at+i*.012,nota(m),dur,gain*(.7+.3*rng())))
}
function fuelle(at,dur,gain,f,abre=.005,brillo=7,temblor=0){
  // Lengüetas de acordeón o de bandoneón: dos voces apenas desafinadas y el ataque del fuelle.
  add(at,dur,gain,(t)=>{
    let s=0
    for(const d of [1-abre,1+abre]) for(let k=1;k<=brillo;k++) s+=Math.sin(tau*f*d*k*t+k)/k**1.1
    return s*.4*(1+temblor*Math.sin(tau*5.2*t))
  },.035,.07)
}
function piano(at,f,dur,gain){
  for(let k=1;k<=4;k++) tone(at,dur,gain/(k*k),f*k*(1+.0007*k*k),f*k*(1+.0007*k*k),4+5*k,.002,.06)
}
function bajo(at,f,dur,gain){
  add(at,dur,gain,(t)=>(Math.sin(tau*f*t)+.35*Math.sin(tau*2*f*t)+.1*Math.sin(tau*3*f*t))*Math.exp(-t*2.2),.005,.06)
}
const bombo=(at,g=1)=>{tone(at,.28,.55*g,120,44,12,.001);noise(at,.02,.25*g,1200,.7,90,.001)}
const redoble=(at,g=1)=>{noise(at,.2,.5*g,1800,.55,20,.001);tone(at,.09,.2*g,210,180,30,.001)}
const platillo=(at,g=1,largo=.05)=>noise(at,largo,.16*g,7200,.8,3/largo,.001)
function guiro(at,dur,g){
  // El rascado del güiro: los dientes de a uno.
  for(let t=0;t<dur;t+=1/62) noise(at+t,.014,g*(.55+.45*rng()),3400,2.2,140,.0005)
}
const VOCALES=[[730,1090,2440],[530,1840,2480],[270,2290,3010],[570,840,2410],[300,870,2240],[440,1020,2240]]
function habla(at,dur,gain,f0,ritmo=4.6,pausas=.12,cae=0){
  // Sílabas sin palabras: pulsos de glotis por tres formantes que saltan de vocal en vocal.
  const silabas=[]
  for(let t=0;t<dur;){
    const d=(.65+.7*rng())/ritmo
    silabas.push([t,d,VOCALES[Math.floor(rng()*VOCALES.length)],rng()<.45])
    t+=d
    if(rng()<pausas) t+=.18+.45*rng()
  }
  silabas.push([dur+9,1,VOCALES[0],false])
  const F=[500,1500,2500], est=[[0,0,0,0],[0,0,0,0],[0,0,0,0]]
  let fase=0, s=0
  add(at,dur,gain,(t)=>{
    while(t>=silabas[s+1][0]) s++
    const [t0,d,v,consonante]=silabas[s], p=(t-t0)/d
    const nivel=p>1?0:Math.sin(Math.PI*Math.min(1,p*1.15))**.6
    const altura=f0*(1+.13*Math.sin(tau*.31*t+1.7*Math.sin(tau*.07*t)))*(1+.06*Math.sin(Math.PI*p))*(1-cae*t/dur)
    fase+=altura/rate; fase-=Math.floor(fase)
    let x=fase<.35?Math.sin(Math.PI*fase/.35)**2-.3:-.3
    if(consonante && p<.2) x=(rng()*2-1)*.9
    let y=0
    for(let k=0;k<3;k++){
      F[k]+=(v[k]-F[k])*.006
      const w=tau*F[k]/rate, al=Math.sin(w)/(2*(k?9:6))
      const b=al/(1+al), a=2*Math.cos(w)/(1+al), c=(al-1)/(1+al), e=est[k]
      const z=b*(x-e[1])+a*e[2]+c*e[3]
      e[1]=e[0];e[0]=x;e[3]=e[2];e[2]=z
      y+=z/(1+k*.8)
    }
    return y*nivel
  },.04,.1)
}
function aire(am,soplido,vaiven=0){
  // AM: banda angosta, soplido y un vaivén lento. FM: más agudos y apenas un siseo.
  let max=0
  for(const s of out) max=Math.max(max,Math.abs(s))
  const corte=am?.5:.86, piso=am?.07:.018, n=out.length
  let lento=0,p1=0,p2=0
  const paso=x=>{
    x=Math.tanh(1.7*x/max)
    lento+=piso*(x-lento); x-=lento
    p1+=corte*(x-p1); p2+=corte*(p1-p2)
    return p2
  }
  // Los filtros arrancan calientes con el final del bucle, así la vuelta no hace clic.
  for(let i=n-2000;i<n;i++) paso(out[i])
  for(let i=0;i<n;i++) out[i]=paso(out[i])*(1-vaiven+vaiven*Math.cos(tau*3*i/n))+soplido*(rng()*2-1)
}

// AM 740 · Radio Ruta: cortina, locutor, una tanda, el informe del tiempo y la hora.
start(36.3)
{
  const cortina=at=>{
    [67,72,76,79,84].forEach((m,i)=>{
      tone(at+i*.15,.55,.15,nota(m),nota(m),5)
      tone(at+i*.15,.3,.04,nota(m)*2.76,nota(m)*2.76,14)
    })
    for(const m of [60,64,67,72]) fuelle(at+.8,1.3,.045,nota(m),.003,5)
    bombo(at+.8,.6)
  }
  cortina(.35)
  habla(2.6,13.4,.5,108,4.7)
  // La tanda: musiquita saltarina y una voz apurada que lee el aviso.
  ;[72,76,79,76,74,77,81,77,79,79].forEach((m,i)=>{
    tone(16.6+i*.22,.2,.09,nota(m),nota(m),9)
    if(i%2==0) bajo(16.6+i*.22,nota(m-24),.4,.14)
  })
  habla(16.7,3.7,.38,196,6.3,.04)
  cortina(20.7)
  // El informe del tiempo: frases cortas que caen al final, una ciudad por vez.
  for(let i=0;i<6;i++) habla(22.9+i*1.72,1.35,.5,116,5.4,0,.14)
  // La hora oficial: tres pitidos cortos y uno largo.
  for(let i=0;i<4;i++) tone(33.5+i*.62,i<3?.1:.5,.2,1000,1000,0,.004,.012)
}
aire(true,.014,.1)
save('radio_am740',.66,.3)

// FM 89.5 · La Movida: cumbia con güiro, bajo y teclado de acordeón.
{
  const negra=.625, compas=4*negra, compases=12
  start(compas*(compases+1))
  const acordes=[[57,60,64],[55,59,62],[53,57,60],[52,56,59]]
  const riff=[[76,0,74,76,0,72,74,0],[74,0,71,74,0,67,71,0],[72,0,69,72,0,65,69,72],[71,0,68,71,74,0,71,68]]
  for(let c=0;c<compases;c++){
    const t=c*compas, ac=acordes[c%4], r=riff[c%4]
    for(let b=0;b<4;b++){
      const a=t+b*negra
      guiro(a,.2,.1);guiro(a+negra*.5,.07,.075);guiro(a+negra*.75,.07,.075)
      if(b%2==0) bombo(a,.65); else noise(a,.13,.26,620,1.2,25,.002)
      platillo(a+negra*.5,.45)
    }
    const raiz=nota(ac[0]-24), quinta=nota(ac[0]-17)
    bajo(t,raiz,.5,.3);bajo(t+1.5*negra,quinta,.4,.25);bajo(t+2*negra,raiz,.5,.28);bajo(t+3.5*negra,quinta,.3,.22)
    for(const s of [.5,1.5,2.5,3.5]) for(const m of ac) fuelle(t+s*negra,.17,.03,nota(m+12),.006,5)
    if(c%6>=2) r.forEach((m,i)=>{
      if(!m) return
      let h=1
      while(i+h<8 && !r[i+h]) h++
      fuelle(t+i*negra/2,negra/2*h*.9,.055,nota(m),.007,7,.1)
    })
  }
  envolver(compas*compases)
}
aire(false,.004)
save('radio_cumbia',.66)

// FM 94.1 · Sin Frenos: rock nacional, guitarra rasgueada, bajo y batería.
{
  const negra=.5, compas=4*negra, compases=16
  start(compas*(compases+1))
  const E=[40,47,52,56,59,64], A=[45,52,57,61,64], D=[50,57,62,66], Cm=[49,56,61,64,68], B=[47,54,59,63,66]
  const vuelta=[E,A,D,A,Cm,A,B,B]
  const golpes=[[0,1],[2,1],[3,0],[5,0],[6,1],[7,0]]
  for(let c=0;c<compases;c++){
    const t=c*compas, ac=vuelta[c%8], ultimo=c%8==7
    for(const [k,abajo] of golpes) rasguido(t+k*negra/2,ac,abajo?.085:.06,abajo,k==7?.4:.55)
    for(let k=0;k<8;k++){
      const a=t+k*negra/2
      platillo(a,k%2?.4:.6)
      if(k==0||k==5||(k==4&&!ultimo)) bombo(a,.8)
      if(k==2||k==6) redoble(a,.75)
      if(ultimo&&k>=6) redoble(a+negra/4,.5)
      bajo(a,nota(ac[0]-12),negra/2*.95,.2)
    }
    if(c%8==0) platillo(t,1.4,.9)
  }
  envolver(compas*compases)
}
aire(false,.004)
save('radio_rock',.66)

// FM 97.3 · Pampa Adentro: chamamé, acordeón en terceras y guitarra arpegiada.
{
  const corchea=.19, compas=6*corchea, compases=24
  start(compas*(compases+1))
  const D=[50,54,57], A7=[45,49,52,55], G=[43,47,50]
  const acordes=[D,A7,D,G,D,A7,A7,D]
  const melodia=[[69,0,74,0,73,71],[69,0,0,67,66,64],[66,0,69,0,74,0],[71,0,74,0,71,67],
                 [69,0,66,0,69,74],[73,0,71,0,69,67],[64,0,67,69,71,73],[74,0,0,0,0,0]]
  const escala=[2,4,6,7,9,11,1]
  const tercera=m=>escala.includes((m-3)%12)?m-3:m-4
  for(let c=0;c<compases;c++){
    const t=c*compas, ac=acordes[c%8], fila=melodia[c%8]
    // Bordoneo: el bajo en el uno y los tonos del acorde subiendo y bajando.
    cuerda(t,nota(ac[0]-12),1.1,.17)
    ;[1,2,3,2,1].forEach((v,i)=>cuerda(t+(i+1)*corchea,nota(ac[v%ac.length]+12),.5,.085))
    // En la última vuelta el acordeón descansa cuatro compases y queda la guitarra sola.
    if(c>=16 && c<20) continue
    fila.forEach((m,i)=>{
      if(!m) return
      let h=1
      while(i+h<6 && !fila[i+h]) h++
      const largo=corchea*h*.92
      fuelle(t+i*corchea,largo,.05,nota(m),.008,7,.07)
      fuelle(t+i*corchea,largo,.04,nota(tercera(m)),.008,7,.07)
    })
    for(const k of [0,3]) fuelle(t+k*corchea,corchea*.8,.02,nota(ac[0]),.008,5)
  }
  envolver(compas*compases)
}
aire(false,.005)
save('radio_chamame',.66)

// FM 102.7 · Arrabal: tango de trasnoche, bandoneón, contrabajo y el marcato del piano.
{
  const negra=.56, compas=4*negra, compases=12
  start(compas*(compases+1))
  const Dm=[50,53,57,62], A7=[45,49,52,55], D7=[50,54,57,60], Gm=[43,50,55,58], E7=[52,56,59,62]
  const acordes=[Dm,A7,Dm,D7,Gm,Dm,E7,A7,Dm,Gm,A7,Dm]
  const melodia=[[[0,1.5,74],[1.5,.5,73],[2,2,74]],[[0,1,76],[1,1,77],[2,1,76],[3,1,73]],[[0,3,74],[3,1,69]],
    [[0,1,72],[1,1,74],[2,1,78],[3,1,81]],[[0,2,79],[2,1,77],[3,1,74]],[[0,1.5,77],[1.5,.5,76],[2,2,74]],
    [[0,1,71],[1,1,74],[2,1,76],[3,1,80]],[[0,3,81],[3,1,79]],[[0,1,77],[1,1,74],[2,2,69]],
    [[0,1,70],[1,1,74],[2,1,79],[3,1,77]],[[0,2,76],[2,1,73],[3,1,69]],[[0,4,74]]]
  for(let c=0;c<compases;c++){
    const t=c*compas, ac=acordes[c], sig=acordes[(c+1)%compases]
    for(let b=0;b<4;b++){
      const fuerte=b%2==0
      piano(t+b*negra,nota(ac[0]-12),.3,fuerte?.2:.12)
      for(const m of ac.slice(1)) piano(t+b*negra+.01,nota(m),.22,fuerte?.07:.045)
    }
    bajo(t,nota(ac[0]-24),negra*1.6,.3);bajo(t+2*negra,nota(ac[2]-24),negra*1.4,.24)
    // El arrastre: el contrabajo sube arrastrado hasta el uno del compás siguiente.
    tone(t+3.4*negra,.6*negra,.14,nota(sig[0]-26),nota(sig[0]-24)*1.3,0,.12,.03)
    for(const [b,d,m] of melodia[c]){
      fuelle(t+b*negra,d*negra*.97,.05,nota(m),.0015,6,.05)
      fuelle(t+b*negra,d*negra*.97,.025,nota(m-12),.0015,6,.05)
    }
  }
  envolver(compas*compases)
  // Es un disco viejo: crujidos sueltos.
  for(let i=0;i<140;i++) noise(rng()*compas*compases,.005,.04+.12*rng(),2600,.9,300,.0005)
}
aire(false,.007)
save('radio_tango',.66)

// AM 1580, sin nombre: estática, un batido que va y viene y la banda de los camioneros que se cuela.
{
  start(30.4)
  habla(6.25,3.3,.5,94,5.2,.08)
  habla(10.65,1.5,.5,124,5.7,0)
  habla(20.45,2.5,.5,94,5,.05,.1)
  for(const [a,b] of [[6.1,9.6],[10.5,12.2],[20.3,23]]){
    noise(a,.1,.5,1800,.5,12,.002)
    tone(a,b-a,.035,118,118,0,.05,.05)
    noise(b,.26,.65,2100,.45,7,.002)
  }
  const banda=resonator(1350,1.3), cb=out.map(x=>banda(Math.tanh(4*x)))
  start(30.4)
  noise(0,30.4,.55,1500,.35);noise(0,30.4,.35,420,.6)
  for(let i=0;i<260;i++) noise(rng()*30.4,.006,.25+.55*rng(),2000+3000*rng(),1,300,.0005)
  let fase=0
  add(0,30.4,.03,(t)=>{
    fase+=tau*(880+140*Math.sin(tau*t/15.2))/rate
    return Math.sin(fase)
  },1,1)
  const n=out.length
  for(let i=0;i<n;i++) out[i]=out[i]*(.72+.28*Math.cos(tau*5*i/n))+cb[i]*.35
}
aire(true,.01)
save('radio_muerta',.6,.4)

// Entre estaciones: ruido de banda ancha, chasquidos y silbidos que suben y bajan con el dial.
start(6.9)
noise(0,6.9,.6,1700,.3);noise(0,6.9,.3,520,.5)
for(let i=0;i<90;i++) noise(rng()*6.9,.006,.2+.6*rng(),1500+3500*rng(),1,300,.0005)
for(const [a,d,f1,f2] of [[.5,.9,2600,380],[2.4,1.3,420,3100],[4.3,.7,1900,900],[5.4,1,700,2300]])
  tone(a,d,.05,f1,f2,0,.15,.25)
aire(true,.02)
save('radio_estatica',.6,.4)

// Mostrador (0.7): la puerta de la heladera y el cajón de la caja. Semilla propia.
seed=67000412
// Abre: el burlete despega con un chupón, la hoja de vidrio tiembla y el motor se oye un poco más.
start(.95)
noise(.01,.06,.5,260,1.4,40,.002);tone(.012,.09,.35,95,70,28,.002)
noise(.05,.5,.08,3200,.8,6,.04,.2)
for(const f of [1810,2470,3390])tone(.06,.5,.03,f,f*.995,9,.002)
tone(.1,.8,.06,50,50,0,.2,.3);noise(.1,.8,.06,140,2,0,.2,.3)
save('mostrador_heladera_abre',.62)
// Cierra: golpe sordo de goma contra el marco y el vidrio que vibra corto.
start(.6)
impulse(.01,92,0,.7);noise(.012,.12,.45,180,1.1,30,.001)
for(const f of [1760,2510])tone(.02,.32,.03,f,f*.99,14,.001)
noise(.03,.1,.12,2600,.9,40,.001)
save('mostrador_heladera_cierra',.62)
// Cajón: corre sobre las guías y frena contra el tope, con las monedas que saltan.
start(.62)
noise(.01,.2,.14,900,.7,4,.02,.03);tone(.01,.2,.03,240,180,4,.02,.03)
impulse(.22,190,.2,.8)
for(let i=0;i<6;i++){const f=3800+1600*rng();tone(.23+.1*rng(),.08,.05,f,f,40,.001)}
save('mostrador_cajon',.66)

// Mate (0.7): sorbos por la bombilla y el ruido del mate vacío. Semilla propia.
seed=41203006
// Sorbo: el agua sube por la bombilla con un chupido que se afina y tragos chicos de líquido.
for(let v=0;v<4;v++){
  const d=.52+.22*rng(), s=.9+.2*rng()
  start(d+.12)
  sweep(.02,d,.55,u=>(420+900*u)*s,2.4,.06,.12)
  noise(.02,d,.1,3600*s,.7,0,.08,.14)
  for(let t=.06;t<d;t+=.035+.05*rng()) noise(t,.05,.12+.2*rng(),(700+700*rng())*s,2.2,28,.004)
  bubbles(.08,d,10+Math.floor(8*rng()),220*s,520*s,.06,38)
  tone(d*.82,.09,.09,170*s,120*s,30,.004)
  save('mate_sorbo'+v,.58)
}
// Vacío: primero agua, después aire que cruza la yerba mojada. El chisporroteo sube y se apaga.
start(1.45)
sweep(.02,.36,.5,u=>500+700*u,2.4,.05,.08)
bubbles(.05,.35,12,240,480,.06,38)
for(let t=.28;t<1.32;t+=.008+.012*rng()){
  const u=(t-.28)/1.04, env=Math.sin(Math.PI*Math.min(1,u*1.25))
  noise(t,.022,(.25+.55*rng())*env,900+2600*rng(),1.6,110,.0006)
  if(rng()<.18) tone(t,.03,.06*env,300+500*rng(),700+900*rng(),60,.001,.01)
}
sweep(.28,1.08,.22,u=>3200+1400*Math.sin(Math.PI*u),.9,.08,.3)
noise(.3,1,.08,650,1.2,1.2,.05,.3)
save('mate_vacio',.66)
// Chiquito (0.7): más ladridos, gruñidos, gemidos, olfateo, lamidas, la cola contra el piso, el agua
// del plato, el suspiro al echarse y el ronquido. Va al final con semilla propia: no mueve nada de arriba.
seed=24111406
// Ladrido con cuerpo: el pulso de ladrido(), el golpe del pecho y el aire que sale después.
function guau(at,f0,dur,amp,formantes,aspero=.3,pecho=1){
  ladrido(at,f0,dur,amp,formantes,aspero)
  tone(at+.004,dur*.7,amp*.22*pecho,f0*.42,f0*.3,9,.006,.05)
  noise(at+dur*.55,dur*.6,amp*.12,1400,.8,9,.02,.06)
}
// Un tono nasal que sigue una curva: gemidos, el gemidito contento y el llanto.
function nasal(at,dur,amp,f,nariz=1600,vibrato=.012,aire=.06){
  const r=resonator(nariz,2.2)
  let ph=0
  add(at,dur,amp,(t,u)=>{
    ph+=f(u)*(1+vibrato*Math.sin(tau*6.2*t)+.004*(rng()-.5))/rate
    const p=tau*ph
    const x=Math.sin(p)+.3*Math.sin(2*p)+.09*Math.sin(3*p)+aire*(rng()-.5)
    return x+.8*r(x)
  },.04,Math.min(.2,dur*.3))
}
// Pulsos de pecho por dos resonancias: gruñidos y ronquidos.
function rasposo(at,dur,amp,hz,graves,agudos,ola=1.7){
  const a=resonator(graves,2.5),b=resonator(agudos,3.5)
  let ph=0
  add(at,dur,amp,(t,u)=>{
    ph+=(hz(u)+14*(rng()-.5))/rate
    const p=ph%1
    const x=(Math.exp(-p*7)-.3)*(1+.6*(rng()-.5))
    return (.65+.35*Math.sin(tau*ola*t))*(a(x)+.6*b(x)+.15*x)
  },.2,.3)
}
// Alerta: dos ladridos secos y uno doble, como cuando algo se mueve en la ruta.
for(const [v,f0,forms,golpes] of [[2,345,[[590,3.4],[1240,5],[2550,6]],[0]],[3,315,[[540,3.3],[1120,4.6],[2380,6]],[0,.3]]]){
  start(.62+golpes.at(-1))
  for(const t of golpes) guau(.01+t,f0*(t?1.04:1),.24,t?.85:1,forms,.32)
  echoes([[.06,.22],[.13,.12]])
  save('perro_ladrido'+v,.82)
}
// Juego: más agudos, cortos y con la boca abierta. Los que tira con la pelota a los pies.
for(let v=0;v<3;v++){
  const f0=420+40*v+20*rng()
  start(.36)
  guau(.01,f0,.13+.02*v,.8,[[680+40*v,3],[1450,4.5],[2950,6]],.22,.5)
  noise(.01,.05,.18,2600,1.2,60,.001)
  save('perro_ladrido_juego'+v,.62)
}
// Amenaza: un gruñido que sube y revienta en un ladrido grave y áspero, mostrando los dientes.
for(let v=0;v<2;v++){
  start(v?1.25:.95)
  rasposo(.01,.42,.5,u=>70+25*u,260,700,2.2)
  const f0=200+20*v
  guau(.4,f0,.34,1,[[420,2.8],[900,4],[2000,5]],.55,1.6)
  if(v) guau(.86,f0*.94,.28,.8,[[400,2.8],[860,4],[1950,5]],.6,1.4)
  echoes([[.07,.2],[.16,.1]])
  save('perro_ladrido_grave'+v,.84)
}
// Lejano con eco: otro perro del campo que contesta, sin agudos y con el descampado detrás.
start(4.2)
for(const [t,f] of [[.1,410],[.42,395],[.75,420],[1.7,400]]) ladrido(t,f,.2,.75,[[470,2.2],[860,2.6],[1300,2.6]],.18)
echoes([[.38,.34],[.83,.18],[1.4,.09],[2.1,.05]])
save('perro_lejos1',.42)
// Gruñido largo y bajo, con la «r» que va y viene.
start(2.6)
rasposo(.05,2.45,.9,u=>66+10*Math.sin(Math.PI*u),240,690,1.2)
save('perro_grunido1',.66)
// Llanto: un gemido largo que cae y se corta en un hipo.
start(2.2)
nasal(.03,1.5,.7,curve([[0,980],[.15,1240],[.55,1020],[1,620]]),1500,.02)
nasal(1.62,.45,.5,curve([[0,900],[.4,1100],[1,700]]),1500,.015)
save('perro_gemido1',.48)
// Gemido corto, de nariz, como una pregunta.
start(.75)
nasal(.02,.6,.65,curve([[0,700],[.5,1150],[1,1050]]),1700,.01)
save('perro_gemido2',.46)
// Olfateo: aspiraciones rápidas por la trufa y un soplido al final.
for(let v=0;v<2;v++){
  start(.95)
  const n=4+v
  for(let i=0;i<n;i++){
    const t=.01+i*(.085+.015*rng())
    noise(t,.05,.5+.3*rng(),3400+800*rng(),1.6,30,.006,.015)
    noise(t,.05,.2,1400,1.2,30,.006,.015)
  }
  noise(.02+n*.095,.22,.45,1700,.9,9,.01,.12)
  noise(.02+n*.095,.18,.2,380,.8,12,.01,.1)
  save('perro_olfateo'+v,.5)
}
// Lamida: la lengua mojada que pasa y chasquea contra los dientes.
for(let v=0;v<2;v++){
  start(.4)
  sweep(.01,.16,.6,u=>1300+1500*Math.sin(Math.PI*u),2.2,.03,.06)
  tone(.14+.02*v,.04,.25,900+200*rng(),1700,60,.001,.01)
  noise(.15+.02*v,.03,.35,3200,1.5,80,.0008,.01)
  if(v) {sweep(.2,.12,.4,u=>1700+900*Math.sin(Math.PI*u),2.2,.02,.05);tone(.31,.03,.18,1100,1900,70,.001,.008)}
  save('perro_lamida'+v,.5)
}
// Contento: un gemidito que sube por la nariz, dos veces, con la boca cerrada.
for(let v=0;v<2;v++){
  start(.9)
  const s=1+.08*v
  nasal(.02,.26,.55,curve([[0,820*s],[.6,1320*s],[1,1180*s]]),1900,.008,.03)
  nasal(.33+.04*v,.32,.45,curve([[0,900*s],[.5,1400*s],[1,1000*s]]),1900,.008,.03)
  noise(.66,.18,.12,900,.8,10,.02,.1)
  save('perro_contento'+v,.44)
}
// Cola contra el piso: golpes sordos de cola gruesa en el cemento, a seis por segundo.
for(let v=0;v<2;v++){
  start(1.05)
  for(let i=0;i<5+v;i++){
    const t=.01+i*(.16+.012*rng()), a=(.7+.3*rng())*(i%2?.75:1)
    tone(t,.09,.45*a,95+15*rng(),62,38,.0015,.03)
    noise(t,.07,1.1*a,480+120*rng(),.9,40,.001,.02)
    noise(t,.05,.5*a,1100+200*rng(),1.1,55,.001,.015)
    noise(t,.03,.2*a,2600,1.2,90,.001,.01)
  }
  save('perro_cola'+v,.56)
}
// Tomar agua: lengüetazos que suben el agua del plato, a tres y medio por segundo, y el plato que suena.
start(2.6)
for(let t=.05;t<2.35;t+=.27+.03*rng()){
  sweep(t,.07,.4,u=>600+1800*u,3,.004,.02)
  tone(t+.05,.04,.18,700+300*rng(),1500+500*rng(),55,.001,.01)
  noise(t+.06,.03,.25,2800+600*rng(),1.4,70,.0008,.01)
  if(rng()<.35) tone(t+.03,.12,.03,2380,2380,25,.001,.04)
}
save('perro_agua',.52)
// Suspiro: se echa y larga el aire por la nariz, con un quejido grave al principio.
start(1.5)
nasal(.02,.32,.22,curve([[0,190],[1,150]]),480,.004,.2)
sweep(.05,1.3,.6,u=>1200-650*u,1,.15,.6)
noise(.05,1.3,.2,420,.8,0,.15,.6)
save('perro_suspiro',.42)
// Ronquido suave: un ronroneo al tomar aire y un soplido largo al soltarlo.
start(2.4)
rasposo(.05,.85,.6,u=>48+10*Math.sin(Math.PI*u),330,820,.5)
noise(.05,.85,.12,900,1,0,.3,.3)
sweep(1.05,1.1,.35,u=>1100-400*u,1.1,.1,.6)
save('perro_ronquido',.38)
// Sacudida con chapita: la variante en la que se oye el collar.
start(1.3)
{
  // El pelo pasa por dos bandas y las orejas aletean grave: no es ruido parejo.
  const pelo=resonator(2100,.9),oreja=resonator(340,1.4)
  add(.03,1.0,.9,(t,u)=>{
    const ala=Math.max(0,Math.sin(tau*8.1*t))**2, x=rng()*2-1
    return (pelo(x)+1.6*oreja(x)*Math.max(0,Math.sin(tau*8.1*t+.6)))*ala*(1-u)**.6
  },.08,.2)
}
sweep(.03,1.0,.4,u=>800+1600*Math.sin(Math.PI*u),1.1,.08,.2)
for(let i=0;i<60;i++) tone(.1+1.05*rng(),.03,.03+.05*rng(),2000+3500*rng(),1500+3000*rng(),90,.001,.01)
for(let t=.08;t<.95;t+=.062) {const s=.95+.1*rng(); for(const [f,d,g] of [[3150,30,.12],[4720,40,.08],[6380,55,.05]]) tone(t,.12,g,f*s,f*s,d,.0005,.03)}
save('perro_sacudida1',.55)
// Utilería (0.9): la cadena del inodoro del baño. Va al final con semilla propia: no mueve nada de arriba.
seed=9041412
start(4.4)
// Palanca de la mochila: clac de plástico y la cadenita que golpea la loza.
noise(.02,.05,.9,1700,1.2,60,.0008,.01)
tone(.02,.06,.25,620,380,45,.001,.01)
for(let i=0;i<4;i++) tone(.08+.028*i,.03,.07,3000+500*rng(),2700,80,.0005,.01)
// Descarga: el agua cae de golpe, gira en la taza y se va por el sifón.
sweep(.16,2.3,.95,u=>420+950*Math.sin(Math.PI*Math.min(1,u*1.35)),.7,.06,.6)
noise(.16,2.4,.5,1300,.6,0,.05,.7)
{
  const garganta=resonator(240,2.6)
  add(1.35,1.3,.55,(t,u)=>garganta(rng()*2-1)*Math.max(0,Math.sin(tau*5.2*t))**3*(1-u),.1,.3)
}
for(let i=0;i<7;i++) tone(1.5+.16*i+.04*rng(),.07,.06,300+160*rng(),180,30,.002,.03)
// La mochila vuelve a cargar: un siseo fino por el flotante que queda sonando.
noise(2.3,2.0,.16,3300,2.2,0,.4,.7)
noise(2.3,2.0,.1,900,1.4,0,.4,.7)
save('int_cadena',.6)


// Inquietud (0.9, juego/inquietud.gd): microeventos de la hora muerta. Semilla propia: va al final y
// no mueve nada de arriba.
seed=31120914
// La F-100: un ocho cilindros viejo en ralentí largo, con el escape que petardea apenas. Bucle sin distancia.
start(4.6)
{
  let fase=0
  add(0,4.6,.42,t=>{
    // Explosiones desparejas a 38 por segundo, con la válvula que pierde un golpe cada tanto.
    fase+=tau*(38+1.4*Math.sin(tau*.5*t)+.6*Math.sin(tau*1.7*t))/rate
    const golpe=Math.max(0,Math.sin(fase))**3*(1+.25*Math.sin(fase*.25+1.3))
    return golpe+.35*Math.sin(fase*.5)+.18*Math.sin(fase*2)
  },.003,.003)
  noise(0,4.6,.3,95,.7,0,.003,.003)
  noise(0,4.6,.12,420,.8,0,.003,.003)
  noise(0,4.6,.035,1650,.6,0,.003,.003)
  for(let t=.3;t<4.3;t+=.6+rng()*.9) noise(t,.05,.12,260,1.2,40,.002)
}
save('inq_f100',.7,.5)

// La radio que vuelve con otra voz: un locutor más grave, fuera de tono, que canta una hora que no es.
// Arranca a mitad de palabra, como cinta que se cuela, y termina con los pitidos de la hora oficial.
start(4.4)
habla(0,2.5,.5,92,4.1,.05,.18)
for(let i=0;i<3;i++) tone(2.85+i*.42,.09,.2,1000,1000,0,.004,.012)
tone(4.1,.25,.2,1000,1000,0,.004,.05)
aire(true,.02,.15)
save('inq_radio_hora',.6)

// El fijo que suena una sola vez: medio timbre y el relé que corta.
start(1.7)
for(let i=0;i<13;i++){
  const f=i%2?1083:821
  for(const [k,weight] of [[1,.26],[2,.09],[3,.042]]) tone(.018+i*.055,.077,weight,k*f,k*f,7,.003,.019)
}
impulse(.78,340,.05,.18)
noise(.79,.04,.2,2600,1.4,80,.001)
echoes([[.031,.21],[.052,.13],[.117,.092]])
save('inq_timbre_uno',.55)

// Pasos sobre ripio atrás del local: siete pisadas lentas, piedras que se corren y una pausa larga.
start(5.2)
for(const [t,peso] of [[.1,1],[.82,.9],[1.55,1],[2.3,.8],[3.5,1],[4.2,.9],[4.9,.7]]){
  noise(t,.16,.5*peso,190+rng()*40,.7,22,.012)
  for(let k=0;k<26;k++) noise(t+.02+.17*rng(),.035,(.05+rng()*.2)*peso,900+rng()*3800,1.5+rng()*3,95,.0008)
  noise(t+.05,.22,.12*peso,1700,.8,14,.02)
}
save('inq_ripio',.62)

// Agua corriendo en el baño, del otro lado de la puerta: chorro tapado, caño que vibra. Bucle.
start(3.4)
noise(0,3.4,.6,620,.6)
noise(0,3.4,.35,1400,.8)
noise(0,3.4,.25,240,1)
for(let i=0;i<140;i++){
  const f=420+900*rng()
  tone(rng()*3.4,.05,.03*(.3+.7*rng()),f,f*1.6,55,.001,.01)
}
seamless(.4)
for(let i=0;i<out.length;i++) out[i]+=.035*Math.sin(tau*120*i/rate)
save('inq_agua',.55)

// Bisagra: la puerta del baño que se corre sola un palmo con el viento.
start(1.6)
sweep(.05,1.2,.5,u=>520+380*Math.sin(Math.PI*u*1.3),9,.12,.3)
sweep(.1,1.05,.25,u=>1240+500*u,12,.1,.3)
for(let t=.1;t<1.2;t+=.05+.06*rng()) tone(t,.03,.05,900+400*rng(),800,60,.001,.01)
noise(1.32,.12,.18,180,1,30,.003)
save('inq_bisagra',.5)

// Neón de la vidriera (luces.gd): zumbido del transformador a 100 Hz con su chicharra, y el
// chisporroteo del tramo que falla. Semilla propia: no mueve ningún sonido de arriba.
seed=24061412
start(5.2)
for(let [f,a] of [[100,.06],[200,.1],[300,.035],[400,.02],[1000,.006]])
  add(0,5.2,a,t=>Math.sin(tau*f*t)*(1+.07*Math.sin(tau*1.3*t)))
add(0,5.2,.022,t=>Math.sign(Math.sin(tau*100*t))*(.6+.4*Math.sin(tau*.7*t)))
noise(0,5.2,.05,2600,.9)
save('luz_neon',.36,.4)
start(1.3)
for(let t=.01;t<1.15;t+=.015+rng()*.09){
  noise(t,.02+rng()*.03,.25+rng()*.5,2400+rng()*3800,1.2,90,.0005,.008)
  if(rng()<.4) tone(t,.06,.05,100,100,30,.002,.02)
}
save('luz_chispa',.5)

// --- Sonido espacial y terror sonoro (1.0.1). Semilla propia: no mueve ningún sonido de arriba. ---
seed=14112006
// Pisadas por superficie, cuatro de cada una: charco u hormigón mojado, pasto con barro, ripio de la
// banquina y la chapa de las bocas de los tanques. audio.gd las elige por zona, no por pitch_scale.
for(let i=0;i<4;i++){
  // Charco: el talón aplasta el agua, salpica y quedan gotas que caen.
  start(.5)
  noise(.012,.12,.45,170+rng()*40,.7,26,.01)
  noise(.02,.2,.42,1150+rng()*500,.9,18,.006)
  noise(.03,.12,.2,2600+rng()*900,1.4,30,.004)
  for(let k=0;k<9;k++){const f=700+rng()*1600; tone(.08+.3*rng(),.05,.03+.04*rng(),f,f*1.7,60,.001,.01)}
  save('paso_charco'+i,.64)
  // Pasto con barro: roce de hojas mojadas y el chasquido sordo del barro al despegar.
  start(.55)
  noise(.015,.14,.36,140+rng()*30,.8,22,.014)
  noise(.02,.26,.26,3300+rng()*1500,.6,11,.03)
  noise(.17,.16,.24,420+rng()*120,2.2,24,.012)
  tone(.2,.06,.05,240+rng()*60,120,40,.004)
  save('paso_pasto'+i,.6)
  // Ripio: piedras que se corren bajo la suela, más que en la piedra del playón.
  start(.48)
  noise(.012,.14,.42,190+rng()*40,.7,24,.01)
  for(let k=0;k<55;k++) noise(.01+.3*rng()*rng(),.04,.06+rng()*.24,900+rng()*4200,1.5+rng()*3,90,.0008)
  noise(.06,.2,.1,1700,.8,15,.02)
  save('paso_ripio'+i,.62)
  // Chapa: la tapa del tanque cede un milímetro y queda vibrando.
  start(.7)
  noise(.012,.1,.4,160+rng()*30,.7,30,.008)
  impulse(.014,190+rng()*40,.12,.5)
  for(const [r,g] of [[3.1,.05],[4.7,.035],[7.3,.02]]){const f=(210+rng()*30)*r; tone(.016,.6,g,f,f*.995,7,.002)}
  save('paso_chapa'+i,.6)
}
// Tráfico: un auto chico, una moto y el freno de aire del camión que baja de cambio frente a la estación.
start(6.5)
{
  let fase=0
  add(0,6.5,.28,t=>{
    fase+=tau*(96+3*Math.sin(tau*.23*t))/rate
    return Math.sin(fase)+.5*Math.sin(fase*2)+.22*Math.sin(fase*3)+.1*Math.sin(fase*4)
  },.003,.003)
  noise(0,6.5,.5,820,.5,0,.003,.003)
  noise(0,6.5,.22,2600,.6,0,.003,.003)
  noise(0,6.5,.18,240,.8,0,.003,.003)
}
save('auto',.66,.5)
start(5.2)
{
  let fase=0
  add(0,5.2,.3,t=>{
    fase+=(138+6*Math.sin(tau*.41*t)+2*Math.sin(tau*7.1*t))/rate
    fase-=Math.floor(fase)
    return (fase*2-1)*.8+.3*Math.sign(Math.sin(tau*fase))
  },.003,.003)
  noise(0,5.2,.3,1900,.9,0,.003,.003)
  noise(0,5.2,.2,420,.8,0,.003,.003)
}
save('moto',.6,.4)
start(2.2)
noise(.02,1.6,.6,3600,.6,1.6,.01,.4)
noise(.02,.9,.25,7200,.8,3,.005,.3)
sweep(.1,1.4,.12,u=>980-260*u,18,.08,.3)
tone(1.7,.35,.08,90,70,6,.02,.1)
save('freno',.62)
// El Renault en ralentí, del otro lado de los vidrios: casi solo graves, una explosión que tropieza.
start(8)
{
  let fase=0
  add(0,8,.5,t=>{
    fase+=tau*(27+.7*Math.sin(tau*.37*t)+.4*Math.sin(tau*1.9*t))/rate
    return Math.sin(fase)+.6*Math.sin(fase*2+.4)+.25*Math.sin(fase*3)
  },.003,.003)
  noise(0,8,.18,55,1.2,0,.003,.003)
}
save('sub_ralenti',.6,.6)
// Nico respira: tranquilo (dos ciclos lentos, casi nada) y agitado (corto, por la boca).
start(8.6)
{
  let t=.1
  for(let k=0;k<2;k++){
    const r1=resonator(1300,.7), r2=resonator(520,.9)
    add(t,1.5,.45,(s,u)=>(r1(rng()*2-1)+.5*r2(rng()*2-1))*Math.sin(Math.PI*u)**1.5,.2,.2)
    t+=1.65
    const r3=resonator(800,.8), r4=resonator(300,1)
    add(t,2.0,.4,(s,u)=>(r3(rng()*2-1)+.6*r4(rng()*2-1))*(1-u)**1.4*Math.min(1,u*12),.05,.3)
    t+=2.6
  }
}
save('aliento',.42,.2)
start(3.6)
{
  let t=.03
  for(let k=0;k<5;k++){
    const r1=resonator(1900,.8), r2=resonator(700,1)
    add(t,.3,.5,(s,u)=>(r1(rng()*2-1)+.4*r2(rng()*2-1))*Math.sin(Math.PI*u),.03,.05)
    t+=.32
    const r3=resonator(1100,.8), r4=resonator(420,1)
    add(t,.33,.5,(s,u)=>(r3(rng()*2-1)+.5*r4(rng()*2-1))*(1-u)**1.2,.02,.08)
    t+=.38
  }
}
save('aliento_agitado',.5,.12)
// Grillos del pastizal entre chaparrón y chaparrón: tres, a ritmos distintos, que se pisan apenas.
start(10)
for(const [f,periodo,desde,g] of [[4480,.62,.1,.5],[4720,.81,.37,.35],[4250,1.13,.7,.25]]){
  for(let t=desde;t<9.8;t+=periodo*(.94+.12*rng())){
    if(rng()<.12) continue
    for(let p=0;p<3;p++) tone(t+p*.034,.022,g,f,f*.995,30,.002,.006)
  }
}
noise(0,10,.02,3000,.5)
save('grillos',.38,.4)
// La heladera: el arranque del compresor y el corte, con la chapa de atrás que vibra un segundo.
start(1.3)
impulse(.02,120,.05,.5)
add(.05,1.2,.3,(t,u)=>Math.sin(tau*(50+50*Math.min(1,u*3))*t)*Math.min(1,u*5),.01,.2)
noise(.05,1.2,.2,124,1.3,1.2,.05,.3)
save('heladera_arranque',.5)
start(1.6)
add(0,.9,.3,(t,u)=>Math.sin(tau*(100-55*u)*t)*(1-u),.003,.2)
impulse(.62,105,.1,.55)
for(let t=.66;t<1.3;t+=.03+.02*rng()) noise(t,.03,.12*(1.3-t),1900+rng()*900,2,70,.001)
save('heladera_corte',.5)
// Radio Ruta de madrugada: el locutor de la trasnoche habla despacio, piano solo y mucho aire.
start(30.5)
{
  const acordes=[[57,60,64],[53,57,60],[55,59,62],[52,55,59]]
  for(let i=0;i<4;i++) for(const m of acordes[i]) piano(.3+i*1.9,nota(m),2.4,.07)
  habla(8.2,9.6,.42,92,3.2,.3,.08)
  for(let i=0;i<4;i++) for(const m of acordes[(i+2)%4]) piano(18.4+i*2.3,nota(m-12),2.9,.08)
  habla(27,2.6,.32,96,3.4,.2,.1)
}
envolver(30)
aire(true,.022,.25)
save('radio_trasnoche',.6,.3)

// Se llama desde afuera. Dos palmas algo desparejas y la cola corta del alero.
// Semilla local para que otro cambio de mezcla no altere los golpes.
seed = 773341
start(.92)
for (const [t, g, f] of [[.02, .91, 925], [.313, 1, 1060]]) {
  for (const [eco, nivel] of [[0, 1], [.028, .22], [.054, .12], [.097, .057]]) {
    const a = t + eco, d = g * nivel
    noise(a, .11, d, f, 1.8, 52, .0006)
    noise(a + .0017, .087, d * .82, 2670, 1.1, 97, .0004)
    noise(a + .003, .062, d * .41, 5260, .85, 123, .0004)
    tone(a + .002, .066, d * .17, f * .58, f * .39, 79, .0008)
    noise(a + .013, .4, d * .125, 1300, .68, 13, .004)
  }
}
save('aplausos', .85)

// Chiflido corto del pasajero. Primero toma aire, sube y corta antes de la segunda nota.
start(.96)
for (const [t, dur, f, pico, fin, nivel] of [[.04,.146,1150,1730,1610,.73],[.234,.391,1385,1890,1115,1]]) {
  let fase = 0
  noise(t-.026, dur+.045, nivel*.29, 3070, 1.2, 2.4, .029, .069)
  add(t, dur, nivel, (s,u) => {
    const hz = u < .27 ? mix(f,pico,Math.sin(u/.27*Math.PI/2)) : mix(pico,fin,((u-.27)/.73)**1.65)
    fase += tau*(hz + 13*Math.sin(tau*s*11) + (rng()-.5)*18)/rate
    return (Math.sin(fase)+.06*Math.sin(2*fase))*(1-.4*u)
  }, .019, .086)
}
for(let i=out.length-1;i>=len(.048);i--) out[i]+=out[i-len(.048)]*.13
save('chiflado', .46)

// El Tala. Dos cantos breves, con respuestas desparejas entre los árboles.
for (const [nombre, notas] of [
  ['campo_trino', [[0,.16,3100,1740],[.23,.1,2190,2950],[.4,.09,2950,2410],
    ...Array.from({length:7},(_,i)=>[.74+i*.071,.054,3600-i*90,2130-i*50])]],
  ['campo_llamado', [[0,.13,1940,2360],[.19,.15,2160,1810],[.39,.3,1640,2530],
    [.97,.12,1850,2310],[1.15,.22,2130,1400]]]
]) {
  start(1.55)
  for (const [t,d,f,h] of notas) {
    let p=0
    add(t,d,.82,(s,u)=>{
      p+=tau*(mix(f,h,u)+160*Math.sin(u*Math.PI)+33*Math.sin(s*112))/rate
      return (Math.sin(p)+.13*Math.sin(2*p))*Math.sin(u*Math.PI)**.7
    },.009,.022)
    noise(t,d,.07,f,4,0,.02,.03)
  }
  save(nombre,.42)
}
// El facón del padre: cuero de la funda y acero que roza al salir, un tajo seco (cinta, soga, tela) y la
// hoja que entra de golpe entre la chapa y el marco.
start(.42)
noise(.0,.16,.32,900,.9,8,.01,.06)
noise(.05,.12,.18,2600,1.6,12,.004,.05)
add(.14,.26,.22,(t,u)=>Math.sin(tau*t*mix(5200,4300,u))*(1-u)**1.6*(.6+.4*Math.sin(tau*t*31)),.006,.08)
noise(.15,.22,.12,6200,3,9,.004,.1)
save('facon_sacar',.5)
start(.36)
noise(.02,.11,.55,3100,.8,18,.002,.04)
noise(.03,.09,.42,1250,1,22,.002,.03)
for(let k=0;k<9;k++) noise(.02+.1*k/9,.02,.12+.1*rng(),1800+2600*rng(),1.8,90,.0008)
add(.1,.24,.12,(t,u)=>Math.sin(tau*t*mix(4700,4100,u))*(1-u)**2,.004,.06)
save('facon_corte',.62)
start(.6)
impulse(.008,182,.32,.9)
noise(.008,.05,.5,3400,1.2,70,.0006)
tone(.02,.5,.16,2650,2610,9,.001,.2)
tone(.02,.45,.09,3970,3940,12,.001,.2)
save('facon_clavar',.7)
