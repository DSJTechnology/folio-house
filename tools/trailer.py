"""Edit the named, isolated gameplay takes. Run from the FolioHouse root.
This edit uses only material from the Windows game and its own soundtrack.
Use the documented genre captures from film.gd, plus journey's matched plates.
"""
import json,sys,subprocess as sp
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
# Inputs are in seconds. All motion plays at 1x. No desktop or microphone.
cuts=[["atlas",3.48,7.36],["atlas",19.05,2.47],["atlas",23.49,2.62],["rumble",1.48,3.34],["work",1.55,3.95],["work",7.72,4.19],["pads",6.18,2.75],["thread",1.38,3.22],["pair",8.77,2.58],["reed",1.78,3.59],["reed",6.81,2.96],["thread",9.77,2.03],["rail",6.57,2.58],["hallway",2.53,3.39],["tour",19.93,2.71],["thread",13.2,2.02],["restore",0,4.45],["tour",27.54,2.54],["end",0,4.2]]
for row in cuts:
    if row[0] not in ('restore','end'): row[0]+='11'
root=Path('review')
def end_card():
    out=Image.new('RGB',(1600,900),'#102c26')
    d=ImageDraw.Draw(out)
    for i,ink in [(46,'#977c4f'),(52,'#645e40')]:
        d.rectangle((i,i,1599-i,899-i),outline=ink)
    for x in (52,1547):
        for y in (52,847):
            d.polygon([(x-7,y),(x,y-7),(x+7,y),(x,y+7)],fill='#d6b674')
    crest=Image.open('game/journal/crest.png').convert('RGBA').resize((192,186),Image.Resampling.LANCZOS)
    out.paste('#d6b674',(704,165,896,351),crest.getchannel('A'))
    def font(sz,it=False):return ImageFont.truetype('C:/Windows/Fonts/georgia'+('i' if it else '')+'.ttf',sz)
    d.text((800,445),'Folio House',font=font(132),fill='#fff0cb',anchor='mm')
    d.text((800,566),'A   R E S T O R A T I O N   J O U R N A L',font=font(26),fill='#dfc089',anchor='mm')
    d.line((650,640,950,640),fill='#a38d63',width=1)
    d.polygon([(793,640),(800,634),(807,640),(800,646)],fill='#ddbd73')
    d.text((800,708),'Eight rooms. 9,984 pieces. One keeper.',font=font(33,True),fill='#f3e6ca',anchor='mm')
    out.save(root/'title-plate.png')
def run(args):
    sp.run(['ffmpeg','-hide_banner','-v','error','-y','-filter_complex_threads','5',*args],check=True)
def static(name):
    return ['-loop','1','-framerate','30','-t','5.5','-i',str(name)]
end_card()
# Matched screenshots from the running game, for one short optical dissolve.
run([*static(root/'finish11/room7-before.jpg'),*static(root/'finish11/room7-after.jpg'),'-filter_complex',
    '[0:v]scale=1600:900,setsar=1,format=yuv444p[a];[1:v]scale=1600:900,setsar=1,format=yuv444p[b];[a][b]xfade=transition=fade:duration=1.12:offset=1.6',
    '-t','5.3','-an','-vcodec','libx264','-preset','veryfast','-crf','13','-pix_fmt','yuv420p',str(root/'restore.mp4')])
args=[]
graph=[]
timeline=[]
seconds=0
for i,(name,at,dur) in enumerate(cuts):
    nf=round(dur*30)
    t=nf/30
    timeline.append(f'{seconds:6.2f}   {name:12s}  {at:6.2f} to {at+t:6.2f} s')
    seconds+=t
    if name=='end':args+=static(root/'title-plate.png')
    else:args+=['-ss',str(at),'-threads','2','-t',str(t+.1),'-i',str(root/(name+'.mp4'))]
    vf='fps=30,scale=1600:900:in_range=auto:out_range=tv,setsar=1,format=yuv420p,trim=end_frame=%d,setpts=N/(30*TB)'%nf
    if i==0:vf+=',fade=t=in:d=0.27:start_frame=0'
    if name=='end':vf+=f',fade=in:d=0.42,fade=out:st={t-.61}:d=0.6'
    if i==len(cuts)-2:vf+=f',fade=out:st={t-.36}:d=0.35'
    graph.append(f'[{i}:v]{vf}[v{i}]')
    if name in ('end','restore'):
        graph.append(f'anullsrc=r=48000:cl=stereo,atrim=end_sample={nf*1600}[a{i}]')
    else:
        graph.append(f'[{i}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=end_sample={nf*1600},asetpts=PTS-STARTPTS,afade=t=in:d=0.075,afade=t=out:st={t-.095}:d=0.09[a{i}]')
n=len(cuts)
graph.append(''.join(f'[v{i}][a{i}]' for i in range(n))+f'concat=n={n}:v=1:a=1[movie][production]')
args+=['-i','recordings/loft.wav']
graph.append(f'[{n}:a]aresample=48000,atrim=duration={seconds},afade=t=in:d=0.27,afade=t=out:st={seconds-3.1}:d=2.65,volume=5.7dB[score]')
graph.append('[production]volume=2.6dB[fx];[fx][score]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.934:level=0:latency=1[stereo]')
(root/'cue-sheet.txt').write_text('\n'.join(timeline),encoding='utf8')
print('\n'.join(timeline),round(seconds,2))
run([*args,'-filter_complex',';'.join(graph),'-map','[movie]','-map','[stereo]','-r','30','-fps_mode','cfr','-c:v','libx264','-threads','10','-preset','fast','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','256k','-movflags','+faststart','-metadata','title=Folio House | Gameplay trailer','Folio House.mp4'])
