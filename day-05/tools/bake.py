"""Rebuild only runtime sprites in a deterministic nearest-filtered atlas."""
import subprocess, sys
from pathlib import Path
from PIL import Image
Path('.local').mkdir(exist_ok=True)
subprocess.run([sys.executable,'tools/forge.py'],check=True)
names=[s.split()[0] for s in Path('assets/poses.txt').read_text().splitlines()]
names+=['coin','dot','glow','gate','item0','item1','item2','item3']
sheet=Image.new('RGBA',(1024,1024))
lines=['','salt.png','size: 1024, 1024','format: RGBA8888','filter: Nearest, Nearest','repeat: none']
x=y=1
row=0
for name in names:
    im=Image.open('.local/sprites/'+name+'.png')
    w,h=im.size
    if x+w>=sheet.width:x=1;y+=row+2;row=0
    assert y+h<sheet.height
    sheet.paste(im,(x,y))
    lines += [name,'  rotate: false',f'  xy: {x}, {y}',f'  size: {w}, {h}',f'  orig: {w}, {h}','  offset: 0, 0','  index: -1']
    x+=w+2
    row=max(row,h)
sheet.save('assets/salt.png',optimize=True)
Path('assets/salt.atlas').write_text('\n'.join(lines)+'\n')
