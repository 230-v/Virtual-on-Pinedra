"""samecode.py: the arcade's functions (tr/res.txt, tr/res.bin at 0C020000) looked for in the Dreamcast program (dcvo/tr/res.bin at 8C010000): by their opcodes, the
literals' and far branches' displacements and immediates left out where they may differ. ADDRESS... : only those (arcade), with how much is the same"""
import sys,struct,difflib
T='dcvo'
A=open('tr/res.bin','rb').read(); D=open(T+'/tr/res.bin','rb').read(); AB=0x0C020000; DB=0x8C010000
def ops(b,o,n): return [struct.unpack_from('<H',b,o+2*i)[0] for i in range(n) if o+2*i+2<=len(b)]
def norm(x):
    h=x>>12
    if h in(0xA,0xB): return x&0xF000
    if h in(9,0xD): return x&0xFF00
    return x
def funcs(p,base):
    r=[]
    for l in open(p):
        w=l.split()
        if w and w[0]=='F': r.append((int(w[1],16)&0x1FFFFFFF|(base&0xE0000000),int(w[2])))
    return r
fa=dict(funcs('tr/res.txt',AB)); fd=funcs(T+'/tr/res.txt',DB)
nd=[(a,n,[norm(x) for x in ops(D,a-DB,n//2)]) for a,n in fd]
if len(sys.argv)>1:
    for s in sys.argv[1:]:
        a=int(s,16); n=fa.get(a) or 0x100; q=[norm(x) for x in ops(A,a-AB,n//2)]
        best=sorted(((difflib.SequenceMatcher(None,q,c,False).ratio(),d,m) for d,m,c in nd if 0.4<m/max(n,1)<2.5),reverse=True)[:2]
        print('%08x %5d bytes: '%(a,n)+'  '.join('%08x %d bytes %.1f %%'%(d,m,100*r) for r,d,m in best))
