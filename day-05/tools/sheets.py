"""python3 tools/sheets.py <capture folder> <stdout log> <output folder>"""
from PIL import Image,ImageDraw
from pathlib import Path
import sys
source,log,out=map(Path,sys.argv[1:])
out.mkdir(exist_ok=True,parents=True)
rows=[x.split() for x in log.read_text().splitlines() if x.startswith("FRAME ")]
(out/'frames.tsv').write_text('\n'.join('\t'.join(x[1:]) for x in rows))
for key in ('run','roll','cut'):
    take=[]
    for r in rows:
        if r[6]!=key: continue
        if key!='cut' and any(v[7]==r[7] for v in take):continue
        take.append(r)
        if len(take)==12:break
    if key=='run':assert len(take)==12
    sheet=Image.new("RGB",(4*256,((len(take)+3)//4)*175),(12,20,34))
    for j,r in enumerate(take):
        im=Image.open(source/('n%04d.png'%int(r[1])))
        x=round(float(r[9])*im.width/480)
        y=round((270-float(r[10]))*im.height/270)
        assert 0<=x<im.width and 0<=y<im.height
        xx,yy=j%4*256,j//4*175
        sheet.paste(im.crop((x-210,y-170,x+210,y+76)).resize((256,150)),(xx,yy))
        ImageDraw.Draw(sheet).text((xx+5,yy+153),f'{key} {r[7]}   tick {r[4]}   age {r[11]}   stop {r[12]}',fill='#8eedcf')
    sheet.save(out/(key+'.png'))
