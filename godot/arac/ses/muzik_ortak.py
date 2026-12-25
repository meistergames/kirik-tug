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
