# Review contact sheet only, original shots remain untouched.
from PIL import Image,ImageOps,ImageDraw
from pathlib import Path
import sys
r=Path('review')
im=Image.new('RGB',(1440,450),'#19231f')
for i,name in enumerate(['target.png',sys.argv[1]+'.jpg',sys.argv[2]+'.jpg']):
 p=Image.open(r/name).convert('RGB')
 im.paste(ImageOps.fit(p,(478,266)) if i else ImageOps.contain(p,(478,266)),(i*480,0 if i else 25))
 im.paste(ImageOps.grayscale(ImageOps.contain(p,(338,160))).convert('RGB'),(i*480+71,288))
 ImageDraw.Draw(im).text((i*480+12,268),name)
im.save(r/(sys.argv[2]+'-compare.jpg'),quality=90)
