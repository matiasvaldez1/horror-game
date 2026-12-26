// Orden de lectura. Cada clave sigue existiendo una sola vez en textos.md.
// Las ramas agrupan la opción y las réplicas exclusivas. Las compartidas se leen al volver al hilo.
export const ramas = new Map()
function decision(pregunta, prefijo, caminos) {
  ramas.set(prefijo + pregunta, caminos.map(ruta => ruta.split(' ').map(k => prefijo + k)))
}
decision('mama_pregunta', 'martes.', [
  'mama_op_medias mama_resp_medias', 'mama_op_mentira mama_resp_mentira nico_mama_corta',
  'mama_op_cortar mama_resp_cortar'
])
decision('sergio_pregunta', 'miercoles.', [
  'sergio_op_mujer sergio_resp_mujer', 'sergio_op_plata sergio_resp_plata', 'sergio_op_chiste sergio_resp_chiste'
])
decision('irma_pide', 'miercoles.', ['irma_op_solo', 'irma_op_caja', 'irma_op_voy'])
decision('sergio_blanco', 'miercoles.', ['sergio_op_alguien sergio_resp_alguien', 'sergio_op_nada sergio_resp_agite'])
decision('nico_bano', 'miercoles.', ['clienta_op_llave', 'clienta_op_abro'])
decision('sergio_quien', 'jueves.', ['sergio_op_uno sergio_resp_uno', 'sergio_op_ni_idea sergio_resp_ni_idea'])
decision('sergio_dia', 'viernes.', ['sergio_op_viernes sergio_resp_viernes', 'sergio_op_por sergio_resp_por'])
decision('irma_tele', 'viernes.', [
  'irma_op_es_ella irma_resp_es_ella irma_resp_es_ella_dos', 'irma_op_soga irma_resp_soga',
  'irma_op_silencio irma_resp_silencio'
])
decision('fijo_julian_dos', 'sabado.', [
  'fijo_op_no_se fijo_resp_no_se', 'fijo_op_andate fijo_resp_andate', 'fijo_op_colgar'
])
decision('julian_pregunta', 'sabado.', ['op_entregarse', 'op_negar julian_negar', 'op_huir'])
decision('e_que', 'final.', ['e_op_mate', 'e_op_irse', 'e_op_perdon', 'e_op_callar e_julian_callar', 'e_telefono', 'e_telefono_agua'])
for (const [dia, pregunta, opciones] of [
  ['martes', '', ['medias','mentira']], ['miercoles', '', ['que','nadie']],
  ['jueves','_dos',['cortamos','no_la_veo']], ['viernes','_tres',['no_fui','hijo','fui']],
  ['sabado','',['no']]
]) {
  const base = 'sms.mama_' + dia
  ramas.set(base + pregunta, opciones.map(op => [base + '_r_' + op, ...(op === 'fui' ? [] : [base + '_' + op])]))
}
for (const [p,a,b] of [
  ['abuelo.','nieto','horario'], ['nieto.','rival','cancha'],
  ['ciclista.','llave','cantera'], ['tito.','llamada','espera']
]) {
  decision('saludo',p,[a,b].map(tema=>'pregunta_'+tema+' respuesta_'+tema))
}
for (const p of ['fm.', 'corral.']) {
  decision('saludo', p, ['pregunta_a respuesta_a', 'pregunta_b respuesta_b'])
}
const opciones = new Set([...ramas.values()].flat().map(c => c[0]))
const nombres = {
  irma:'Doña Irma', nico:'Nico', sergio:'Sergio', mama:'Mamá', anibal:'Aníbal', cliente:'Cliente',
  clienta:'Clienta', camionero:'Camionero', camila:'Camila', julian:'Julián', cacho:'Cacho',
  elvira:'Elvira', tito:'Tito', nieto:'Pibe', abuelo:'Hombre del banco', ciclista:'Ciclista',
  corral:'Raúl', fm:'Graciela de la FM', remisero:'Remisero', pasajero:'Pasajero'
}
const voces = {
  'martes.fijo_atiende':'Nico', 'martes.fijo_hola':'Nico', 'martes.fijo_paro':'Nico',
  'martes.fijo_silencio':'Sonido', 'martes.fijo_corta':'Sonido', 'prologo.relato_nico':'Nico',
  'martes.casa_cama':'Nico', 'martes.casa_mochila':'Nico', 'jueves.tele_locutor':'Locutor',
  'jueves.tele_madre':'Mamá de Camila', 'sabado.fijo_nombre':'Nombre en pantalla',
  'final.e_que':'Julián', 'final.e_no':'Nico', 'final.e_viva':'Julián', 'final.e_sergio':'Sergio',
  'final.e_caminar':'Julián', 'final.e_tronco':'Nico', 'final.e_aca':'Nico', 'final.e_gomez':'Gómez',
  'final.e_no_toques':'Julián', 'final.h_julian_no':'Julián', 'sms.mama_jueves_foto_r_si':'Nico'
}
export function etiqueta(f) {
  const k = f.clave
  const [prefijo, id] = k.split('.')
  if (['tito.otra_cunado','abuelo.vuelta_pregunta','nieto.vuelta_pregunta'].includes(k)) return 'Nico'
  if (opciones.has(k) || /(_r_|\.(re)?pregunta_|\.nico_|\.respuesta$)/.test(k)) return 'Nico'
  if (/\.(obj|objetivo|pista)([._]|$)/.test(k) && !k.endsWith('_detalle')) return 'Objetivo'
  if (/\.(detalle|indicacion)\.|_detalle$/.test(k)) return 'Pendientes'
  if (/\.(accion\.|prompt_|ayuda_)/.test(k)) return 'Interacción'
  if (/\.(nombre|titulo)(\.|$)/.test(k)) return 'Rótulo'
  if (voces[k]) return voces[k]
  if (k.startsWith('final.e_sms_')) return 'Mamá'
  if (k.includes('_prompt_')) return 'Interacción'
  if (k.startsWith('sabado.fijo_') || k.startsWith('final.e_julian_')) return 'Julián'
  if (['cierre','libreta'].includes(prefijo)) return 'Nico'
  if (k.startsWith('sms.mama_')) return 'Mamá'
  if (k.startsWith('sms.sergio_')) return 'Sergio'
  if (nombres[prefijo]) return nombres[prefijo]
  if (/^(martes|miercoles|jueves|viernes|sabado|vecinos|sms)$/.test(prefijo))
    return nombres[id.split('_')[0]] || (id.startsWith('tele_') ? 'Televisión' : 'Texto')
  return ({'Interfaz':'Interfaz','El celular de Nico':'Celular','Entorno':'Entorno'})[f.capitulo] || 'Texto'
}

export function fondo(f) {
  const escena = f.escena
  if (/tajamar|captura|paredón/i.test(escena) || f.capitulo === 'Finales') return 'tajamar'
  if (/monte|perro|sendero|claro/i.test(escena) || f.capitulo === 'La persecución') return 'sendero'
  if (/apagón/i.test(escena)) return 'apagon_shop'
  if (/corte|casilla/.test(escena)) return 'corte_shop'
  if (/^(21|22|23):/.test(escena) || /madre|fijo|noche/i.test(escena)) return 'niebla_playon'
  return /[Cc]aja|turno|heladera|Sergio|mate/.test(escena) ? 'tarde_shop' : 'tarde_llegada'
}
