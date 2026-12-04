"""Compara tabelas de timing e capacitancias de celulas entre dois Liberty.
Uso: python3 compara_lib.py <lib_ref> <lib_novo> CEL1 [CEL2 ...]"""
import re, sys

def celulas(path, nomes):
    txt = open(path).read()
    out = {}
    for n in nomes:
        m = re.search(r'cell\s*\(\s*"?%s"?\s*\)\s*\{' % re.escape(n), txt)
        if not m:
            continue
        i, prof = m.end(), 1
        while prof:
            prof += {'{': 1, '}': -1}.get(txt[i], 0)
            i += 1
        out[n] = txt[m.end():i]
    return out

def dados(bloco):
    d = {}
    for pm in re.finditer(r'pin\s*\(\s*"?(\w+)"?\s*\)\s*\{', bloco):
        ini = pm.end(); prof = 1; i = ini
        while prof:
            prof += {'{': 1, '}': -1}.get(bloco[i], 0); i += 1
        pino = bloco[ini:i]
        cap = re.search(r'\n\s*capacitance\s*:\s*([\d.e+-]+)', pino)
        if cap:
            d[(pm.group(1), 'cap')] = [float(cap.group(1))]
        for tm in re.finditer(r'timing\s*\(\s*\)\s*\{', pino):
            j = tm.end(); prof = 1; k = j
            while prof:
                prof += {'{': 1, '}': -1}.get(pino[k], 0); k += 1
            t = pino[j:k]
            rel = re.search(r'related_pin\s*:\s*"?(\w+)"?', t).group(1)
            for tab in ('cell_rise', 'cell_fall', 'rise_transition', 'fall_transition'):
                vm = re.search(tab + r'\s*\([^)]*\)\s*\{.*?values\s*\((.*?)\)\s*;', t, re.S)
                if vm:
                    nums = [float(x) for x in re.findall(r'[-\d.]+(?:e[-+]?\d+)?', vm.group(1))]
                    d[(f'{rel}->{pm.group(1)}', tab)] = nums
    return d

ref, novo, nomes = sys.argv[1], sys.argv[2], sys.argv[3:]
R, N = celulas(ref, nomes), celulas(novo, nomes)
for c in nomes:
    if c not in N:
        print(c, ': nao caracterizada'); continue
    dr, dn = dados(R[c]), dados(N[c])
    print(f'== {c}')
    for k in sorted(dn):
        if k in dr and len(dr[k]) == len(dn[k]):
            erros = [100 * (b - a) / a for a, b in zip(dr[k], dn[k]) if a]
            print(f'  {k[0]:8s} {k[1]:16s} ref {[round(x,4) for x in dr[k]]}  liberate {[round(x,4) for x in dn[k]]}  dif max {max(erros, key=abs):+.1f}%')
