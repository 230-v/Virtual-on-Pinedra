"""shots.py NAME [COLUMNS]: the MiSTer's pictures of a run (out/NAME/vr2shot_*.raw) as one sheet, out/NAME.png"""
import sys,glob,re
from PIL import Image
n=sys.argv[1]; c=int(sys.argv[2]) if len(sys.argv)>2 else 3
f=sorted(glob.glob('out/%s/vr2shot_*.raw'%n),key=lambda x:int(re.findall(r'(\d+)\.raw',x)[0]))
S=Image.new('RGB',(640*c,480*((len(f)+c-1)//c)))
for i,x in enumerate(f): S.paste(Image.frombuffer('RGB',(640,480),open(x,'rb').read(),'raw','BGRX',0,1),(i%c*640,i//c*480))
S.save('out/%s.png'%n)
