"""Original 1:1 pixel layers. All coordinates are art pixels."""
from PIL import Image,ImageDraw,ImageColor
from pathlib import Path
from math import *
import random
rng=random.Random(18731)
R=rng.randint
out=Path('.local/sprites');out.mkdir(exist_ok=True)
def canvas(w,h):
 global im,d
 im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im)
def col(c):return '#'+c if isinstance(c,str) else c
def mix(a,b,t):return tuple(int(x+(y-x)*max(0,min(1,t))) for x,y in zip(ImageColor.getrgb('#'+a),ImageColor.getrgb('#'+b)))
def rect(x,y,u,v,c):d.rectangle((int(x),int(y),int(u),int(v)),fill=col(c))
def line(a,b,c,w=1):d.line([tuple(map(int,a)),tuple(map(int,b))],fill=col(c),width=w)
def poly(p,c):d.polygon([tuple(map(int,t)) for t in p],fill=col(c))
def disk(x,y,r,c):d.ellipse((int(x-r),int(y-r),int(x+r),int(y+r)),fill=col(c))
def save(name):im.save(out/(name+'.png'))
ink='0b1020';dark='161d31';steel='42556a';gold='e39749';bone='f9e6bc';red='ff5260';jade='48ccb7'
canvas(1,1);rect(0,0,0,0,'ffffff');save('dot')
canvas(120,120)
for j in range(120):
 for i in range(120):im.putpixel((i,j),(255,255,255,int(max(0,1-hypot(i-60,j-60)/60)**2*255)))
save('glow')
for k,(a,b,c,accent) in enumerate([('101426','386778','ebbd7a','55bdb9'),('241535','725188','ffd4a2','b7a0e8')]):
 canvas(480,270)
 for y in range(270):
  t=y/200
  line((0,y),(480,y),mix(a,b,t*1.5) if t<.69 else mix(b,c,(t-.69)*2.8))
 for j in range(35):
  x=R(-50,470);y=R(25,145)
  for n in range(4):line((x,y+n*2),(x+R(15,76),y+n*2),mix(a,b,min(.95,y/156+.13)))
 for j in range(24):
  x=R(0,480);h=R(93,169);w=R(6,23)
  shade=mix(a,b,R(4,8)/10)
  rect(x-w,h,x+w,220,shade);poly([(x-w-3,h),(x,h-w*2),(x+w+3,h)],shade)
  line((x,h-2*w-10),(x,h),shade,2)
  for i in range(x-w+3,x+w-1,5):rect(i,h+6,i+1,h+R(10,27),c)
 for y in range(201,270):line((0,y),(480,y),mix(b,a,(y-201)/53))
 for i in range(420):
  x=R(0,475);y=R(201,263);line((x,y),(x+R(2,27),y),mix(b,c,R(1,9)/10) if abs(x-300)<(y-185) else mix(a,b,R(1,9)/10))
 save('haze'+str(k))
 canvas(480,320)
 for x,w in [(5,76),(157,115),(393,86)]:
  for side in (-1,1):
   u=x+side*w
   rect(u-12,0,u+12,320,a)
   for y in range(0,320,13):
    rect(u-11,y,u+9,y+11,mix(a,b,R(1,4)/10));line((u+10,y),(u+10,y+11),b)
   for y in (105,116,252):rect(u-18,y,u+18,y+6,a)
  for n in range(29):
   def pt(i,r):return (x+r*cos(i*pi/29),116-r*sin(i*pi/29))
   poly([pt(n,w-9),pt(n,w+16),pt(n+1,w+16),pt(n+1,w-9)],mix(a,b,R(1,5)/10))
   line(pt(n,w-9),pt(n+1,w-9),b);line(pt(n,w-9),pt(n,w+15),a)
  for dx in [-42,-30,29,44]:
   line((x+dx,0),(x+dx,320),mix(a,b,.55),2)
 for y in range(32):
  rect(0,y*2,480,y*2+1,mix(a,b,.18) + (max(0,245-y*8),))
 for x in range(0,480,12):
  h=R(235,300);rect(x,h,x+12,320,a)
  for z in range(R(0,4)):rect(x+3+z*3,h+4,x+4+z*3,h+13,c)
 save('vault'+str(k))
canvas(224,264)
for s in [-1,1]:
 for j in range(17):
  x=112+s*38;d.ellipse((x-6,j*7-4,x+6,j*7+6),outline='#101426',width=3)
rect(41,54,183,68,'111b2b');rect(38,51,186,55,'b87140')
for x in range(44,186,18):disk(x,61,3,gold)
for y in range(70,208):
 r=int(48+max(0,y-131)**2*.0084-22*max(0,(97-y)/27)**2)
 for x in range(-r,r+1):
  f=.45+.3*cos(x/r*6+2.7)+.15*sin(x*.13)+R(-1,1)*.025
  if y in (73,78,94,105,159,167,191,200,204):f+=.37
  if (y%7==0 and 105<y<143) or y in (80,96,98,107,169,193):f*=.64
  im.putpixel((x+112,y),mix('172636','cc8240',round(f*7)/7))
d.ellipse((15,195,209,221),fill='#101426',outline='#edac53',width=3)
for j in range(6):
 x=66+j*18;line((x,112),(x,146),'503946',3)
 poly([(x-5,127),(x,120),(x+5,127),(x,134)],'fcd481')
crack=[(111,77),(123,99),(101,128),(121,159),(102,177),(90,213)]
for i in range(len(crack)-1):
 line(crack[i],crack[i+1],'ffcf7e',6+i*4);line(crack[i],crack[i+1],'172739',4+i*4)
for x in (93,106):line((x,172),(x,250),'152535',2)
for y in range(180,249,6):line((93,y),(106,y),'cd9b57')
save('bell')
for k in range(4):
 canvas(64,32)
 rect(0,2,63,31,ink)
 for j in range(3):
  for i in range(-9*(j%2),64,17):
   rect(i,4+j*9,i+15,11+j*9,mix(ink,steel,R(4,9)/10-j*.16))
   line((i+1,4+j*9),(i+13,4+j*9),steel if j==0 else dark)
 for i in range(0,64,8):
  rect(i,0,i+6,R(2,4),'61928c');line((i,0),(i+6,0),bone)
  for j in range(R(1,4)):
   x=i+R(0,6);line((x,2),(x,R(3,14)),'2b6868')
 save('rock'+str(k))
canvas(64,16)
for x in range(0,64,8):
 rect(x,0,x+6,10,'905440');line((x,0),(x+6,0),'ffce83');rect(x+3,4,x+4,5,ink)
rect(0,9,63,12,'462e34');save('plank')
canvas(23,72)
for x in range(0,22,6):rect(x,0,x+4,71,'733842');line((x,0),(x,71),gold)
for y in [4,31,60]:
 rect(0,y,22,y+6,steel);line((0,y),(22,y),bone)
 for x in (3,19):disk(x,y+3,1,gold)
save('gate')
canvas(14,18);disk(7,9,6,gold);disk(7,9,4,'aa592e');poly([(7,3),(10,9),(7,15),(4,9)],bone);save('coin')
canvas(24,18);rect(1,2,22,17,ink);rect(2,3,21,15,'944735')
for i in (3,18):rect(i,2,i+1,15,gold)
rect(1,7,22,9,gold);rect(10,6,13,12,bone);save('chest')
for k in range(4):
 canvas(64,32)
 if k==0:
  line((2,16),(22,16),'592c35',4)
  for i in range(2,16,3):line((i,14),(i+1,17),gold)
  poly([(13,12),(45,12),(62,8),(57,17),(46,20),(14,20)],'264260')
  poly([(14,13),(43,13),(62,8),(55,16),(46,18),(14,18)],'5a9eaf')
  poly([(14,17),(47,16),(62,8),(56,17),(46,19),(14,19)],'c7ffff')
  line((20,14),(45,14),'165167');line((20,15),(35,15),jade)
  for i in (23,29,35):line((i,14),(i+2,17),bone)
  line((12,8),(12,23),'873b28',4);line((13,8),(13,23),gold,2)
  disk(13,16,4,ink);disk(13,16,3,gold);disk(13,16,2,'2b7178');disk(14,15,1,bone)
 if k==1:
  disk(30,16,15,gold);disk(30,16,12,steel);disk(30,16,8,'288280');disk(30,16,4,bone)
 if k==2:
  for s in (-1,1):
   line((32,16),(21,16+s*15),bone,3);line((21,16+s*15),(15,16),gold)
  line((9,16),(51,16),jade);poly([(48,13),(56,16),(48,19)],bone)
 if k==3:
  line((0,16),(51,16),gold,4);rect(39,1,58,30,steel);rect(43,3,54,27,'996043')
  for y in (2,25):rect(37,y,60,y+4,bone)
  disk(49,16,4,gold)
 save('item'+str(k))
# Articulated diver. Foot origin (32,55), attack sockets exported per frame.
sockets=[]
clips=dict(idle=10,run=12,jump=5,fall=4,flip=8,roll=11,cut=8,rise=9,finish=11,air=8,maul=14,bow=9,guard=7,dive=6,climb=8,heal=10,hit=5,dead=14)
for clip,count in clips.items():
 for i in range(count):
  canvas(64,64)
  t=i/(count-1);q=2*pi*i/count
  roll=clip in ('roll','flip');run=clip=='run';strike=clip in ('cut','rise','finish','air','maul')
  lean=6 if run else 3
  low=0;rot=0
  if roll:rot=t*2*pi;low=9 if clip=='roll' else 0
  if clip=='dead':rot=-1.52*t;low=12*t
  if clip=='hit':lean=-6+9*t
  if clip=='guard':low=4*t
  if strike:lean=-3+13*sin(t*pi*.86)**3;low=4*sin(pi*t)**2
  bob=round(1.7*sin(q)) if clip=='idle' else round(2*cos(q*2)) if run else 0
  def pt(x,y):
   return (round(32+x*cos(rot)-y*sin(rot)),round(38+low+x*sin(rot)+y*cos(rot)))
  def limb(points,c,w):
   for j in range(len(points)-1):
    line(points[j],points[j+1],ink,w+2)
   for j in range(len(points)-1):line(points[j],points[j+1],c,w)
  hip=pt(0,1+bob);neck=pt(lean,-10+bob)
  for s in (-1,1):
   a=sin(q)*s if run else s*.42
   h=17-low
   knee=pt(4+a*7,8+bob);foot=pt(a*12,h-(max(0,s*cos(q))*9 if run else 0))
   if roll:knee=pt(8,-2+s*4);foot=pt(-4+s*4,7)
   if clip in ('jump','fall','air','climb','dive'):
    knee=pt(7*s+3,4+s*sin(q)*3);foot=pt(7*s-3,11+4*s*cos(q))
   if clip=='dead':foot=pt(4*s,17)
   limb([hip,knee,foot],'3e5267' if s==1 else '223149',5)
   line(knee,foot,'162038',4)
   line((knee[0]+2,knee[1]),(foot[0]+2,foot[1]-1),'758699' if s==1 else steel)
   disk(*knee,2,'a7603b' if s==1 else steel)
   line((foot[0]-1,foot[1]-1),(foot[0]+5,foot[1]-1),ink,3)
   line((foot[0],foot[1]),(foot[0]+5,foot[1]),'d69357')
  limb([neck,pt(-6,-1+bob),pt(-7,3+bob)],steel,4)
  # Tattered mantle, engraved brigandine and salt-glass visor
  for n in range(4):
   prev=neck
   for j in range(1,11):
    u=pt(lean-j*(2.5 if run or strike else 1.87)+n,-9+bob+sin(q+j*.61+n*.22)*j*.32+j*((.31 if run else 1.17)+n*.32))
    line(prev,u,['f69761','d84837','953043','481d3b'][n],2 if j>=8 else 4);prev=u
  limb([hip,neck],'15445c',10)
  line(pt(4,1+bob),pt(lean+4,-10+bob),'57c4bf',2)
  for n in range(3):
   line(pt(-4+n,-1-3*n+bob),pt(4+n,-3-3*n+bob),ink,2)
   line(pt(-1+n,-1-3*n+bob),pt(4+n,-3-3*n+bob),'5ca6b7')
  line(pt(-6,1+bob),pt(6,1+bob),'572736',3)
  line(pt(-4,0+bob),pt(5,0+bob),gold)
  disk(*pt(2,1+bob),1,bone)
  a,b=pt(lean-6,-6+bob)
  for z,c in [(6,ink),(5,'924336'),(4,'ed9253'),(3,'344360'),(2,'192338')]:disk(a,b,z,c)
  line((a-2,b-4),(a+2,b-4),bone)
  a,b=pt(lean,-15+bob)
  disk(a,b,8,ink);disk(a,b-1,7,'22304c');disk(a,b-2,6,'43687a')
  line((a-5,b-4),(a-1,b-7),'84c8c0',2)
  line((a-2,b-7),(a+3,b-7),bone)
  poly([(a-6,b-4),(a+7,b-5),(a+8,b),(a+5,b+5),(a-3,b+6)],'652832')
  poly([(a-5,b-4),(a+7,b-5),(a+7,b-1),(a+5,b+4),(a-1,b+4)],'d07a3d')
  line((a-3,b-3),(a+7,b-5),'ffe193')
  poly([(a,b-2),(a+8,b-3),(a+6,b+1),(a+2,b+2)],ink)
  line((a+3,b-1),(a+7,b-2),'8ffff0',2)
  line((a+6,b-2),(a+8,b-2),'fffeda')
  for j in range(3):line((a+1+j*2,b+2),(a+j*2,b+4),ink)
  disk(a-5,b,3,ink);disk(a-5,b,2,'bb613a');disk(a-5,b,1,'ffce72')
  line((a-7,b+5),(a+3,b+6),'81213a',3);line((a-5,b+4),(a+4,b+5),'ff8549')
  reach=8;sy=-4;ang=-25
  if run:reach=7-6*sin(q);sy=-3+4*sin(q)
  if strike:
   phase=min(1,max(0,(t-.15)/.48));reach=-5+22*phase-6*max(0,t-.65)
   ang=146-208*phase
   if clip=='rise':ang=-75+144*phase
   if clip=='maul':ang=135-171*phase
   sy=-10-6*sin(t*pi*2)+ (5 if clip=='cut' else 0)
  if clip=='bow':reach=8+6*t;sy=-9;ang=0
  if clip=='guard':reach=10+4*t;sy=-8;ang=0
  if clip=='climb':reach=5;sy=-12+9*cos(q)
  if clip=='heal':reach=9;sy=-2-10*sin(t*pi)
  if clip=='dive':ang=-90;reach=6;sy=4
  if roll:reach=6;sy=-3
  hand=pt(reach,sy+bob)
  limb([neck,pt((lean+reach)/2-3,sy+2+bob),hand],'40667c',4)
  disk(*hand,4,ink);disk(*hand,3,'bc693a');line((hand[0]-2,hand[1]-2),(hand[0]+2,hand[1]-2),bone)
  name=clip+chr(65+i);save(name);sockets.append(f'{name} {hand[0]-32} {55-hand[1]} {ang:.2f}')
Path('assets/poses.txt').write_text('\n'.join(sockets))
for k in range(6):
 for i in range(8):
  canvas(64,64)
  dy=[0,1,0,-1,3,5,1,7][i]
  c=['d4964c','62b8b2','9596ad','cc6481','d56141','8585df'][k]
  if k==3:
   for s in (-1,1):
    poly([(32,33),(32+s*29,12+dy*3),(32+s*15,39),(32+s*22,49)],'503158')
    line((32,33),(32+s*29,12+dy*3),c,3)
   disk(32,34,10,ink);disk(32,33,6,red);disk(32,31,3,bone)
   poly([(27,42),(36,42),(32,58)],gold)
  else:
   for s in (-1,1):
    foot=32+s*(8+int(3*sin(i*pi/2)))
    line((32,39),(foot,57),ink,7);line((foot-2,57),(foot+5,57),c,2)
   poly([(18,26+dy),(35,20+dy),(45,27+dy),(39,41+dy),(14,51+dy)],ink)
   for j in range(4):line((22,27+dy+j*5),(38,24+dy+j*5),c,2)
   disk(32,19+dy,10,ink);rect(23,16+dy,41,20+dy,c);rect(34,21+dy,41,23+dy,red)
   if k==1:
    poly([(18,28+dy),(27,5+dy),(45,13+dy),(22,18+dy)],'28576a')
    rect(43,27-dy,55,43-dy,ink);rect(46,29-dy,52,40-dy,gold);rect(48,31-dy,50,37-dy,bone)
   if k in (2,4,5):
    for x in [18,43]:
     disk(x,28+dy,11,ink);disk(x,27+dy,9,c);disk(x,27+dy,6,'343451');disk(x,26+dy,3,gold)
    line((40,41),(50,16+dy*4),gold,4);rect(43,8+dy*4,60,21+dy*4,c)
    if k==5:
     for x in range(16,54,8):poly([(x,19),(x+3,0),(x+7,17)],gold)
   if k==0:
    line((5,36),(60,31+dy),gold,3);poly([(53,29+dy),(63,31+dy),(53,34+dy)],bone)
  save('foe'+str(k)+chr(65+i))
