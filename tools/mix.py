"""Edit the Sound source takes in recordings. Run from the project directory."""
import subprocess as sp
from pathlib import Path
out=Path("game/foley")
out.mkdir(exist_ok=True)
def trim(src,stem,a,b,fx,ext='wav'):
    sp.run(['ffmpeg','-loglevel','error','-y','-ss',str(a),'-t',str(b-a),'-i',f'recordings/{src}.wav','-af',fx,'-ac','1' if ext=='wav' else '2',str(out/f'{stem}.{ext}')],check=True)
for source,stem,takes in [
 ('door','oak',[(1.28,3.28,5)]),
 ('door','latch',[(6.88,7.81,-4)]),
 ('wheels','roll',[(.5,2.35,2),(2.51,4.14,2),(4.75,6.92,3)]),
 ('wheels','brake',[(7.11,7.73,-4)]),
 ('books','heavy',[(.44,1.13,1),(4.69,5.36,-1)]),
 ('books','slide',[(2.15,2.73,10),(6.44,7.12,8)]),
 ('paper','page',[(.39,1.15,13),(1.43,2.39,10),(4.33,5.22,12),(5.87,6.45,0)]),
 ('dice','die',[(.08,.94,-4),(4.09,4.88,-6)]),
 ('steps','step',[(.39,1.01,5),(1.31,1.92,9),(2.21,2.92,12),(3.85,4.37,8),(4.71,5.34,8),(6.49,7.08,4)]),
 ('cloth','yarn',[(.69,1.69,10),(2.04,2.9,-7),(3.11,3.72,15),(3.81,4.7,-6)]),
 ('drawer','open',[(.37,1.55,-4)]),
 ('drawer','close',[(3.95,5.46,-7)])]:
    for i,(a,b,db) in enumerate(takes):
        trim(source,stem+str(i),a,b,f'highpass=f=55,volume={db}dB,afade=t=in:d=0.006,afade=t=out:st={b-a-.075}:d=.07'.replace('d=.07','d=0.07'))
trim('clockwork','pendulum',4.45,29.45,'volume=2dB,afade=t=in:d=0.1,afade=t=out:st=24.83:d=0.17','ogg')
for src,len_,db in [('loft',119,3),('night',116,1.75),('tide',96,0),('hearth',25,17),('rain',33,9)]:
    trim(src,src,0,len_,f'volume={db}dB,afade=t=in:d=0.12,afade=t=out:st={len_-1}:d=1','ogg')
