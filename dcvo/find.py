"""find.py [FIRST LAST]: 16-bit values in out/von_ram_N.bin (VON_DUMP) that only go down in a round, twice or more; and the commonest distances between two of them"""
import glob,array,sys
from collections import Counter
fs=sorted(glob.glob('out/von_ram_*.bin'),key=lambda f:int(f.split('_')[-1][:-4])); N=[int(f.split('_')[-1][:-4]) for f in fs]; print(N)
D=[array.array('h',open(f,'rb').read()) for f in fs]; lo,hi=(int(sys.argv[1]),int(sys.argv[2])) if len(sys.argv)>2 else (N[1],N[11])
u=[d for n,d in zip(N,D) if lo<=n<=hi]
L=[i for i in range(0x80000,len(u[0])) if 200<u[0][i]<=20000 and u[0][i]>u[-1][i]>=0]
for p,q in zip(u,u[1:]): L=[i for i in L if q[i]<=p[i]]
L=[i for i in L if sum(q[i]<p[i] for p,q in zip(u,u[1:]))>=2]
c=Counter((b-a)*2 for a in L for b in L if 0x400<=(b-a)*2<=0x3000) if len(L)<3000 else {}
print(len(L),'values; distances',[(hex(k),v) for k,v in c.most_common(8)] if c else '')
for i in L[:70]: print(hex(0x8c000000+2*i),[d[i] for d in D])
