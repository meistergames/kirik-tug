# Döşenebilir dokular: bulut, zemin (toprak/ot/kar/yükseklik) ve yüzey eğimleri. python3 doku.py ../
import numpy as np,cv2,sys
N=512;Y=sys.argv[1] if len(sys.argv)>1 else '.'
rg=np.random.default_rng(5)
g=np.arange(N,dtype=np.float32)/N;X,Z=np.meshgrid(g,g)
def deg(f,s):  # döşenebilir gradyan gürültüsü
    r=np.random.default_rng(s);a=r.random((f,f))*2*np.pi;x=X*f;z=Z*f;i=x.astype(int);j=z.astype(int);u=x-i;v=z-j
    def d(di,dj):
        q=a[(j+dj)%f,(i+di)%f];return np.cos(q)*(u-di)+np.sin(q)*(v-dj)
    U=u*u*u*(u*(u*6-15)+10);V=v*v*v*(v*(v*6-15)+10)
    return (d(0,0)*(1-U)+d(1,0)*U)*(1-V)+(d(0,1)*(1-U)+d(1,1)*U)*V
def fbm(f,o,s,k=.5,sirt=False):
    t=0;w=1;W=0
    for i in range(o):
        n=deg(f*2**i,s+i)*1.5
        t=t+w*((1-2*abs(n)) if sirt else n);W+=w;w*=k
    return t/W
def hucre(f,s,bk=0,oran=1.):  # döşenebilir hücre: en yakın ve ikinci uzaklık; bk biçimi bozar, oran hücreleri seyreltir
    r=np.random.default_rng(s);px=r.random((f,f));pz=r.random((f,f));pz=np.where(r.random((f,f))>oran,99,pz);x=(X+bk*fbm(7,3,s+200))*f+f;z=(Z+bk*fbm(7,3,s+240))*f+f;i=x.astype(int);j=z.astype(int);A=np.full((N,N),9.);B=A.copy()
    for a in(-1,0,1):
        for b in(-1,0,1):
            dx=i+a+px[(j+b)%f,(i+a)%f]-x;dz=j+b+pz[(j+b)%f,(i+a)%f]-z;d=np.sqrt(dx*dx+dz*dz);B=np.minimum(B,np.maximum(A,d));A=np.minimum(A,d)
    return A,B
def nr(a,lo=1,hi=99):
    p,q=np.percentile(a,[lo,hi]);return np.clip((a-p)/(q-p),0,1)
def yaz(ad,k):cv2.imwrite(f'{Y}/{ad}.png',(np.dstack([k[2],k[1],k[0]]+([k[3]] if len(k)>3 else []))*255).round().astype(np.uint8))
def egim(h,k):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k;dz=(np.roll(h,-1,0)-np.roll(h,1,0))*k;l=np.sqrt(dx*dx+dz*dz+1);return -dx/l*.5+.5,-dz/l*.5+.5
# bulut: R kabarık kütle, G ince lif, B tüy bulut
w=1-hucre(5,1)[0]*.9;w2=1-hucre(11,2)[0]
kut=nr(fbm(3,6,10)*.75+w*.32+w2*.13);lif=nr(fbm(9,5,30,.6));
tx=(X+.10*fbm(3,3,50))%1;tuy=nr(cv2.GaussianBlur(np.tile(fbm(6,6,60,.62).astype(np.float32),(1,3)),(81,1),0)[:,N:2*N])
yaz('bulut',[kut,lif,tuy])
# toprak: ezilmiş çamur, çakıl, ayak ve nal izi
A,B=hucre(24,3,.02,.45);cak=np.clip(1-A*2.6,0,1)**.7
A2,_=hucre(10,4,.05,.55);iz=np.clip(1-abs(A2-.36)*6,0,1)*.22-np.clip(1-A2*3.,0,1)*.55
top_h=nr(fbm(5,6,70,.55)*.9+cak*.34+iz*.35)
A3,B3=hucre(14,6,.05);cat=np.clip((B3-A3)*5,0,1)
topr=np.clip(.52+(top_h-.5)*.62+cak*.16-(1-cat)*.16+fbm(40,2,80)*.12,0,1)
# ot: kısa sık ot keçesi
ot=np.zeros((N*2,N*2),np.float32);r=np.random.default_rng(12)
for i in range(15000):
    x,z=r.random(2)*N*2;a=r.normal(-1.57,.75);l=r.uniform(12,34);c=float(.25+.75*(i/15000)*r.uniform(.6,1))
    for ox in(-2*N,0,2*N):
        for oz in(-2*N,0,2*N):
            p=(int((x+ox)*8),int((z+oz)*8));q=(int((x+ox+np.cos(a)*l)*8),int((z+oz+np.sin(a)*l)*8))
            if max(p[0],q[0])<0 or min(p[0],q[0])>N*16 or max(p[1],q[1])<0 or min(p[1],q[1])>N*16:continue
            cv2.line(ot,p,q,c,r.integers(1,4) if ox==0 and oz==0 else 2,cv2.LINE_AA,3)
ot=cv2.resize(ot,(N,N),interpolation=cv2.INTER_AREA);oth=ot.copy();ot=np.clip(.30+ot*.55+fbm(4,4,90)*.22,0,1)
# kar: rüzgâr dalgası ve pırıltı
kar=np.clip(.80+fbm(4,5,100,.45)*.22+nr(fbm(60,2,110),0,100)*.07,0,1);kh=nr(fbm(4,5,100,.45)+.25*fbm(14,3,105))
yaz('zemin_r',[topr,ot,kar,top_h])
n1=egim(cv2.GaussianBlur(top_h.astype(np.float32),(0,0),.8),9.);n2=egim(cv2.GaussianBlur((oth*.7+kh*.0).astype(np.float32),(0,0),.9),3.2)
yaz('zemin_e',[n1[0],n1[1],n2[0],n2[1]])
