# Oyun sesleri: hepsi sentez
import numpy as np;from muzik_ortak import *
from scipy.io import wavfile
def yaz(ad,x,tepe=.85):
    x=hp(x,40);x=x/np.abs(x).max()*tepe;n=min(len(x)//4,300);x[-n:]*=np.linspace(1,0,n);wavfile.write('sfx/'+ad+'.wav',22050,(x*32767).astype('<i2'))
S=22050
import muzik_ortak as M;M.SR=S
r=np.random.default_rng(9);T=lambda d:np.arange(int(d*S))/S;G=lambda n:r.normal(size=n)
def tane(d,adet,a,b,sur,ag):  # toprak/kar taneleri
    y=np.zeros(int(d*S))
    for t in r.uniform(0,1,adet)**1.6*d*.75:
        n=int(sur*S*r.uniform(.5,1.5));i=int(t*S);q=bp(G(n+60),a,b)[:n]*np.exp(-np.arange(n)/n*5)*r.uniform(.3,1)*np.exp(-t/(d*.45));e=min(len(y)-i,n);y[i:i+e]+=q[:e]
    return y*ag
for k in range(3):
    t=T(.2);yaz(f'adim_toprak{k}',np.sin(2*np.pi*(85+k*7)*t)*np.exp(-t/.022)*.9+lp(G(len(t)),500)*np.exp(-t/.03)*2+tane(.2,26,700,3200,.012,.8),.6)
    t=T(.16);yaz(f'adim_tas{k}',bp(G(len(t)),900,2600)*np.exp(-t/.011)*2+np.sin(2*np.pi*(190+k*22)*t)*np.exp(-t/.018)*.7+tane(.16,9,2200,6000,.006,.5),.55)
    t=T(.3);yaz(f'adim_kar{k}',tane(.3,90,900,4200,.016,1)+lp(G(len(t)),350)*np.exp(-t/.05)*1.2,.55)
def ses(f0,F,d,kir=.3,vib=0):  # hançere: darbe kaynağı + biçimlendiriciler
    t=T(d);fr=np.interp(t/d,np.linspace(0,1,len(f0)),f0)*(1+.012*lp(G(len(t)),25)*3+vib*np.sin(2*np.pi*6*t));p=np.cumsum(fr)/S%1;g=np.where(p<.6,np.sin(np.pi*p/.6)**2,0);g=np.diff(g,prepend=0)*6+G(len(t))*kir*(.3+g);y=np.zeros(len(t))
    for (a,b,q) in F:y+=bp(g,max(60,a-b),a+b,1)*q
    return np.tanh(y*1.6)
A=[(730,90,1),(1150,110,.7),(2600,180,.35)];E=[(520,80,1),(1750,130,.5),(2600,180,.3)];O=[(480,80,1),(850,100,.6),(2500,180,.15)]
env=lambda n,a,b:np.interp(np.arange(n)/n,[0,a,b,1],[0,1,.8,0])
for k,(f0,F,d)in enumerate([([150,215,205,150],A,.62),([135,190,185,120],E,.55),([165,240,220,170],A,.7)]):x=ses(f0,F,d,.45);yaz(f'nida{k}',x*env(len(x),.12,.6),.7)
for k,(f0,F)in enumerate([([170,130,95],O),([150,120,85],A),([190,150,100],E)]):x=ses(f0,F,.3,.7);yaz(f'inilti{k}',x*env(len(x),.08,.4),.6)
# topluca nara
y=np.zeros(int(2.4*S))
for i in range(34):
    b=r.uniform(105,205);x=ses([b,b*1.4,b*1.35,b*1.1],[A,O][i%2],r.uniform(1.2,1.9),.5);x*=env(len(x),.15,.6);o=int(r.uniform(0,.35)*S);y[o:o+len(x)]+=x[:len(y)-o]*r.uniform(.4,1)
yaz('nara',y,.8)
t=T(.42);yaz('dusme',np.sin(2*np.pi*70*t*np.exp(-t*2))*np.exp(-t/.07)*1.2+lp(G(len(t)),700)*np.exp(-t/.05)*2+tane(.42,18,1800,5200,.02,.5))
t=T(.35);yaz('ok_sap',bp(G(len(t)),300,1500)*np.exp(-t/.012)*3+np.sin(2*np.pi*(210-90*t)*t)*np.exp(-t/.05)+.35*np.sin(2*np.pi*96*t)*np.exp(-t/.13)*np.sin(2*np.pi*31*t))
t=T(.4);yaz('kalkan',bp(G(len(t)),250,1300)*np.exp(-t/.018)*3+sum(np.sin(2*np.pi*q*t)*np.exp(-t/z)*g for q,z,g in((172,.06,1),(389,.05,.6),(911,.12,.25),(1630,.16,.18))))
for k,(a,b)in enumerate([(500,2600),(380,2000)]):
    t=T(.3);c=np.exp(-((t-.13)/.055)**2);n=G(len(t));y=sum(bp(n,q,q*1.5)*np.exp(-((t-.13-(q-a)/(b-a)*.03)/.05)**2) for q in np.linspace(a,b,5));yaz(f'savur{k}',y,.6)
# kişneme
t=T(1.5);f0=[620,980,1150,1020,900,760,600,420];x=ses(f0,[(900,200,1),(1900,300,.9),(3300,400,.5)],1.5,.5);x*=(.55+.45*np.sin(2*np.pi*(13-3*t)*t)**2)*env(len(x),.08,.55);yaz('kisneme',x,.7)
t=T(.07);yaz('tik',np.sin(2*np.pi*880*t)*np.exp(-t/.008)*.6+bp(G(len(t)),1500,4000)*np.exp(-t/.004),.4)
# --- döngüler
def dongu(ad,x,tepe,q=1.5):
    n=int(.8*S);x=x.copy();k=np.linspace(0,1,n);x[:n]=x[:n]*np.sqrt(k)+x[-n:]*np.sqrt(1-k);x=x[:-n];x=x/np.percentile(np.abs(x),99.8)*tepe;wavfile.write('sfx/'+ad+'.wav',S,(np.clip(x,-1,1)*32767).astype('<i2'));import subprocess;subprocess.run(['ffmpeg','-y','-loglevel','error','-i','sfx/'+ad+'.wav','-c:a','libvorbis','-q:a',str(q),'sfx/'+ad+'.ogg'],check=True);import os;os.remove('sfx/'+ad+'.wav')
D=16.8;t=T(D);n=len(t);yv=lambda h:np.interp(t,np.linspace(0,D,int(D*h)+2),r.random(int(D*h)+2))
ruz=lp(G(n),420)*(.25+yv(.5)**2)+bp(G(n),380,900)*(yv(.7)**3)*.8
dongu('ruzgar',ruz,.5)
y=ruz/np.abs(ruz).max()*.22
for i in range(26):
    o=r.uniform(0,D-1.2);fb=r.choice([2600,3300,4100,2100]);kac=r.integers(2,7);sp=r.uniform(.07,.16);g=r.uniform(.06,.32)
    for j in range(kac):
        d=r.uniform(.04,.1);q=T(d);sg=r.choice([-1,1])*r.uniform(200,900);w=np.sin(2*np.pi*(fb*q+sg*q*q/d/2+18*np.sin(2*np.pi*28*q)))*np.sin(np.pi*q/d)**1.5*g;i0=int((o+j*sp)*S);y[i0:i0+len(w)]+=w[:n-i0]
dongu('kuslar',y,.55)
y=ruz/np.abs(ruz).max()*.2
for f0,h,g in((4300,.9,.14),(3850,1.15,.1),(4750,.7,.07)):
    c=(np.sin(2*np.pi*h*t)>-.1)*(.5+.5*np.sign(np.sin(2*np.pi*29*t)));y+=np.sin(2*np.pi*f0*t)*lp(c.astype(float),120)*g
for i in range(3):
    o=r.uniform(1,D-2);q=T(.55);w=np.sin(2*np.pi*(430-60*q)*q)*np.sin(np.pi*q/.55)**.7*.22
    for j in(0,.8):i0=int((o+j)*S);y[i0:i0+len(w)]+=w[:n-i0]
dongu('gece_ses',y,.5)
y=np.zeros(n)
for i in range(150):
    o=r.uniform(0,D-1);k=r.random();
    if k<.5:m=int(.35*S);q=np.arange(m)/S;fz=r.uniform(1700,4600);w=sum(np.sin(2*np.pi*fz*z*q)*np.exp(-q/(.09/z))/z for z in(1,1.51,2.27,3.1))*r.uniform(.05,.3)+bp(G(m),2000,7000)*np.exp(-q/.01)*.2
    elif k<.8:w=ses([r.uniform(130,210)]*2+[120],[A,E,O][r.integers(3)],r.uniform(.25,.7),.6);w=w*env(len(w),.15,.5)*r.uniform(.08,.3)
    else:m=int(.2*S);q=np.arange(m)/S;w=(np.sin(2*np.pi*110*q)+lp(G(m),600)*2)*np.exp(-q/.04)*r.uniform(.1,.35)
    i0=int(o*S);y[i0:i0+len(w)]+=w[:n-i0]
y+=lp(G(n),500)*.05*(.5+yv(1));y=lp(y,4200);dongu('cenk_ses',y,.7)
y=lp(G(n),260)*.18*(.6+.4*yv(3))
for i in range(210):
    o=r.uniform(0,D-.2);m=int(r.uniform(.002,.02)*S);w=hp(G(m+80),1200)[:m]*np.exp(-np.arange(m)/m*4)*r.uniform(.05,.6)**1.5;i0=int(o*S);y[i0:i0+m]+=w
dongu('ates_ses',y,.5)
