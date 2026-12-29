"""pgo_cmp.py A B SCENE...: two builds on the same scenes (out/A_SCENE_N.ev, .work, .log; N the run). A picture's time: from one STARTRENDER to the next (PND_EVLOG's
event 1): late = 25 ms or more, a V-blank missed. PND_WORK's lines miss waits in this game: only the work is taken from them. Loads and the slow motion at a
knockout (the game's own) are in both builds' numbers; "long" is over 200 ms"""
import sys,glob,struct,re
a,b=sys.argv[1:3]
def pc(v,q): v=sorted(v); return v[min(len(v)-1,int(len(v)*q))]
R={'video':(1200,5500),'demo':(6000,9**9)}
def one(f,lo,hi):
    ev=[(n,us) for n,us,w,_ in struct.iter_unpack('<IIHH',open(f,'rb').read()) if w==1]
    return [((q[1]-p[1])&0xFFFFFFFF)/1e3 for p,q in zip(ev,ev[1:]) if lo<=p[0]<hi]
for s in sys.argv[3:]:
    lo,hi=R.get(s,(2600 if s in('vs','tr') else 1750,9**9)); print(s); src='demo' if s=='video' else s
    for x in (a,b):
        al=[]; aw=[]
        for f in sorted(glob.glob('out/%s_%s_[0-9].ev'%(x,src))):
            t=one(f,lo,hi); L=open(f[:-2]+'log').read()
            g=[float(m[1]) for m in re.finditer(r'frames (\d+): [\d.]+ fps, game thread ([\d.]+)',L) for m in [(m[1],m[2])] if lo<int(m[0])<=hi]
            w=[] if s=='video' else [w/1e3 for n,w,z in (map(int,l.split()) for l in open(f[:-2]+'work')) if lo<=n<hi and w>4000]
            if not t: print('  ',x,f,'nothing'); continue
            al+=t; aw+=w
            print('  %-5s run %s %5d pictures, %.1f fps | work mean %5.2f%s | picture 99%% %5.1f, late %5.2f %%, worst under 200 ms %5.1f, long %d (%.0f)'%(x,f[-4],len(t),1000*len(t)/sum(t),sum(g)/len(g) if g else 0,
              ', median %5.2f, 90%% %5.2f'%(pc(w,.5),pc(w,.9)) if w else '',pc(t,.99),100*sum(q>=25 for q in t)/len(t),max(q for q in t if q<200),sum(q>=200 for q in t),max(t)))
        if al: print('  %-5s ALL   %5d pictures, %.1f fps | %s late %5.2f %%'%(x,len(al),1000*len(al)/sum(al),'work median %.2f, 90%% %.2f, 99%% %.2f |'%(pc(aw,.5),pc(aw,.9),pc(aw,.99)) if aw else '',100*sum(q>=25 for q in al)/len(al)))
