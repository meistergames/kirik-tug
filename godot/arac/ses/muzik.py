# Kırık Tuğ müzikleri: tamamı burada bestelenir ve sentezlenir (örnek ses kullanılmaz)
import numpy as np,subprocess,sys
from scipy.signal import lfilter,butter,sosfilt,fftconvolve
from scipy.io import wavfile
SR=32000;R=np.random.default_rng(3)
f=lambda n:440*2**((n-69)/12)
def bp(x,a,b,o=2):return sosfilt(butter(o,[a,b],'band',fs=SR,output='sos'),x)
def lp(x,a,o=2):return sosfilt(butter(o,a,'low',fs=SR,output='sos'),x)
def hp(x,a,o=2):return sosfilt(butter(o,a,'high',fs=SR,output='sos'),x)
def zarf(n,a,r,s=1):e=np.ones(n)*s;A=min(int(a*SR),n//2);B=min(int(r*SR),n//2);e[:A]*=np.linspace(0,1,A)**.7;e[-B:]*=np.linspace(1,0,B)**1.4;return e
def saz(n,d,v=1,par=.5):  # çift telli mızraplı
    L=int((d+1.6)*SR);y=np.zeros(L)
    for det,g in((0,1),(.07,.8),(12.03,.22)):
        fr=f(n+det);N=SR/fr-.45;k=int(N);u=N-k;x=np.zeros(L);b=R.uniform(-1,1,k+1);b=lp(b,2500+4500*par);x[:k+1]=b-np.roll(b,int(k*.17));g0=.9965-.0009*(n-50)/12
        a=np.zeros(k+3);a[0]=1;a[k]=-g0*(1-u)*.55;a[k+1]=-g0*(.55*u+.45*(1-u));a[k+2]=-g0*.45*u;y+=g*lfilter([1],a,x)
    y=y+.7*bp(y,180,420)+.4*bp(y,900,1700);y*=np.exp(-np.arange(L)/SR/(1.1+.5*(60-n)/12));y[-800:]*=np.linspace(1,0,800);return y/np.abs(y).max()*v
def ney(n,d,v=1,kay=0):
    L=int((d+.25)*SR);t=np.arange(L)/SR;vib=np.clip((t-.35)/.5,0,1)*.0065*np.sin(2*np.pi*5.1*t+R.uniform(0,6));gl=kay*np.exp(-t/.07)/12;fr=f(n)*2**gl*(1+vib+.0015*lp(R.normal(size=L),6)*20)
    ph=2*np.pi*np.cumsum(fr)/SR;s=np.sin(ph)+.42*np.sin(2*ph+.4)+.2*np.sin(3*ph)+.07*np.sin(4*ph)+.04*np.sin(5*ph);nf=R.normal(size=L);h=bp(nf,f(n)*.9,min(f(n)*2.4,14000))*.55+hp(nf,3500)*.05
    e=zarf(L,.13,.28);return(s*.8+h*(.5+.8*np.exp(-t/.12)))*e*v*.5*(1+.12*np.sin(2*np.pi*5.1*t))
def yay(n,d,v=1,a=.5,r=.7,par=1400,tr=0):
    L=int((d+r*.6)*SR);t=np.arange(L)/SR;y=np.zeros(L)
    for k in range(5):
        fr=f(n)*(1+R.normal()*.0022)*(1+.0035*np.sin(2*np.pi*(4.6+k*.23)*t+k*1.7));p=(np.cumsum(fr)/SR+R.random())%1;y+=2*p-1
    y=lp(y,par)+.25*bp(y,400,900);e=zarf(L,a,r)
    if tr:e=e*(.6+.4*np.sin(2*np.pi*tr*t)**2)
    return y/5*e*v
def zurna(n,d,v=1,kay=-1):
    L=int((d+.05)*SR);t=np.arange(L)/SR;fr=f(n)*2**(kay*np.exp(-t/.03)/12)*(1+.006*np.sin(2*np.pi*6*t)*np.clip(t/.3,0,1));p=np.cumsum(fr)/SR%1;s=np.tanh(3*(2*p-1))+.6*np.sin(2*np.pi*p*2)
    s=bp(s,700,1500)*1.1+bp(s,2300,3600)*.55+lp(s,900)*.5;return s*zarf(L,.02,.06)*v*.5
def dum(v=1,fr=62,d=.9):L=int(d*SR);t=np.arange(L)/SR;return(np.sin(2*np.pi*(fr*t+fr*.7*.045*(1-np.exp(-t/.045))))*np.exp(-t/(.22*d))+.35*lp(R.normal(size=L),900)*np.exp(-t/.02))*v
def tek(v=1):L=int(.22*SR);t=np.arange(L)/SR;return(bp(R.normal(size=L),700,3800)*np.exp(-t/.028)*1.3+.4*np.sin(2*np.pi*330*t)*np.exp(-t/.03))*v
def zil(v=1,d=1.6):L=int(d*SR);t=np.arange(L)/SR;return(hp(R.normal(size=L),4200)*np.exp(-t/(.3*d))*.7+sum(np.sin(2*np.pi*q*t+q)for q in(3150,4270,5380,6890))*.08*np.exp(-t/(.35*d)))*v
def kalp(v=1):return dum(v,44,.7)
class Parca:
    def __init__(s,sn):s.n=int(sn*SR);s.k=np.zeros((s.n,2));s.y=np.zeros((s.n,2))
    def koy(s,t,x,pan=0,yan=.3):
        i=(int(t*SR)+np.arange(len(x)))%s.n;g=np.array([np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4)]);X=x[:,None]*g;np.add.at(s.k,i,X);np.add.at(s.y,i,X*yan)
    def bitir(s,ad,oda=2.6,ses=.9):
        L=int(oda*SR);t=np.arange(L)/SR;e=np.exp(-t/(oda/5));out=s.k.copy()
        for c in(0,1):
            ir=lp(R.normal(size=L),5200)*e;ir[:int(.012*SR)]=0;ir/=np.sqrt((ir**2).sum());w=fftconvolve(s.y[:,c],ir);w=np.concatenate([w,np.zeros((-len(w))%s.n)]).reshape(-1,s.n).sum(0);out[:,c]+=w*1.1
        out=hp(np.vstack([out[-4000:],out]).T,38).T[4000:];out-=.42*lp(np.vstack([out[-4000:],out]).T,115,1).T[4000:];out=out/np.percentile(np.abs(out),99.7)*.62;out=np.tanh(out*1.15)*ses/np.tanh(1.15)
        wavfile.write(ad+'.wav',SR,(np.clip(out,-1,1)*32767).astype('<i2'));subprocess.run(['ffmpeg','-y','-loglevel','error','-i',ad+'.wav','-c:a','libvorbis','-q:a','2.2',ad+'.ogg'],check=True);print(ad,round(s.n/SR,1),'sn rms',round(float(np.sqrt((out**2).mean())),3))
HIC=[0,1,4,5,7,8,10];USS=[0,1.5,3,5,7,8.5,10];RAST=[0,2,3.6,5,7,9,10.6]
def der(k,m,d):o,q=divmod(d,7);return k+12*o+m[q]
def ez(P,cal,k,m,L,t,vur,**a):
    for d,u in L:
        if d is not None:cal(P,t,der(k,m,d),u*vur)
        t+=u*vur
    return t
# 1) meydan: hicaz, ağır
def meydan():
    b=60/58;P=Parca(b*64);K=62
    for i in range(8):
        for n,v,p in((38,.5,-.3),(45,.38,.3),([50,51,50,50,55,54,51,50][i],.22,0)):P.koy(i*8*b,yay(n,8*b,v,1.8,2.2,900),p,.4)
    N=lambda P,t,n,d:P.koy(t,ney(n,d*.96,.62,R.choice([-1,0,-.5])),-.12,.6)
    ez(P,N,K,HIC,[(4,3),(5,.5),(4,.5),(3,1.5),(2,.5),(1,.5),(2,1.5),(None,1),(2,2),(3,.5),(2,.5),(1,2),(0,4),(None,2)],4*b,b)
    ez(P,N,K,HIC,[(7,3),(6,.5),(5,.5),(4,2),(5,1),(4,.5),(3,.5),(2,2),(1,1),(2,1),(3,2),(2,1),(1,1),(0,5),(None,1)],32*b,b)
    S=lambda P,t,n,d:P.koy(t,saz(n,d,.34,.35),.35,.4)
    for i in range(2,8):
        kk=[None,None,0,0,-2,-1,1,0][i]
        for q,(d,o)in enumerate([(0,0),(4,1),(7,2),(9,2.5),(7,3),(4,3.5),(None,4),(4,5),(7,6),(8,6.5),(7,7)]):
            if d is not None:S(P,(i*8+o)*b,der(50,HIC,d+kk),b)
    for i in range(4,8):
        for o,v in((0,.5),(3,.25),(4,.38),(6.5,.2)):P.koy((i*8+o)*b,dum(v,58,1.1),0,.5)
    P.bitir('meydan')
# 2) yol: uşşak, yürüyüş, 7/8 aksak
def yol():
    e=60/196;ol=7*e;P=Parca(ol*32);K=57
    kal=[(0,0),(4,2),(7,3),(4,4),(7,5),(9,6)]
    ar=[0,0,3,0,0,-1,1,0]
    for i in range(32):
        a=ar[i%8]
        for q,(d,o)in enumerate(kal):P.koy(i*ol+o*e+R.normal()*.004,saz(der(45,USS,d+a),.5,(.42 if q==0 else .26)*(.85+.3*R.random()),.45),-.35,.25)
        P.koy(i*ol,dum(.42 if i>=4 else .2,70,.8),0,.35)
        if i>=4:
            for o,v in((2,.16),(3,.2),(4,.1),(5,.24),(6,.1)):P.koy(i*ol+o*e,tek(v),.2,.3)
        if i>=8 and i%4==0:P.koy(i*ol,yay(der(45,USS,a),ol*4,.3,1,1.5,1000),.3,.4);P.koy(i*ol,yay(der(45,USS,a+4),ol*4,.2,1,1.5,1100),-.3,.4)
    M=[(4,3),(5,2),(4,2),(3,3),(2,2),(1,2),(2,3),(3,2),(2,2),(1,3),(0,4)];M2=[(7,3),(6,2),(5,2),(4,5),(5,2),(6,3),(5,2),(4,2),(3,7)];M3=[(4,3),(3,2),(2,2),(1,3),(2,2),(3,2),(1,3),(0,4),(0,7)]
    S=lambda P,t,n,d:P.koy(t,saz(n,d,.5,.75),.15,.35);N=lambda P,t,n,d:P.koy(t,ney(n,d*.95,.42,-1),.1,.55)
    ez(P,S,K,USS,M+M3,4*ol,e);ez(P,S,K,USS,M2+M3,12*ol,e);ez(P,N,K+12,USS,M+M3,20*ol,e);ez(P,N,K,USS,M2,28*ol,e)
    P.bitir('yol',1.9)
# 3) gece: gerilim
def gece():
    b=60/50;P=Parca(b*48)
    for i in range(6):
        P.koy(i*8*b,yay(38,8*b,.55,2.5,3,420),0,.4);P.koy((i*8+3)*b,yay([39,39,42,39,44,39][i],4*b,.26,2,1.6,700,3.5),.5,.5);P.koy((i*8+1)*b,yay([62,63,62,66,63,62][i]+12,5*b,.1,2,2,2600,6),-.5,.8)
    for i in range(48):
        if i%8 not in(6,7):P.koy(i*b,kalp(.5),0,.2);P.koy((i+.28)*b,kalp(.3),0,.2)
    for t,d in((2,4),(4.5,3),(5,2),(10,1),(11.5,2),(18,7),(18.5,5),(21,4),(26,2),(27,1),(28.5,0),(34,4),(35,5),(35.5,4),(37,2),(42,1),(44,0)):P.koy(t*b,saz(der(50,HIC,d),1.5,.42,.25),R.uniform(-.5,.5),.7)
    N=lambda P,t,n,d:P.koy(t,ney(n,d,.34,-1.5),.2,.9);ez(P,N,57,HIC,[(0,3),(1,2),(0,4)],13*b,b);ez(P,N,57,HIC,[(2,2),(1,2),(0,5)],37*b,b)
    P.bitir('gece',3.4)
# 4) cenk
def cenk():
    b=60/118;P=Parca(b*128);D=38
    for i in range(32):
        t=i*4*b;g=.75 if i<4 else 1
        for o,v in((0,1),(.75,.5),(1.5,.8),(2,.9),(3,.6),(3.5,.75)):P.koy(t+o*b,dum(v*.85*g,56,1.0),0,.25)
        for o in(.5,1,1.25,2.5,2.75,3.25,3.75):P.koy(t+o*b,tek(.28*g),.3,.25)
        if i%4==0:P.koy(t,zil(.4,2.4),-.3,.4);P.koy(t,dum(1,40,1.8),0,.4)
        if i%8==7:
            for q in range(8):P.koy(t+(2+q/4)*b,tek(.2+.06*q),-.2,.3);P.koy(t+(2+q/4)*b,dum(.3+.06*q,80,.5),.2,.3)
        k=[0,0,1,0,0,3,1,0][(i//2)%8]
        for q in range(8):
            n=der(D,HIC,k+[0,0,4,0,1,0,4,3][q]);P.koy(t+q*b/2,yay(n,b*.3,.62*(1.15 if q%4==0 else .85),.015,.09,1900),-.25,.15);P.koy(t+q*b/2,yay(n+12,b*.28,.36,.015,.08,2600),.25,.2)
    A=[(4,1.5),(4,.5),(5,1),(4,1),(3,1),(2,1),(1,2),(2,1),(3,1),(2,.5),(1,.5),(0,1),(0,4)];B=[(7,2),(8,1),(7,1),(6,1),(5,1),(4,2),(5,1),(4,1),(3,1),(2,1),(1,4)];C=[(0,1),(1,1),(2,2),(2,1),(3,1),(4,2),(5,1),(4,1),(3,.5),(2,.5),(1,1),(0,4)]
    Z=lambda P,t,n,d:(P.koy(t,zurna(n,d*.92,.42),.12,.45),P.koy(t,zurna(n-12,d*.92,.3),-.2,.4),P.koy(t,yay(n,d*.95,.36,.05,.15,2600),-.4,.4))
    ez(P,Z,62,HIC,A,16*b,b);ez(P,Z,62,HIC,B,32*b,b);ez(P,Z,62,HIC,C,48*b,b)
    for i,k in enumerate((0,1,3,1)):[P.koy((64+i*4)*b,yay(der(50,HIC,k+q),4*b,.34,.25,.5,1900,b and 7),(-.4,0,.4)[j],.4)for j,q in enumerate((0,2,4))]
    ez(P,Z,62,HIC,A,80*b,b);ez(P,Z,62,HIC,B,96*b,b);ez(P,Z,62,HIC,C,112*b,b)
    P.bitir('cenk',1.7,.95)
# 5) culus: rast, mehter yürüyüşü havasında
def culus():
    b=60/80;P=Parca(b*64);K=55
    for i in range(16):
        t=i*4*b
        for o,v in((0,.9),(1,.45),(2,.7),(2.5,.4),(3,.5)):P.koy(t+o*b,dum(v*.8,58,1.1),0,.4)
        for o in(.5,1.5,2.75,3.5):P.koy(t+o*b,tek(.2),.3,.3)
        if i%2==0:P.koy(t,zil(.34,2.2),-.35,.5)
        k=[0,0,3,4,0,3,4,0][(i//2)%8]
        for q,p in((0,-.4),(2,0),(4,.4)):P.koy(t,yay(der(43,RAST,k+q)+(12 if q else 0),4*b,.36,.3,.6,1800),p,.4)
    A=[(4,2),(4,1),(5,1),(6,1),(5,1),(4,2),(3,1),(4,1),(5,1),(3,1),(2,4)];B=[(2,1),(3,1),(4,2),(4,1),(3,1),(2,2),(1,1),(2,1),(3,1),(1,1),(0,4)];C=[(7,3),(6,1),(5,1),(6,1),(4,2),(5,1.5),(4,.5),(3,1),(2,1),(3,4)]
    Z=lambda P,t,n,d:(P.koy(t,zurna(n,d*.94,.36),.1,.5),P.koy(t,yay(n,d*.98,.45,.06,.2,2800),-.3,.5),P.koy(t,yay(n+12,d*.98,.2,.08,.2,3600),.35,.5),P.koy(t,saz(n-12,d,.3,.6),.4,.3))
    ez(P,Z,K+12,RAST,A,0,b);ez(P,Z,K+12,RAST,B,16*b,b);ez(P,Z,K+12,RAST,C,32*b,b);ez(P,Z,K+12,RAST,B,48*b,b)
    P.bitir('culus',2.8)
for q in sys.argv[1:]or['meydan','yol','gece','cenk','culus']:globals()[q]()
