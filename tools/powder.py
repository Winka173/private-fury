"""Remix the project's existing cannon and blast recordings for the heavy guns."""
from pathlib import Path
import numpy as np
from scipy.io.wavfile import read, write
from scipy.signal import butter, sosfilt, resample_poly

art = Path(__file__).resolve().parents[1] / 'game' / 'art'
hz = 48000

def take(name):
    sample_rate, data = read(art / (name + '.wav'))
    assert sample_rate == hz
    signal = data.astype(float) / 32768
    first = np.flatnonzero(abs(signal).max(axis=1) > .042)[0]
    return signal[max(first - 230, 0):]

def band(x, lo, hi):
    return sosfilt(butter(3, [lo,hi], 'band', fs=hz, output='sos'), x, axis=0)

def mix(name, layers, length, gain):
    y = np.zeros((round(length*hz),2))
    for t, weight, source in layers:
        start = round(hz*t)
        n = min(len(y)-start, len(source))
        y[start:start+n] += source[:n]*weight
    y = np.tanh(gain*y)
    y[:96] *= np.linspace(0,1,96)[:,None]
    y[-9600:] *= np.linspace(1,0,9600)[:,None]
    write(art / (name+'.wav'),hz,(y * 28000).astype('<i2'))

gun, salvo, wreck = [take(n) for n in ['cannon','salvo','wreck']]
body = resample_poly(salvo, 7, 5, axis=0)
punch = band(body, 44, 260)
tail = band(resample_poly(wreck, 5, 4, axis=0), 38, 450)
mix('broadside34', [(0,1.05,gun),(.009,.78,body),(.017,1.1,punch),
     (.125,.33,tail),(.216,.24,body[:,::-1]),(.415,.14,punch)], 2.08, 1.96)
mix('rupture34', [(0,.8,wreck),(.018,1.14,tail),(.47,.39,punch[:,::-1]),
     (.91,.24,tail)], 3.7, 1.53)

