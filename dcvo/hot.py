"""hot.py PROF.bin [FROM [TO]]: where the game thread's time goes in those frames (PND_PROF on the MiSTer; out/arm.nm of the same build)"""
import sys,struct,bisect,collections
fr=int(sys.argv[2]) if len(sys.argv)>2 else 1600; to=int(sys.argv[3]) if len(sys.argv)>3 else 1<<29
L=[l.split() for l in open('out/arm.nm')]; L=[(int(x[0],16)&~1,x[2]) for x in L if len(x)==3 and x[1] in 'tTwW' and not x[2].startswith('$')]; A=[x[0] for x in L]
c=collections.Counter(); frames=set(); w=0
for pc,f,t,lr in struct.iter_unpack('<4I',open(sys.argv[1],'rb').read()):
    n=f&0x3FFFFFFF
    if not f>>31 or not fr<=n<to: continue
    frames.add(n)
    pass
    i=bisect.bisect(A,pc)-1; c[L[i][1] if 0<=i and pc<0x20000000 else 'libc/kernel %x'%(pc>>12)]+=1
N=len(frames); T=sum(c.values()); print('%d frames, %.2f ms a frame at work, %.2f waiting'%(N,T/N,w/N))
for k,v in c.most_common(45): print('%6.2f ms %5.1f %%  %s'%(v/N,100*v/T,k))
