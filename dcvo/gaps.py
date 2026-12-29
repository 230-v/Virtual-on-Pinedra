"""gaps.py NAME... [MIN_MS]: every stop of the picture of MIN_MS (120) or more in runs with PND_EVLOG (out/NAME.ev): frame, ms, from one render's start to the next"""
import sys,struct
m=120; ns=[]
for a in sys.argv[1:]:
    if a.isdigit(): m=int(a)
    else: ns.append(a)
for n in ns:
    d=open('out/%s.ev'%n,'rb').read(); d=d[:len(d)//12*12]; p=None; out=[]
    for f,us,w,arg in struct.iter_unpack('<IIHH',d):
        if w!=1: continue
        if p is not None and (us-p)%2**32>=m*1000: out.append((f,(us-p)%2**32//1000))
        p=us
    print(n,'%d stops, %.1f s together:'%(len(out),sum(x[1] for x in out)/1000),' '.join('%d:%d'%x for x in out))
