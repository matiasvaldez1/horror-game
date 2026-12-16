"""Rehacer el parlante de la chata. Requiere espeakng-loader y ffmpeg sólo al generar."""
import ctypes as ct
import math
import struct
import subprocess
import wave
from pathlib import Path
import espeakng_loader as voz

salida = Path(__file__).resolve().parents[1] / 'juego' / 'sonidos'
lib = voz.load_library()
hz = lib.espeak_Initialize(2, 50, voz.get_data_path().encode(), 0)
assert hz > 0 and lib.espeak_SetVoiceByName(b'es-419') == 0
pcm = bytearray()


@ct.CFUNCTYPE(ct.c_int, ct.c_void_p, ct.c_int, ct.c_void_p)
def recibir(p, n, eventos):
    if p and n:
        pcm.extend(ct.string_at(p, n * 2))
    return 0


lib.espeak_SetSynthCallback(recibir)
lib.espeak_SetParameter(1, 142, 0)
lib.espeak_SetParameter(3, 37, 0)
linea = '¡La papa, la cebolla! ¡Tomate perita, dooos kilos por un peso!'.encode()
assert lib.espeak_Synth(linea, len(linea)+1, 0, 1, 0, 1, None, None) == 0
assert len(pcm) > hz
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(hz),'-i','-',
                '-af','highpass=f=480,lowpass=f=2800,volume=6,asoftclip,aecho=0.8:0.8:87:0.28,volume=0.75',
                str(salida/'pregon.wav')],input=pcm,check=True)
# Una única bocina larga y desafinada. La señal del desvío son dos toques.
with wave.open(str(salida/'bocina_feria.wav'), 'wb') as wav:
    wav.setparams((1,2,hz,0,'NONE','NONE'))
    for i in range(int(.79*hz)):
        t = i/hz
        a = 2*math.pi*(328*t - 9*t*t)
        nivel = min(1,t*40,max(0,(.76-t)*10))
        x = sum(math.sin(a*f)*k for f,k in [(1,.30),(1.245,.21),(2,.16),(3,.09)])
        wav.writeframesraw(struct.pack('<h',round(x*nivel*24000)))
