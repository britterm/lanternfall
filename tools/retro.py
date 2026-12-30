"""Re-orchestrate the Lanternfall masters for a small, mono console mix.

Run from the project root with Python 3, numpy, libsndfile and ffmpeg.
Pass a WAV master (or the matching game Ogg) as the input. No outside samples.
"""
import ctypes as C
from ctypes.util import find_library
from pathlib import Path
import re
import subprocess as sp
import sys
import wave

import numpy as np
from numpy.lib.stride_tricks import sliding_window_view

RATE = 24000
STEP = 480  # 50 Hz control ticks
NOTES = np.arange(27, 93)
TAU = np.pi * 2
# Lead instrument, FM depth, delay in ms, kit strength, residual PCM sample level.
PATCH = {
    "Below-the-Wick":         ("glass", .48, 252, .30, .39),
    "Procession-of-Dust":     ("reed",  .49, 135, .62, .34),
    "Under-the-Roots":        ("flute", .38, 195, .54, .31),
    "The-Hollow-Crown":       ("organ", .48, 111, .44, .36),
    "Run-Before-the-Dawn":    ("pulse", .66, 148, .88, .36),
    "Iron-Liturgy":           ("brass", .87,  96, 1.1, .33),
    "Crown-of-Thorns":        ("reed",  .78, 132, .95, .35),
    "Pyre-of-Wings":          ("brass", .80, 127, 1.0, .34),
    "Splinter-Jaw":           ("glass", .95, 108, 1.0, .35),
    "Rattle-the-Crypt":       ("organ", .68, 146, .68, .35),
    "Nectar-and-Venom":       ("reed",  .55, 110, .68, .33),
    "Shattered-Vespers":      ("organ", .82, 120, .72, .34),
    "Moonfang":               ("flute", .71,  94, 1.0, .37),
    "Ninety-Seconds-to-Ash":  ("pulse", .92,  77, 1.2, .38),
}


def smooth(a, k):
    pad = len(k)//2
    return sum(w*np.roll(a, i-pad, axis=0) for i, w in enumerate(k))/sum(k)


def pitches(signal):
    # Use longer windows at the bottom for pitch and shorter ones at the top
    # for the leading edges of fast notes. Analyze one octave group at a time.
    down = signal.reshape(-1, 2).mean(axis=1)
    count = (len(signal)+STEP-1)//STEP
    energy = np.zeros((count, len(NOTES)))
    for lo, hi, width in [(27, 45, 3360), (45, 62, 1920), (62, 93, 1080)]:
        windows = sliding_window_view(np.pad(down, width//2, mode='wrap'), width)[::STEP//2][:count]
        weights = np.hanning(width)
        freq = np.arange(4097) * (RATE/2)/8192
        for start in range(0, count, 192):
            X = np.abs(np.fft.rfft(windows[start:start+192]*weights, n=8192))/weights.sum()
            X = X[:, :int(440*2**((hi-68)/12)*8192/(RATE/2))+4]
            t, p = np.nonzero((X[:, 1:-1] >= X[:, :-2]) & (X[:, 1:-1] > X[:, 2:]) &
                              (X[:, 1:-1] > X.max(axis=1, keepdims=True)*.055))
            p += 1
            l, c, r = X[t,p-1], X[t,p], X[t,p+1]
            hz = freq[p] + freq[1]*.5*(l-r)/(l+r-2*c)
            note = np.rint(69+12*np.log2(hz/440)).astype(int)
            ok = (note>=lo) & (note<hi)
            np.maximum.at(energy, (t[ok]+start, note[ok]-NOTES[0]), c[ok])
    # Reduce strong partials of the bass before assigning voices.
    e = smooth(energy, [1, 2, 3, 2, 1])
    for k, w in [(12, .40), (19, .29), (24, .21), (28, .15), (31, .12)]:
        e[:, k:] = np.maximum(0, e[:, k:]-w*e[:, :-k])
    e *= np.clip((NOTES/48)**1.37, .75, 1.92)
    # Keep a bass, up to two inner voices and two lead notes per tick.
    keep = np.zeros_like(e)
    for low, high, limit in [(27, 47, 1), (47, 65, 2), (65, 93, 2)]:
        part = e[:,low-27:high-27]
        rank = np.partition(part, -limit, axis=1)[:, -limit,None]
        keep[:,low-27:high-27] = (part >= rank) & (part > e.max(axis=1,keepdims=True)*.145)
    keep = smooth(keep, [1,1,1,1,1])
    return smooth(np.where(keep >= .55, e, 0.), [1, 3, 1])


def chip(signal, title):
    patch, depth, delay, kit, pcm = PATCH[title]
    e = pitches(signal)
    out = np.zeros(len(signal))
    for idx, midi in enumerate(NOTES):
        env = e[:,idx]
        gate = env > .00042
        edges = np.diff(np.r_[False, gate, False].astype(int))
        for i, j in zip(np.where(edges==1)[0],np.where(edges==-1)[0]):
            if j-i < 3:
                continue
            start = i*STEP
            end = min(j*STEP+720, len(signal))
            t = np.arange(end-start)/RATE
            f = 440*2**((midi-69)/12)
            ph = TAU*f*t
            # A short FM attack opens into the sustained instrument.
            snap = np.exp(-t*22)
            ph += np.sin(TAU*5.5*t)*np.minimum(t*1.4,.21)
            amp = np.interp(t*50, np.arange(j-i+2), np.r_[0.,env[i:j],0.])
            if midi < 47:
                voice = np.sin(ph + (depth + .82*snap)*np.sin(ph)) + .25*np.sin(ph*2)
                voice += .12*np.sin(ph*3) + .08*np.sin(ph*5)
                voice += .28*np.tanh(3.7*np.sin(ph))
            elif midi < 61:
                voice = .65*np.sin(ph+(.45+depth*snap)*np.sin(2*ph)) + .42*np.tanh(3*np.sin(ph))
                voice += .19*np.sin(2*ph) + .11*np.sin(3*ph)
            else:
                mod = depth*(.52+1.2*snap)
                if patch == "glass":
                    voice = np.sin(ph+mod*np.sin(ph*3))+.25*np.sin(ph*2)*snap
                elif patch == "organ":
                    voice = .88*np.sin(ph)+.38*np.sin(ph*2)+.24*np.sin(ph*3)+.12*np.sin(ph*4)
                elif patch == "pulse":
                    # Vary pulse width over the note, like a changing duty setting.
                    duty = .18+.06*np.sin(13*t)
                    voice = .7*(np.tanh(5*(np.sin(ph)+duty))-duty*.65)+.3*np.sin(ph+mod*np.sin(ph))+.17*np.sin(2*ph)
                elif patch == "reed":
                    voice = .7*np.tanh(2.7*np.sin(ph))+.26*np.sin(ph+mod*np.sin(ph*2))+.16*np.sin(ph*3)
                elif patch == "brass":
                    voice = np.sin(ph+(mod+.62)*np.sin(ph))+.22*np.sin(2*ph)
                else:
                    voice = .77*np.sin(ph+mod*np.sin(ph*2))+.26*np.tanh(2.8*np.sin(ph))
            # A soft high register leaves room for the parry and ward cues.
            voice *= np.interp(midi, [27,44,57,73,92],[1.18,1.13,1.,.84,.62])
            wavelet = voice * amp**.77
            wavelet[-96:] *= np.linspace(1,0,96)
            out[start:end] += wavelet
    for tap, mix in [(1,.17),(2,.075)]:
        out += mix*np.roll(out,round(delay*tap*RATE/1000))
    # Re-trigger a compact kick, snare and noise channel on the original
    # transients. A mono PCM bed retains the score's ambience and articulations.
    rng = np.random.default_rng(91)
    t = np.arange(4800)/RATE
    noise = rng.standard_normal(len(t))
    kit_samples = [
        np.sin(TAU*(54*t + 2*(1-np.exp(-t*74))))*np.exp(-t*18),
        (noise*.42+np.sin(TAU*177*t))*np.exp(-t*26),
        (noise-np.roll(noise,1))*.24*np.exp(-t*55)]
    frames = sliding_window_view(np.pad(signal,480,mode="wrap"),960)[::240]
    spec = np.abs(np.fft.rfft(frames*np.hanning(960)))**2
    mix = np.zeros_like(out)
    for sample, (lo,hi), gain in zip(kit_samples, [(1,6),(7,18),(145,331)], [.81,.36,.48]):
        power = np.sqrt(spec[:,lo:hi].sum(axis=1))
        rise = np.maximum(0,power - np.roll(power,3))
        rise /= max(.01,np.percentile(rise,99.7))
        last = -20
        for k in np.where((rise>.30) & (rise>=np.roll(rise,-1)) & (rise>np.roll(rise,1)))[0]:
            if k-last<7:
                continue
            last = k
            a = max(0,(k-1)*240)
            n = min(len(out)-a,len(sample))
            mix[a:a+n] += sample[:n]*gain*min(rise[k],1.3)
    def unit(a):
        return a/max(.0001,np.std(a))
    # Loop-safe decimation of the PCM layer, with an anti-aliasing kernel.
    x = np.arange(-18,19)
    kernel = np.sinc(.44*x)*np.hanning(len(x))
    bed = np.convolve(np.pad(signal,18,mode="wrap"),kernel/kernel.sum(),"valid")[::2]
    bed = np.repeat(np.rint(512*bed)/512,2)[:len(signal)]
    # Preserve bright original attacks on a narrow sample channel. In the
    # escape cue the snare subdivisions are as important as the pitched parts.
    attack = signal - smooth(signal,[1,2,3,4,5,4,3,2,1])
    attack = np.repeat(np.round(256*attack[::2])/256,2)
    rush = title == 'Ninety-Seconds-to-Ash'
    y = .92*unit(out)+pcm*unit(bed)+.50*kit*unit(mix)
    y += (.22 if rush else .10*kit)*unit(attack)
    if rush:
        # Retain the speed of the breakbeats through the fast closing passage.
        y += .17*unit(bed)
    y -= y.mean()
    y = np.tanh(y*.165)
    fade = np.linspace(0,1,240)
    y[:240] *= fade
    y[-240:] *= fade[::-1]
    return y


def vorbis(path, data):
    # VBR mono, approximately 32-40 kbps. libsndfile uses the reference encoder.
    lib = C.CDLL(find_library('sndfile') or '/opt/homebrew/lib/libsndfile.dylib')
    class Info(C.Structure):
        _fields_ = [('frames',C.c_int64)] + [(k,C.c_int) for k in ('rate','channels','format','sections','seek')]
    info = Info(0,RATE,1,0x200060,0,0)
    lib.sf_open.argtypes = [C.c_char_p,C.c_int,C.POINTER(Info)]
    lib.sf_command.argtypes = [C.c_void_p,C.c_int,C.c_void_p,C.c_int]
    lib.sf_writef_float.argtypes = [C.c_void_p,C.c_void_p,C.c_int64]
    lib.sf_writef_float.restype = C.c_int64
    lib.sf_close.argtypes = [C.c_void_p]
    lib.sf_open.restype = C.c_void_p
    f = C.c_void_p(lib.sf_open(bytes(path),0x20,C.byref(info)))
    if not f.value:
        raise RuntimeError(path)
    try:
        quality = C.c_double(.02)
        if not lib.sf_command(f,0x1300,C.byref(quality),C.sizeof(quality)):
            raise RuntimeError("VBR unavailable")
        data = np.ascontiguousarray(data,np.float32)
        for off in range(0,len(data),4096):
            samples = data[off:off+4096]
            if lib.sf_writef_float(f,samples.ctypes.data,len(samples)) != len(samples):
                raise OSError(path)
    finally:
        lib.sf_close(f)


def render(path):
    name = path.stem
    base = Path('output/sound/retro')
    base.mkdir(parents=True,exist_ok=True)
    wav = base/(name+'.wav')
    ogg = Path('retro')/(name+'.ogg')
    ogg.parent.mkdir(exist_ok=True)
    signal = sp.check_output(['ffmpeg','-v','error','-i',path,'-f','f32le','-ar',str(RATE),'-ac','1','-'])
    signal = np.frombuffer(signal, '<f4').astype(float)
    if len(signal)%2:
        signal = np.pad(signal,(0,1))
    data = chip(signal,name)
    meter = sp.run(['ffmpeg','-hide_banner','-f','f32le','-ar',str(RATE),'-ac','1','-i','-','-af',
                    'ebur128=peak=true:framelog=verbose','-f','null','-'],input=data.astype('<f4').tobytes(),stderr=sp.PIPE,check=True)
    loudness = float(re.findall(rb'I:\s+(-?\d+\.\d+) LUFS',meter.stderr)[-1])
    target = -18.6 if name=="Ninety-Seconds-to-Ash" else -20
    data *= min(.89/np.max(np.abs(data)),10**((target-loudness)/20))
    with wave.open(str(wav),'wb') as w:
        w.setparams((1,2,RATE,0,'NONE',''))
        w.writeframes(np.rint(data*32767).astype('<i2').tobytes())
    vorbis(ogg,data)
    sp.run(['ffmpeg','-y','-v','error','-i',wav,'-c:a','libmp3lame','-b:a','64k','-metadata',
            'title='+name.replace('-',' '),'-metadata','album=Lanternfall 16-bit',wav.with_suffix('.mp3')],check=True)
    print(name, round(len(data)/RATE,2), 'sec',ogg.stat().st_size,'bytes', flush=True)


if __name__=='__main__':
    for source in sys.argv[1:]:
        render(Path(source))
