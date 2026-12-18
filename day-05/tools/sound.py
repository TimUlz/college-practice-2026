import math,wave,array,random
random.seed(5)
S=22050
def tone(f,t):return math.sin(6.283185*f*t)
def score(t):
 n=int(t*4);a=t*4-n;b=t%.5
 root=[55,41.203,65.406,49][n//16%4]
 key=root*4*2**([0,7,12,15,19,15,10,7,0,3,7,14,12,10,7,3][n%16]/12)
 melody=(tone(key,t)+.25*tone(key*2,t))*math.exp(-4*a)*.15
 bass=.19*tone(root,b)*math.exp(-2*b)+.09*tone(root*2,b)*math.exp(-2*b)
 kick=.48*tone(52+85*math.exp(-34*b),b)*math.exp(-16*b)
 hat=random.uniform(-1,1)*(.18 if n%4==2 else .06)*math.exp(-a*16)
 return (bass+kick+hat+melody)*min(t*10,1,(16-t)*10)
def save(name,dur,fn):
 with wave.open('assets/'+name+'.wav','wb') as w:
  w.setparams((1,2,S,0,'NONE',''))
  w.writeframes(array.array('h',(int(26000*fn(i/S)*(1-i/S/dur if name!='pulse' else .7)) for i in range(int(S*dur)))).tobytes())
save('pulse',16,score)
save('chime',.26,lambda t:.43*tone(987 if t<.08 else 1480,t))
save('leap',.22,lambda t:.26*tone(245+780*t,t))
save('blast',.26,lambda t:.38*tone(320-570*t,t)+random.uniform(-.24,.24))
save('hurt',.4,lambda t:.45*tone(168-206*t,t))
save('slash',.19,lambda t:.26*random.uniform(-1,1)*math.sin(t*16)+.24*tone(740-1650*t,t))
def ring(t,f):return sum(tone(f*r,t)*exp(-t*decay)*vol for r,decay,vol in [(1,3,.32),(2.03,5,.18),(3.1,8,.12),(5.4,11,.06)])
from math import exp
save('parry',.72,lambda t:ring(t,782))
save('iron',.31,lambda t:ring(t,213)+random.uniform(-.12,.12)*exp(-12*t))
save('bell',1.8,lambda t:ring(t,124))
save('water',.44,lambda t:tone(220+650*t,t)*.22+random.uniform(-.08,.08))
save('tell',.25,lambda t:ring(t,462-170*t))
def tide(t):
 k=int(t//2);m=t%2
 note=[146.83,220,174.61,164.81,130.81,196,110,146.83][k]
 return (.16*tone(73.415,t)+.07*tone(110,t)+.4*ring(m,note)+.1*ring(t%.5,note*2)+random.uniform(-.017,.017))*min(1,t*3,(16-t)*3)
save('pulse',16,tide)
save('drums',16,lambda t:tide(t)*.5+.32*exp(-9*(t%.5))*tone(67,t%.5)*min(1,16-t))
