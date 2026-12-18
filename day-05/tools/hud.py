"""Generate the HUD atlas from Google Fonts Arimo variable TTF."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import sys
font=ImageFont.truetype(sys.argv[1],30)
font.set_variation_by_axes([700])
chars=list(range(32,127))+list(range(1040,1104))+[1025,1105,183,215,8212]
atlas=Image.new("RGBA",(1024,512),(255,255,255,0))
draw=ImageDraw.Draw(atlas)
lines=['info face="Arimo Bold" size=30 padding=0,0,0,0 spacing=1,1',
       'common lineHeight=40 base=31 scaleW=1024 scaleH=512 pages=1 packed=0',
       'page id=0 file="hud.png"',f'chars count={len(chars)}']
for i,c in enumerate(chars):
    x,y=i%24*42,i//24*44
    draw.text((x+1,y+31),chr(c),font=font,anchor='ls',fill='white')
    advance=round(font.getlength(chr(c)))
    lines.append(f'char id={c} x={x} y={y} width=41 height=43 xoffset=0 yoffset=0 xadvance={advance} page=0 chnl=0')
atlas.save("assets/hud.png")
Path("assets/hud.fnt").write_text("\n".join(lines)+"\n")
