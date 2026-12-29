"""film.py NAME...: the film's new pictures a second in runs with PND_EVLOG (out/NAME.ev): a DMA to texture memory of 192 KB or more each. The film's own rate: 29.97.
Not the pictures drawn: those come 60 a second, the same one over and over (2026-12-29: 59.5 drawn, 6.6 new)"""
import sys,struct,collections,bisect
for n in sys.argv[1:]:
    d=open('out/%s.ev'%n,'rb').read(); E=[e for e in struct.iter_unpack('<IIHH',d[:len(d)//12*12]) if 1000<=e[0]<5900]
    u=[e[1]/1000 for e in E if e[2]==4 and e[3]>=0xC0]; v=[e[1]/1000 for e in E if e[2]==14]
    k=[bisect.bisect(v,x) for x in u]; g=collections.Counter(b-a for a,b in zip(k,k[1:]))
    print(n,'%d new pictures in %.1f s, %.1f a second; V-blanks from one to the next:'%(len(u),(u[-1]-u[0])/1000,1000*len(u)/(u[-1]-u[0])),dict(sorted(g.items())))
