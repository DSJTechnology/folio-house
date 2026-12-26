"""Arrange unretouched in-engine proof frames for quick side-by-side inspection."""
from pathlib import Path
import sys
sys.path.insert(0,"tools/house_lib")
from PIL import Image
out=Path("tools/dressing_work")
variants=sys.argv[1].split(",")
rows=sys.argv[2].split(",")
angles=sys.argv[3].split(",")
w=int(sys.argv[4]);h=round(w*9/16)
im=Image.new('RGB',(w*len(variants)*len(angles),h*len(rows)))
for y,i in enumerate(rows):
    for k,j in enumerate(angles):
        for m,s in enumerate(variants):
            with Image.open(out/f"{s}-{i}-{j}.jpg") as f:
                im.paste(f.resize((w,h),Image.Resampling.LANCZOS),(w*(k*len(variants)+m),y*h))
im.save(out/(sys.argv[5]+".jpg"),quality=94)
