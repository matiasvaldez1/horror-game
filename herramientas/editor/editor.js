import {ramas, etiqueta, fondo} from './escenas.js'

const $ = selector => document.querySelector(selector)
const crear = (tag, texto, clase) => {
  const e = document.createElement(tag)
  if (texto !== undefined) e.textContent = texto
  if (clase) e.className = clase
  return e
}
function boton(texto, accion, clase) {
  const b = crear('button', texto, clase)
  b.onclick = accion
  return b
}
const limpio = texto => texto.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase()
const nombre = texto => texto.startsWith('Lo que Nico contesta') ? 'Respuestas compartidas' : texto.replace(/\s*\(\x60.*?\)/g,'').replace(/^\d\d:\d\d · /,'')
const hora = texto => texto.match(/^\d\d:\d\d/)?.[0] || ''
const recorte = f => ({texto:f.texto, estado:f.estado, comentario:f.comentario})
const filas = new Map(), escenas = [], capitulos = new Map(), articulos = new Map()
const pendientes = new Set(), errores = new Map(), padres = new Map()
let ocultar = true
const tecnico = f => ['Objetivo','Pendientes','Interacción','Interfaz','Rótulo'].includes(f.voz)
let actual, escena, abierto, demora, guardando, buscando = false, resultados = 80

async function api(ruta, cuerpo) {
  const res = await fetch(ruta, cuerpo ? {
    method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(cuerpo)
  } : {})
  if (!res.headers.get('Content-Type')?.includes('application/json')) throw Error('Volvé a abrir el editor local.')
  const datos = await res.json()
  if (!res.ok) throw Object.assign(Error(datos.error), {conflicto:res.status === 409})
  return datos
}

function modal(titulo, contenido, grande=false) {
  $('#tituloModal').textContent = titulo
  $('#modal').classList.toggle('cine',grande)
  $('#detalle').replaceChildren(contenido)
  $('#modal').showModal()
}
$('#cerrar').onclick = () => $('#modal').close()
function aviso(texto) {
  $('#aviso').hidden = !texto
  $('#aviso').textContent = texto
}
$('#aviso').onclick = () => aviso('')

function progreso() {
  let aprobados = 0
  for (const f of filas.values()) if (f.estado === 'aprobado') aprobados++
  $('#avance').max = filas.size
  $('#avance').value = aprobados
  $('#cuenta').textContent = aprobados + ' de ' + filas.size + ' aprobados'
  const indicador = $('#guardado')
  indicador.textContent = errores.size ? 'Sin guardar · Revisar' : pendientes.size || guardando ? 'Guardando…' : '✓ Guardado'
  indicador.classList.toggle('error',errores.size > 0)
}
function cambio(f) {
  pendientes.add(f)
  errores.delete(f)
  if (!errores.size) aviso('')
  progreso()
  marca(f)
  clearTimeout(demora)
  demora = setTimeout(guardar,650)
}
async function enviar() {
  while (pendientes.size) {
    const f = pendientes.values().next().value
    pendientes.delete(f)
    const envio = recorte(f)
    try {
      const nueva = await api('/guardar',{clave:f.clave, base:f.base, ...envio})
      f.base = recorte(nueva)
      f.historial = nueva.historial
      if (!pendientes.has(f)) {
        f.texto = nueva.texto
        const area = articulos.get(f)?.querySelector('textarea')
        if (area && area !== document.activeElement) {area.value = f.texto; ajustar(area)}
      }
      if (actual === f) $('#historial').disabled = !f.historial.length
      errores.delete(f)
    } catch (error) {
      errores.set(f,error)
      aviso('No se guardó «' + f.clave + '». ' + error.message + ' Tocá «Revisar».')
    }
  }
}
function guardar() {
  clearTimeout(demora)
  if (!guardando && pendientes.size) {
    guardando = enviar().finally(() => {
      guardando = null
      progreso()
      if (buscando) indice()
    })
  }
  return guardando
}
window.addEventListener('beforeunload',e => {
  if (pendientes.size || guardando || errores.size) {
    e.preventDefault()
    e.returnValue = ''
  }
})
document.addEventListener('visibilitychange',() => { if (document.hidden) guardar() })
$('#guardado').onclick = async () => {
  await guardar()
  if (!errores.size) return
  const [f,error] = errores.entries().next().value
  ir(f)
  const detalle = crear('div')
  detalle.append(crear('p', error.message),crear('h3','Tu texto'),crear('p',f.texto))
  if (f.comentario) detalle.append(crear('p',f.comentario))
  if (error.conflicto) {
    try {
      const disco = (await api('/guion')).find(x=>x.clave === f.clave)
      if (disco) {
        detalle.append(crear('h3','Guardado en disco'),crear('p',disco.texto),crear('p',disco.comentario))
        detalle.append(boton('Conservar mi versión y guardar',()=>{
          f.base = recorte(disco)
          $('#modal').close()
          cambio(f)
          guardar()
        }))
      }
    } catch (e) { detalle.append(crear('p', e.message)) }
  } else detalle.append(boton('Reintentar',()=>{ $('#modal').close(); cambio(f); guardar() }))
  detalle.append(boton('Descartar mi cambio y leer esta línea del disco',async()=>{
    try {
      const disco = (await api('/guion')).find(x=>x.clave === f.clave)
      if (!disco) throw Error('La clave ya no existe. Copiá tu texto antes de recargar.')
      Object.assign(f,recorte(disco),{base:recorte(disco),historial:disco.historial})
      errores.delete(f)
      if (!errores.size) aviso('')
      $('#modal').close()
      ir(f); progreso()
    } catch (e) {detalle.append(crear('p',e.message))}
  }))
  aviso('')
  modal('Cambios sin guardar',detalle)
}

function coincide(f) {
  const filtro = $('#filtro').value
  if (filtro && !(filtro === 'notas' ? f.comentario.trim() :
    filtro === 'cambios' ? f.historial.length : f.estado === filtro)) return false
  const q = limpio($('#buscar').value.trim())
  return !q || limpio([f.clave, f.texto, f.comentario, f.voz, f.escena, f.capitulo].join(' ')).includes(q)
}
function indice() {
  const nav = $('#indice')
  const scroll = nav.scrollTop
  nav.replaceChildren()
  buscando = !!($('#buscar').value.trim() || $('#filtro').value)
  if (buscando) {
    const lista = [...filas.values()].filter(coincide)
    nav.append(boton('‹ Volver al índice',limpiar))
    nav.append(crear('p',lista.length + (lista.length === 1 ? ' resultado' : ' resultados')))
    for (const f of lista.slice(0,resultados)) {
      const b = boton('',()=>ir(f),'item resultado' + (f===actual?' activa':''))
      b.append(crear('small',[f.capitulo,hora(f.escena),f.voz].filter(Boolean).join(' · ')),crear('span',f.texto))
      nav.append(b)
    }
    if (lista.length > resultados) nav.append(boton('Mostrar más',()=>{resultados+=80; indice()}))
  } else {
    for (const [grupo,lista] of capitulos) {
      const b = boton(grupo,()=>{abierto = abierto===grupo ? '' : grupo; indice()},'grupo')
      b.setAttribute('aria-expanded',grupo===abierto)
      b.append(crear('small',lista.reduce((n,s)=>n+s.filas.length,0)))
      nav.append(b)
      if (abierto !== grupo) continue
      for (const s of lista) {
        const item = boton('',()=>ir(primera(s),true),'item' + (s===escena?' activa':''))
        if (hora(s.nombre)) item.append(crear('time',hora(s.nombre)))
        item.append(crear('span',nombre(s.nombre)))
        nav.append(item)
      }
    }
  }
  nav.scrollTop = scroll
}
function limpiar() {
  $('#buscar').value = $('#filtro').value = ''
  abierto = escena.capitulo
  indice()
  $('#indice .activa')?.scrollIntoView({block:'nearest'})
}
for (const id of ['#buscar','#filtro']) $(id).oninput = () => {
  resultados = 80
  indice()
  $('#indice').scrollTop = 0
}

function ajustar(area) {
  area.style.height = '0'
  area.style.height = area.scrollHeight + 1 + 'px'
}
const ajustarTodo = () => articulos.forEach(el=>ajustar(el.querySelector('textarea')))
new ResizeObserver(ajustarTodo).observe($('#lineas'))
function marca(f) {
  const rotulo = articulos.get(f)?.querySelector('.voz')
  if (!rotulo) return
  rotulo.dataset.estado = f.estado
  const estado = {pendiente:'',aprobado:'✓ Aprobado',quitar:'Para quitar'}[f.estado]
  rotulo.querySelector('small').textContent = [f.comentario.trim() && 'Nota',estado].filter(Boolean).join(' · ')
}
function linea(f, contenedor, opcion=0) {
  if (articulos.has(f)) return
  const articulo = crear('article',undefined,tecnico(f)?'tecnico':'')
  articulos.set(f,articulo)
  const rotulo = crear('div',f.voz,'voz')
  if (opcion) rotulo.append(crear('b',f.clave.startsWith('final.e_telefono') ? 'Opción condicional' : 'Opción ' + opcion))
  rotulo.append(crear('small'))
  const area = crear('textarea')
  area.value = f.texto
  area.rows = 1
  area.setAttribute('aria-label',f.voz + ' · ' + f.clave)
  area.spellcheck = true
  area.onfocus = () => seleccionar(f)
  area.oninput = () => {
    f.texto = area.value
    if (f.estado==='aprobado') f.estado='pendiente'
    ajustar(area)
    cambio(f)
    mostrarEstado()
    previsualizar()
  }
  area.onblur = () => {
    if (pendientes.has(f)) guardar()
    else if (area.value !== f.texto) {area.value = f.texto; ajustar(area)}
  }
  articulo.onclick = () => area.focus()
  articulo.append(rotulo,area)
  contenedor.append(articulo)
  marca(f)
}
function primera(s) {
  return (ocultar && s.filas.find(f=>!tecnico(f))) || s.filas[0]
}
function ir(f, inicio=false) {
  if (!f) return
  $('nav').classList.remove('abierto')
  escena = f.grupo
  abierto = f.capitulo
  const pos = escenas.indexOf(escena)
  const sig = escenas[pos+1]
  $('#anterior').disabled = !pos
  $('#siguiente').disabled = !sig
  $('#continuar').hidden = !sig
  $('#continuar').textContent = sig ? 'Siguiente · ' + nombre(sig.nombre) : ''
  $('#escena').textContent = nombre(f.escena)
  $('#ruta').textContent = [f.capitulo,hora(f.escena)].filter(Boolean).join('  /  ')
  const resumen = $('#resumen')
  const decisiones = escena.filas.filter(x=>ramas.has(x.clave))
  resumen.textContent = escena.filas.length + (escena.filas.length===1?' texto':' textos')
  if (decisiones.length) resumen.textContent += ' · ' + decisiones.reduce((n,x)=>n+ramas.get(x.clave).length,0) + ' opciones de Nico'
  const extras = escena.filas.filter(tecnico).length
  const mixto = extras && extras < escena.filas.length
  const lista = $('#lineas')
  lista.classList.toggle('soloGuion', !!mixto && ocultar && !tecnico(f))
  if (mixto) {
    const toggle = boton('',()=>{
      ocultar = lista.classList.toggle('soloGuion')
      if (ocultar && tecnico(actual)) seleccionar(primera(escena))
      tituloBoton()
      ajustarTodo()
    },'indicaciones')
    function tituloBoton() {
      const ocultas = lista.classList.contains('soloGuion')
      toggle.textContent = (ocultas ? 'Mostrar ' : 'Ocultar ') + extras + (extras===1?' indicación':' indicaciones')
      toggle.setAttribute('aria-expanded',!ocultas)
    }
    tituloBoton()
    resumen.append(toggle)
  }
  const info = escena.filas[0].contexto
  if (info) {
    const detalles = crear('details')
    detalles.append(crear('summary','Contexto de la escena'),crear('p',info))
    resumen.append(detalles)
  }
  lista.replaceChildren()
  articulos.clear()
  let bloque = ''
  for (const x of escena.filas) {
    if (x.bloque && bloque!==x.bloque) lista.append(crear('h3',x.bloque))
    bloque = x.bloque
    linea(x,lista)
    if (ramas.has(x.clave)) {
      const caminos = ramas.get(x.clave)
      lista.append(crear('h3','Respuestas de Nico'))
      caminos.forEach((ruta,i)=>{
        const rama = crear('div',undefined,'rama')
        for (const [j,k] of ruta.entries()) linea(filas.get(k),rama,j===0?i+1:0)
        lista.append(rama)
      })
    }
  }
  ajustarTodo()
  seleccionar(f)
  indice()
  if (!buscando) $('#indice .activa')?.scrollIntoView({block:'nearest'})
  $('main').scrollTop = 0
  if (!inicio && escena.filas[0]!==f) articulos.get(f).scrollIntoView({block:'nearest'})
}
function avanzar(n) {
  const s = escenas[escenas.indexOf(escena)+n]
  if (s) {limpiar(); ir(primera(s),true)}
}
$('#anterior').onclick = () => avanzar(-1)
$('#siguiente').onclick = $('#continuar').onclick = () => avanzar(1)

function seleccionar(f) {
  articulos.get(actual)?.classList.remove('elegida')
  actual = f
  articulos.get(f).classList.add('elegida')
  $('#nota').value = f.comentario
  $('#acotacion').textContent = f.notas
  if (f.bloque && f.contexto) $('#acotacion').textContent = [f.contexto,f.notas].filter(Boolean).join('\n')
  $('#contexto').hidden = !$('#acotacion').textContent
  $('#clave').textContent = f.clave
  $('#historial').disabled = !f.historial.length
  const variables = f.base.texto.match(/\{\w+\}/g)
  $('#variables').textContent = variables ? 'Conservá ' + variables.join(' · ') : ''
  mostrarEstado()
  previsualizar()
  history.replaceState(null,'','#'+f.clave)
}
function mostrarEstado() {
  for (const b of document.querySelectorAll('#estados button'))
    b.setAttribute('aria-pressed',b.dataset.estado===actual.estado)
}
$('#nota').oninput = e=>{actual.comentario=e.target.value; cambio(actual)}
$('#nota').onblur = guardar
for (const b of document.querySelectorAll('#estados button')) b.onclick = () => {
  actual.estado = b.dataset.estado
  mostrarEstado()
  cambio(actual)
  guardar()
}
function fotograma(grande=false) {
  const f = padres.get(actual.clave) || actual
  const cuadro = crear('div',undefined,'fotograma'+(grande?' amplia':''))
  cuadro.style.backgroundImage = 'url(/'+fondo(f)+'.png)'
  const caja = crear('div')
  if (f.voz==='Objetivo') caja.className = 'mision'
  else if (!['Texto','Pendientes','Sonido','Interfaz','Rótulo','Interacción'].includes(f.voz)) caja.append(crear('strong',f.voz))
  const teclas = {tecla_usar:'E',tecla_tomar:'R',tecla_dejar:'Q',tecla_inspeccionar:'Clic der.',tecla_girar:'Z X',tecla_enderezar:'T',tecla_correr:'Shift',tecla_celular:'C',tecla_ronda:'Tab',tecla_caminar:'WASD',tecla_mapa:'M',tecla_bolsillos:'I'}
  caja.append(document.createTextNode(f.texto.replace(/\{(tecla_\w+)\}/g,(v,k)=>teclas[k] || v)))
  const alternativas = ramas.get(f.clave) || []
  const telefono = actual.clave.startsWith('final.e_telefono') ? actual.clave : ''
  alternativas.filter(([k])=>!k.startsWith('final.e_telefono') || k===telefono).forEach(([clave],i)=>{
    const opcion = crear('span',(i+1)+'   '+filas.get(clave).texto)
    if (filas.get(clave).notas.includes('SIEMPRE TACHADA')) opcion.style.textDecoration='line-through'
    if (actual.clave===clave) opcion.style.color='#f6c592'
    caja.append(opcion)
  })
  cuadro.append(caja)
  return cuadro
}
function previsualizar() {
  $('#vista').replaceChildren(fotograma())
  $('#tipo').textContent = 'Simulación · ' + actual.voz
  $('#largo').textContent = Array.from(actual.texto).length + ' caracteres'
}
$('#ampliar').onclick = $('#vista').onclick = () => {
  const contenido = crear('div')
  const cuadro = fotograma(true)
  contenido.append(cuadro,crear('p','Referencia a escala normal sobre una captura del juego. El fondo y las opciones disponibles pueden variar según la partida.'))
  modal('Vista previa del HUD',contenido,true)
  if (cuadro.firstChild.offsetHeight > cuadro.offsetHeight) contenido.append(crear('p','El texto ocupa más de una pantalla. Revisá su extensión.'))
}
$('#historial').onclick = () => {
  const f = actual
  const detalle = crear('div')
  f.historial.forEach((texto,i)=>{
    detalle.append(crear('h3',i===0?'Versión anterior':'Hace '+(i+1)+' cambios'),crear('p',texto))
    detalle.append(boton('Restaurar esta versión',()=>{
      $('#modal').close()
      const area = articulos.get(f).querySelector('textarea')
      area.focus()
      area.value = texto
      area.oninput()
      guardar()
    }))
  })
  modal('Últimas versiones de la línea',detalle)
}
$('#validar').onclick = async () => {
  const b = $('#validar')
  b.disabled = true
  b.textContent = 'Verificando…'
  try {
    await guardar()
    if (errores.size) return $('#guardado').click()
    const res = await api('/validar',{})
    modal(res.ok?'Guion verificado':'Hay que revisar el guion',res.informe)
  } catch (e) {aviso(e.message)}
  finally {b.disabled=false; b.textContent='Verificar guion'}
}
$('#instrucciones').onclick = () => modal('Cómo probar los cambios',
  'Cada frase se guarda en juego/copy/textos.md. Esperá la tilde de guardado antes de cerrar.\n\nLas notas, los estados y las últimas 30 versiones por línea quedan en .editor-guion, sólo en esta copia del proyecto. «Para quitar» marca la línea sin borrarla.\n\nUsá «Verificar guion» para revisar las claves y regenerar el índice. Reiniciá la partida desde el proyecto con F5. Para ver los cambios en una versión instalada hay que volver a exportar.\n\nCtrl o ⌘ + K abre la búsqueda. Tab pasa al texto siguiente. Ctrl o ⌘ + S guarda.')
$('#abrirIndice').onclick = ()=>$('nav').classList.add('abierto')
$('#cerrarIndice').onclick = ()=>$('nav').classList.remove('abierto')
$('#abrirNotas').onclick = ()=>$('aside').classList.add('abierto')
$('#cerrarNotas').onclick = ()=>$('aside').classList.remove('abierto')
window.addEventListener('keydown',e=>{
  if ($('#modal').open) return
  if (e.key==='Escape') {
    $('aside').classList.remove('abierto')
    $('nav').classList.remove('abierto')
  }
  if (!(e.metaKey||e.ctrlKey)) return
  if (e.key.toLowerCase()==='s') {e.preventDefault(); guardar()}
  if (e.key.toLowerCase()==='k') {
    e.preventDefault()
    $('#abrirIndice').click()
    $('#buscar').focus()
    $('#buscar').select()
  }
})
async function cargar() {
  for (const f of await api('/guion')) {
    filas.set(f.clave,f)
    f.base = recorte(f)
    f.voz = etiqueta(f)
    if (!capitulos.has(f.capitulo)) capitulos.set(f.capitulo,[])
    const grupo = capitulos.get(f.capitulo)
    if (grupo.at(-1)?.nombre!==f.escena) {
      const s = {capitulo:f.capitulo,nombre:f.escena,filas:[]}
      grupo.push(s)
      escenas.push(s)
    }
    f.grupo = grupo.at(-1)
    f.grupo.filas.push(f)
  }
  for (const [clave,caminos] of ramas) {
    const pregunta = filas.get(clave)
    if (!pregunta || caminos.flat().some(k=>filas.get(k)?.grupo!==pregunta.grupo)) {
      ramas.delete(clave)
      continue
    }
    for (const [opcion] of caminos) padres.set(opcion,pregunta)
  }
  const destino = filas.get(location.hash.slice(1))
  ir(destino || filas.get('martes.mama_pregunta') || filas.values().next().value,!destino)
  progreso()
}
cargar().catch(e=>{aviso(e.message); $('#guardado').textContent='Error al abrir'; console.error(e)})
