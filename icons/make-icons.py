"""Fathom icon files: the slate F with a magnitude-dip middle bar (same geometry as the design board)."""
import math, json, os, sys

T = {
    'default':   dict(tile='#152328', edge=None,      f='#ffffff', dip='#4fd1c1', screen=None),
    'light':     dict(tile='#f8f9f5', edge='#c3cbc1', f='#1c2b30', dip='#0d7a70', screen=None),
    'dark':      dict(tile='#182225', edge='#2f3f42', f='#dce8e5', dip='#4fd1c1', screen=None),
    'crt':       dict(tile='#1f2321', edge='#b7bcb0', f='#9dffa8', dip='#ffd24a', screen='#041a0b'),
    'terminal':  dict(tile='#14100a', edge='#54390d', f='#ffb52e', dip='#fff0c8', screen=None),
    'cyberpunk': dict(tile='#150a35', edge='#00f0ff', f='#e6f3ff', dip='#ff2a9d', screen=None),
    'steampunk': dict(tile='#35251a', edge='#d9a441', f='#f0dfba', dip='#d9a441', screen=None),
    'disney':    dict(tile='#ffffff', edge='#b6c7ee', f='#162a6b', dip='#1f5fd1', screen=None),
}

def rr(x, y, w, h, r):
    return (f"M{x+r:g} {y:g}H{x+w-r:g}A{r:g} {r:g} 0 0 1 {x+w:g} {y+r:g}V{y+h-r:g}A{r:g} {r:g} 0 0 1 {x+w-r:g} {y+h:g}"
            f"H{x+r:g}A{r:g} {r:g} 0 0 1 {x:g} {y+h-r:g}V{y+r:g}A{r:g} {r:g} 0 0 1 {x+r:g} {y:g}Z")

def ch(x, y, w, h, k):
    return f"M{x+k:g} {y:g}H{x+w:g}V{y+h-k:g}L{x+w-k:g} {y+h:g}H{x:g}V{y+k:g}Z"

def geom(tab):
    return (dict(fD='M14 9H52V20H26V55H14Z', x0=26, x1=52, xc=39, y=31.5, dp=13, w=4.4, sw=7) if tab else
            dict(fD='M17 12H48V20H25V52H17Z', x0=25, x1=48, xc=36.5, y=32, dp=11, w=3.6, sw=4.6))

def dip(g):
    n = 32
    P = [(g['x0'] + (g['x1'] - g['x0']) * k / n,) for k in range(n + 1)]
    P = [(x, g['y'] + g['dp'] * math.exp(-(((x - g['xc']) / g['w']) ** 2))) for (x,) in P]
    d = f"M{P[0][0]:.2f} {P[0][1]:.2f}"
    for k in range(n):
        p0, p1, p2, p3 = P[max(0, k - 1)], P[k], P[k + 1], P[min(n, k + 2)]
        d += (f"C{p1[0]+(p2[0]-p0[0])/6:.2f} {p1[1]+(p2[1]-p0[1])/6:.2f} "
              f"{p2[0]-(p3[0]-p1[0])/6:.2f} {p2[1]-(p3[1]-p1[1])/6:.2f} {p2[0]:.2f} {p2[1]:.2f}")
    return d

def svg(theme='default', tab=False, full=False, inset=0.0):
    """full: a full-bleed square (iOS and Android crop their own shape). inset: shrink the mark into a safe zone (0..1)."""
    c, g = T[theme], geom(tab)
    ew = 1.5 if c['edge'] and not full else 0
    i, r = ew / 2, (4 if tab else 7)
    if full: tile = f'<rect width="64" height="64" fill="{c["tile"]}"/>'
    elif theme == 'cyberpunk': tile = f'<path d="{ch(i, i, 64-2*i, 64-2*i, 8 if tab else 12)}" fill="{c["tile"]}"' + (f' stroke="{c["edge"]}" stroke-width="{ew}"' if ew else '') + '/>'
    else: tile = f'<path d="{rr(i, i, 64-2*i, 64-2*i, r)}" fill="{c["tile"]}"' + (f' stroke="{c["edge"]}" stroke-width="{ew}"' if ew else '') + '/>'
    screen = f'<path d="{rr(5, 5, 54, 54, 3)}" fill="{c["screen"]}"/>' if c['screen'] and not full else ''
    mark = (f'<path d="{g["fD"]}" fill="{c["f"]}"/>'
            f'<path d="{dip(g)}" fill="none" stroke="{c["dip"]}" stroke-width="{g["sw"]}" stroke-linecap="butt" stroke-linejoin="round"/>')
    if inset: s = 1 - inset; mark = f'<g transform="translate({32-32*s:g} {32-32*s:g}) scale({s:g})">{mark}</g>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">{tile}{screen}{mark}</svg>'

if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    files = {
        'fathom.svg': svg('default'),                          # the brand icon
        'fathom-tab.svg': svg('default', tab=True),            # heavier, for 16-32 px
        'fathom-full.svg': svg('default', full=True),          # full bleed: apple-touch-icon
        'fathom-maskable.svg': svg('default', full=True, inset=0.2),   # Android adaptive icon safe zone
    }
    for t in T:
        if t != 'default': files[f'fathom-tab-{t}.svg'] = svg(t, tab=True)
    for n, s in files.items(): open(os.path.join(out, n), 'w').write(s)
    # the tab icons, for the app to inline (one per theme)
    json.dump({t: svg(t, tab=True) for t in T}, open(os.path.join(out, 'tabicons.json'), 'w'))
    print('\n'.join(f'{n} {len(s)}' for n, s in files.items()))
