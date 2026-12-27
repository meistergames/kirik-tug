// Oyun inerken oynanan ok atışı. Görüntüler oyunun kendisinden (arac/ok_resim.gd). Yazı yok, simge var.
// Kimse dokunmazsa okçu kendi kendine atar; dokununca sıra oyuncuya geçer.
window.OkAtis=(kutu,tuval)=>{
const raf=window.requestAnimationFrame.bind(window),x=tuval.getContext('2d'),R=Math.random,cl=(v,a,b)=>v<a?a:v>b?b:v,lr=(a,b,t)=>a+(b-a)*t;
const IK={"tac": "<path fill=\"COL\" d=\"m408.256 119.46l-37.7 52.165l19.57 44.426l34.8-37.214l-16.67-59.375zm86.074 12.513L384.44 249.498L334.01 135.02l-75.162 132.947l-86.948-131.78l-33.334 114.122L17.922 132.83l39.3 127.6c1.945-.348 3.94-.54 5.98-.54c18.812 0 34.26 15.452 34.26 34.262c0 13.823-8.346 25.822-20.235 31.22l5.337 17.33c12.425 25.466 71.863 45.152 176.582 47.206c110.805 2.174 178.12-17.54 189.854-47.207h-.002l4.357-20.26c-16.836-2.114-30.02-16.612-30.02-33.986c0-18.81 15.45-34.262 34.263-34.262c3.513 0 6.91.54 10.11 1.54l26.622-123.762zm-391.77 2.04l1.22 56.337l25.56 24.89l9.592-32.842l-36.37-48.386zm150.585 2.91l-24.483 51.36l28.955 43.885l24.922-44.08l-29.395-51.166zm204.453 135.962c-8.712 0-15.575 6.862-15.575 15.572s6.863 15.574 15.575 15.574s15.572-6.863 15.572-15.573s-6.86-15.572-15.572-15.572zM63.2 278.58c-8.71 0-15.573 6.864-15.573 15.574s6.862 15.573 15.574 15.573s15.573-6.862 15.573-15.573s-6.86-15.574-15.572-15.574zm130.33 17.842c18.812 0 34.26 15.45 34.26 34.262c0 18.81-15.448 34.26-34.26 34.26c-18.813 0-34.262-15.45-34.262-34.26s15.45-34.262 34.26-34.262zm131.234 0c18.812 0 34.26 15.45 34.26 34.262c0 18.81-15.448 34.26-34.26 34.26c-18.813 0-34.262-15.45-34.262-34.26s15.45-34.262 34.262-34.262m-131.235 18.69c-8.713 0-15.573 6.86-15.573 15.572c0 8.71 6.86 15.574 15.572 15.574c8.71 0 15.572-6.864 15.572-15.574s-6.86-15.573-15.573-15.573zm131.234 0c-8.712 0-15.573 6.86-15.573 15.572c0 8.71 6.862 15.574 15.574 15.574s15.574-6.864 15.574-15.574s-6.862-15.573-15.574-15.573z\"/>", "ok": "<path fill=\"COL\" d=\"M19.656 20.688v36.437L73.5 110.97c6.515-14.93 17.988-27.23 32.313-34.814L50.25 20.686zm119.47 65.906c-29.312 0-52.876 23.533-52.876 52.844a52.75 52.75 0 0 0 31.406 48.375c1.88-37.477 32.825-67.482 70.656-67.907c-7.734-19.565-26.786-33.312-49.187-33.312zm213.843 44.25L312.06 145.47l97.032 253.436l7.5 19.625L397 410.97l-253.28-97.533l-14.345 40.97L492.28 494.312l-139.31-363.47zm-163.845 7.72a52.736 52.736 0 0 0-52.875 52.874c0 24.35 16.282 44.705 38.594 50.906c2.935-34.576 30.61-62.252 65.187-65.188c-6.2-22.312-26.553-38.594-50.905-38.594zm113.5 34.53L278.75 273.688l-1.344 5.625l-5.625 1.312l-100.124 23.53L384.156 386l-81.53-212.906zm-56.5 22.47a52.736 52.736 0 0 0-52.875 52.874c0 10.896 3.28 20.983 8.875 29.375l59.78-14.063l14.033-59.03c-8.473-5.784-18.724-9.157-29.813-9.157z\"/>", "ruz": "<path fill=\"COL\" d=\"M446.572 492.26c-70.9-25.76-157.852-68.623-227.857-124.94c-59.28-47.69-105.936-98.75-138.307-147.944c54.324 63.48 143.362 129.306 255.75 181.51c52.552 24.408 105.607 43.44 156.853 57.81v-85.782c-55.75-13.377-114.278-33.344-172.304-60.295c-73.743-34.253-136.533-74.167-183.894-115.62c72.805 49.005 178.796 92.765 302.112 119.347c18.29 3.944 36.086 7.565 54.087 10.567v-76.457c-31.79-3.728-64.292-8.414-97.356-15.54c-94.3-20.327-177.547-51.718-240.3-87.645c83.46 37.45 203.265 61.61 337.655 64.025v-70.863c-15.215.637-29.944 1.242-45.588 1.242c-195.255 0-346.713-48.31-428.59-121.212c-9.91 191.205 34.25 281.387 186.745 434.5c16.274 13.093 33.47 25.568 50.223 37.297h190.768z\"/>", "oyna": "<path fill=\"COL\" d=\"M106.854 106.002a26.003 26.003 0 0 0-25.64 29.326c16 124 16 117.344 0 241.344a26.003 26.003 0 0 0 35.776 27.332l298-124a26.003 26.003 0 0 0 0-48.008l-298-124a26 26 0 0 0-10.136-1.994\"/>"};
const res=u=>{const i=new Image;i.src=u;return i};
const ik=(ad,r)=>res('data:image/svg+xml,'+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 512 512">'+IK[ad].replace(/COL/g,r)+'</svg>'));
const man=res('ok_m.webp'),okc=res('ok_a.webp'),hdf=res('ok_h.webp'),tac=ik('tac','#ffd479'),okI=ik('ok','#f6e6c8'),okS=ik('ok','#0009'),ruzI=ik('ruz','#f6e6c8');
// kamera: ok_resim.gd ile aynı
const C=[-.85,1.95,-3.3],fy=-.045/Math.hypot(1,.045),fz=1/Math.hypot(1,.045);
const YER=[0,.02,.03,.04,.04,.04,.04,.04,.03,.03,.03,.03,.04,.05,.07,.09,.11,.13,.14,.16,.17,.17,.17,.15,.14,.19,.35,.61,.93,1.28,1.62];
const yer=z=>{const q=cl(z/2,0,YER.length-1.01),i=q|0;return lr(YER[i],YER[i+1],q-i)};
let W=1,H=1,F=1,dp=1,zm=1,zx=0,zy=0,sars=0;
const izd=p=>{const a=p[1]-C[1],b=p[2]-C[2],z=Math.max(.1,a*fy+b*fz),y=a*fz-b*fy;return[W/2-(p[0]-C[0])/z*F,H/2-y/z*F,F/z]};
const boy=()=>{dp=Math.min(devicePixelRatio||1,2.5);W=kutu.clientWidth;H=kutu.clientHeight;tuval.width=W*dp;tuval.height=H*dp;F=Math.max(H,W*.45)/2/Math.tan(25*Math.PI/180)};
let rek=0;try{rek=+localStorage.kt_ok||0}catch(e){}
let puan=0,gp=0,isabet=0,can=3,canP=0,oyuncu=false,sonD=0,hz=0,t=0,bas=null,cek=0,ny=0,np=.02,bek=.8,ucan=null,sap=[],par=[],yaz=[],atT=9,dur=0,yikT=0,bitT=0,tacP=0,bot=null,ac=null;
let hd={x:0,z:15,sal:0,sx:0,gir:0},rz=.6;
const yeni=()=>{const n=isabet;hd={x:(R()-.5)*Math.min(5,1.5+n*.4),z:Math.min(15+n*2.1,35),sal:0,sx:n<4?0:Math.min(1.7,.5+(n-4)*.18),f:R()*6,gir:0};sap=[];rz=(R()<.5?-1:1)*(.4+R()*Math.min(3.2,.8+n*.35));yikT=0};
const hx=()=>hd.x+hd.sx*Math.sin(t*1.1+(hd.f||0)),hy=()=>yer(hd.z)+1.3;
// ---- ses ----
const ses=k=>{if(!ac||ac.state!='running')return;const n=ac.currentTime,g=ac.createGain();g.connect(ac.destination);
 const gur=(s,fr,q,v,tip='bandpass')=>{const b=ac.createBuffer(1,ac.sampleRate*s,ac.sampleRate),d=b.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=(R()*2-1)*(1-i/d.length)**2;const o=ac.createBufferSource(),f=ac.createBiquadFilter();o.buffer=b;f.type=tip;f.frequency.value=fr;f.Q.value=q;const u=ac.createGain();u.gain.value=v;o.connect(f).connect(u).connect(g);o.start()};
 const ton=(a,b,s,v,tip='sine',ge=0)=>{const o=ac.createOscillator(),u=ac.createGain();o.type=tip;o.frequency.setValueAtTime(a,n+ge);o.frequency.exponentialRampToValueAtTime(b,n+ge+s);u.gain.setValueAtTime(v,n+ge);u.gain.exponentialRampToValueAtTime(.001,n+ge+s);o.connect(u).connect(g);o.start(n+ge);o.stop(n+ge+s)};
 if(k=='at'){ton(190,70,.22,.3,'triangle');gur(.3,2400,.7,.3)}else if(k=='vur'){ton(150,52,.16,.7);gur(.12,900,.8,.7,'lowpass')}else if(k=='tam'){ton(150,52,.16,.7);gur(.12,900,.8,.7,'lowpass');ton(660,655,.5,.13,'sine',.05);ton(990,985,.7,.1,'sine',.13)}else if(k=='yer'){gur(.16,420,.7,.5,'lowpass')}else if(k=='ger'){gur(.35,700,3,.1)}};
// ---- atış ----
const yon=(a,b)=>[Math.sin(a)*Math.cos(b),Math.sin(b),Math.cos(a)*Math.cos(b)],EL=[-.10,1.50,.62];
const nisan=()=>{const d=yon(ny,np),u=hd.z-EL[2];return[EL[0]+d[0]/d[2]*u,EL[1]+d[1]/d[2]*u,hd.z]};
const birak=()=>{if(cek<.35){cek=0;return}const v=60*(.6+.4*cek),d=yon(ny,np);ucan={p:EL.slice(),v:[d[0]*v,d[1]*v,d[2]*v],t:0,iz:[]};cek=0;atT=0;ses('at')};
const sac=(p,n,r,g,h)=>{for(let i=0;i<n;i++)par.push({p:p.slice(),v:[(R()-.5)*g,R()*h,-R()*g*.7],t:.5+R()*.6,o:R()*6,r:r[i%r.length],b:.012+R()*.022})};
const bitir=()=>{canP=1;if(--can>0)return;if(oyuncu&&puan>rek){rek=puan;tacP=1;try{localStorage.kt_ok=rek}catch(e){}}yikT=.001;bitT=1.5};
const carp=()=>{const o=ucan,dx=o.p[0]-hx(),dy=o.p[1]-hy(),r=Math.hypot(dx,dy)/.65,d=o.v.map(q=>q/Math.hypot(...o.v));
 if(r<1.03&&!yikT){const s=r<.18?10:r<.36?8:r<.54?6:r<.72?4:r<.9?2:1;sap.push({dx,dy,d});if(sap.length>9)sap.shift();hd.sal=s>7?1:.75;isabet++;puan+=s;gp=1;const e=[hx()+dx,hy()+dy,hd.z];sac(e,s==10?34:18,['#d9b266','#a87c3c','#f0d79a'],2.6,2.2);
  yaz.push({s:'+'+s,p:e,t:0,b:s==10});if(s==10){dur=.09;sars=.6;can=Math.min(3,can+1);ses('tam')}else{sars=.25;ses('vur')}bek=1.05;hz=1;setTimeout(()=>{if(!yikT)yeni()},950)}else{bitir();bek=.9;return false}
 ucan=null;return true};
// ---- girdi ----
const yp=e=>{const r=kutu.classList.contains('dik');return r?[e.clientY,innerWidth-e.clientX]:[e.clientX,e.clientY]};
kutu.addEventListener('pointerdown',e=>{if(e.target.closest('button'))return;e.preventDefault();sonD=performance.now();if(!oyuncu){oyuncu=true;bot=null;puan=0;isabet=0;can=3;cek=0;ucan=null;yaz=[];bitT=0;yeni();bek=0;try{ac=new(window.AudioContext||window.webkitAudioContext);ac.resume()}catch(e){}}
 const q=yp(e);bas={id:e.pointerId,x:q[0],y:q[1]};try{kutu.setPointerCapture(e.pointerId)}catch(e){}});
kutu.addEventListener('pointermove',e=>{if(!bas||e.pointerId!=bas.id)return;sonD=performance.now();const q=yp(e),k=.00092*Math.min(1.5,600/H)/zm*1.25;ny=cl(ny-(q[0]-bas.x)*k,-.5,.5);np=cl(np-(q[1]-bas.y)*k,-.2,.35);bas.x=q[0];bas.y=q[1]});
const kalk=e=>{if(!bas||e.pointerId!=bas.id)return;sonD=performance.now();bas=null;if(cek>0)birak()};
kutu.addEventListener('pointerup',kalk);kutu.addEventListener('pointercancel',e=>{if(bas&&e.pointerId==bas.id){bas=null;cek=0}});
// ---- her kare ----
const adim=d=>{t+=d;atT+=d;hd.gir=Math.min(1,hd.gir+d*2.6);hd.sal=Math.max(0,hd.sal-d*1.2);gp=Math.max(0,gp-d*3);canP=Math.max(0,canP-d*2);tacP=Math.max(0,tacP-d*.7);sars=Math.max(0,sars-d*2.2);bek-=d;
 if(yikT)yikT+=d;if(bitT>0&&(bitT-=d)<=0){puan=0;isabet=0;can=3;yeni()}
 if(!oyuncu&&!ucan&&bek<0&&!yikT&&!bot){const u=hd.z-EL[2],s=u/60,sc=(R()-.5)*.45;bot={y:Math.atan2(hx()-EL[0]+sc-rz*s*s/2,u),p:Math.atan2(hy()-EL[1]+(R()-.5)*.4+4.9*s*s,u),t:0}}
 if(bot){bot.t+=d;cek=Math.min(1,cek+d/.75);const e=1-Math.exp(-d*4);ny+=(bot.y-ny)*e;np+=(bot.p-np)*e;if(bot.t>1.5){bot=null;birak();bek=1}}
 if(bas&&!ucan&&bek<=0&&!yikT){if(!cek)ses('ger');cek=Math.min(1,cek+d/.7);const s=.0011*(1+Math.max(0,(cek>=1?t%9:0)-2)*.2);ny+=Math.cos(t*1.3)*s*d*9;np+=Math.sin(t*1.9)*s*d*9}
 if(ucan){const o=ucan,n=4;for(let i=0;i<n&&ucan;i++){const h=d/n,z0=o.p[2];o.v[1]-=9.8*h;o.v[0]+=rz*h;for(let k=0;k<3;k++)o.p[k]+=o.v[k]*h;o.t+=h;if(!o.g&&z0<hd.z&&o.p[2]>=hd.z){o.g=1;if(carp())break}
   if(o.p[1]<yer(o.p[2])){const v=Math.hypot(...o.v);yerO.push({p:o.p.slice(),d:o.v.map(q=>q/v),t:0});if(yerO.length>8)yerO.shift();sac(o.p,14,['#8a6038','#5c3f26','#b08a5a'],1.6,1.9);ses('yer');if(!o.g){bitir();bek=.7}ucan=null}else if(o.p[2]>75)ucan=null}
  if(ucan){o.iz.push(izd(o.p));if(o.iz.length>7)o.iz.shift()}}
 for(const p of par){p.t-=d;p.v[1]-=6*d;p.v[0]+=rz*d*.6;for(let k=0;k<3;k++)p.p[k]+=p.v[k]*d}par=par.filter(p=>p.t>0);for(const y of yaz)y.t+=d;yaz=yaz.filter(y=>y.t<1.2);
 hz=Math.max(0,hz-d*1.1);const he=izd([hx(),hy(),hd.z]),u=ucan?cl(ucan.p[2]/hd.z,0,1):0,ist=1+(cek>0?.32*cek+hd.z*.008:0)+(ucan||hz>0?.45+hd.z*.018:0)*(ucan?u:Math.min(1,hz*2)),e=1-Math.exp(-d*(ucan?7:5));zm+=(ist-zm)*e;const n=cek>0?izd(nisan()):he;zx+=(n[0]-zx)*e;zy+=(n[1]-zy)*e};
let yerO=[];
const okCiz=(uc,d,b=.82)=>{const a=izd(uc),k=izd([uc[0]-d[0]*b,uc[1]-d[1]*b,uc[2]-d[2]*b]),L=Math.hypot(k[0]-a[0],k[1]-a[1])||1,nx=-(k[1]-a[1])/L,nY=(k[0]-a[0])/L,w=Math.max(.55,k[2]*.0065),w0=Math.max(.45,a[2]*.006);
 x.fillStyle='#caa06a';x.beginPath();x.moveTo(a[0]+nx*w0,a[1]+nY*w0);x.lineTo(k[0]+nx*w,k[1]+nY*w);x.lineTo(k[0]-nx*w,k[1]-nY*w);x.lineTo(a[0]-nx*w0,a[1]-nY*w0);x.fill();x.fillStyle='#0004';x.beginPath();x.moveTo(a[0],a[1]);x.lineTo(k[0],k[1]);x.lineTo(k[0]-nx*w,k[1]-nY*w);x.lineTo(a[0]-nx*w0,a[1]-nY*w0);x.fill();
 const f0=izd([uc[0]-d[0]*b*.78,uc[1]-d[1]*b*.78,uc[2]-d[2]*b*.78]),g=Math.max(1.6,k[2]*.034);for(const[q,r]of[[-2.2,'#8e1c22'],[-.1,'#efe3cc'],[1.95,'#b3262c']]){const cx=Math.cos(q)*g,cy=Math.sin(q)*g;x.fillStyle=r;x.beginPath();x.moveTo(f0[0],f0[1]);x.quadraticCurveTo(lr(f0[0],k[0],.45)+cx*.95,lr(f0[1],k[1],.45)+cy*.95,k[0]+cx,k[1]+cy);x.lineTo(k[0],k[1]);x.fill()}};
const golge=(p,r,a)=>{const q=izd(p),b=r*q[2],g=x.createRadialGradient(0,0,0,0,0,1);g.addColorStop(0,`rgba(18,8,4,${a})`);g.addColorStop(1,'rgba(18,8,4,0)');x.save();x.translate(q[0],q[1]);x.scale(b,b*.24);x.fillStyle=g;x.fillRect(-1,-1,2,2);x.restore()};
const flama=(p,o)=>{const q=izd(p),s=q[2],y=Math.sign(rz)||1,g=cl(Math.abs(rz)/2.6,.12,1),N=12,u=1.15*s,w=.36*s,A=[],B=[];for(let i=0;i<=N;i++){const k=i/N,sr=Math.sin(t*(4+g*6)-k*5)*.06*s*k*(1.2-g*.5),a=lr(1.25,.12,Math.sqrt(g)),X=-y*Math.cos(a)*u*k,Y=Math.sin(a)*u*k+sr;A.push([q[0]+X,q[1]+Y]);B.push([q[0]+X+Math.sin(a)*w*.35*(1-k)*y*0,q[1]+Y+w*(1-k*.85)])}
 x.globalAlpha=o;for(let i=0;i<N;i++){const e=.5+.5*Math.sin(t*(4+g*6)-i/N*5+1.2);x.fillStyle=`rgb(${120+70*e|0},${18+16*e|0},${26+12*e|0})`;x.beginPath();x.moveTo(...A[i]);x.lineTo(A[i+1][0]-y*.4,A[i+1][1]);x.lineTo(B[i+1][0]-y*.4,B[i+1][1]);x.lineTo(...B[i]);x.fill()}x.strokeStyle='#e0b050';x.lineWidth=Math.max(.6,.018*s);x.beginPath();A.forEach((a,i)=>i?x.lineTo(...a):x.moveTo(...a));x.stroke();x.globalAlpha=1};
const yapr=Array.from({length:16},()=>[R()*14-7,R()*3+.2,R()*22+1,R()*6]);
const ciz=()=>{x.setTransform(dp,0,0,dp,0,0);if(!man.complete||!man.naturalWidth){x.fillStyle='#2a1a20';x.fillRect(0,0,W,H);return}
 const s=sars*sars*7;x.save();x.translate((R()-.5)*s,(R()-.5)*s);x.translate(zx,zy);x.scale(zm,zm);x.translate(-zx,-zy);
 const k=F/965.03;x.imageSmoothingQuality='high';if(W>2000*k){x.fillStyle='#b9a2aa';x.fillRect(0,0,W,H)}x.drawImage(man,W/2-1000*k,H/2-450*k,2000*k,900*k);
 const X=hx(),e=1-(1-hd.gir)**3,gy=yer(hd.z),b=izd([X,gy,hd.z]),m=b[2];
 golge([X-.35,gy+.02,hd.z-.1],1.35,.5*e);
 for(const o of yerO)if(o.p[2]>=hd.z)okCiz(o.p.map((q,i)=>q+o.d[i]*.12),o.d);
 if(hdf.complete&&hdf.naturalWidth){x.save();x.translate(b[0],b[1]);x.globalAlpha=e;const sl=Math.sin(t*26)*hd.sal*hd.sal*.045;x.rotate(sl);if(yikT){const y=Math.min(1,yikT*1.7);x.transform(1,0,Math.sin(y*1.3)*.35,Math.max(.08,Math.cos(y*y*1.5)),0,0)}
  const p=m/454.5/.8;x.drawImage(hdf,(185-500)*.8*p,(75-1154.5)*.8*p,504*p,872*p);x.restore()}
 if(!yikT){flama([X,gy+2.40,hd.z+.12],e);for(const a of sap)okCiz([X+a.dx+a.d[0]*.16,hy()+a.dy+a.d[1]*.16,hd.z+.12],a.d)}
 for(const o of yerO)if(o.p[2]<hd.z)okCiz(o.p.map((q,i)=>q+o.d[i]*.12),o.d);
 for(const l of yapr){l[0]=((l[0]+rz*.016+7)%14+14)%14-7;const q=izd([l[0],l[1]+Math.sin(t*1.7+l[3])*.2,l[2]]);x.save();x.translate(q[0],q[1]);x.rotate(t*2+l[3]);x.scale(1,Math.cos(t*3+l[3]));x.fillStyle='#8c5a28cc';x.beginPath();x.ellipse(0,0,.05*q[2],.022*q[2],0,0,7);x.fill();x.restore()}
 if(ucan){const o=ucan,v=Math.hypot(...o.v);x.lineCap='round';for(let i=1;i<o.iz.length;i++){x.strokeStyle=`rgba(255,240,214,${i/o.iz.length*.4})`;x.lineWidth=i*.45;x.beginPath();x.moveTo(o.iz[i-1][0],o.iz[i-1][1]);x.lineTo(o.iz[i][0],o.iz[i][1]);x.stroke()}okCiz(o.p,o.v.map(q=>q/v))}
 for(const p of par){const q=izd(p.p);x.save();x.translate(q[0],q[1]);x.rotate(p.o+t*7);x.globalAlpha=cl(p.t*3,0,1);x.fillStyle=p.r;x.fillRect(-p.b*q[2]*1.6,-p.b*q[2]*.22,p.b*q[2]*3.2,Math.max(.7,p.b*q[2]*.44));x.restore()}
 // okçu
 golge([-.25,.01,-.1],.85,.55);if(okc.complete&&okc.naturalWidth){const c=izd([0,1,0]),f=k*965.03/1648.5/.6,kr=atT<.5?(atT<.05?7:atT<.14?8:atT<.32?9:10):Math.min(6,Math.round(cek*6));x.save();x.translate(c[0],c[1]);x.rotate(-np*.12);x.drawImage(okc,kr*336+.5,0,335,655,(120-500)*.6*f,(20-600)*.6*f,336*f,655*f);x.restore()}
 if(cek>.05&&oyuncu){const q=izd(nisan()),r=(lr(30,9,cek)+(cek>=1?Math.sin(t*9)*.6:0))/zm;x.lineWidth=2.4/zm;x.strokeStyle='#0007';x.beginPath();x.arc(q[0],q[1]+.8/zm,r,0,7);x.stroke();x.lineWidth=1.7/zm;x.strokeStyle=cek>=1?'#ffd98a':'#fff';x.beginPath();x.arc(q[0],q[1],r,0,7);x.stroke();x.fillStyle='#fff';x.beginPath();x.arc(q[0],q[1],1.7/zm,0,7);x.fill()}
 x.restore();
 // ışık çerçevesi
 const vg=x.createRadialGradient(W/2,H*.48,H*.45,W/2,H*.5,Math.hypot(W,H)*.56);vg.addColorStop(0,'rgba(20,8,10,0)');vg.addColorStop(1,'rgba(20,8,10,.72)');x.fillStyle=vg;x.fillRect(0,0,W,H);
 const yz=(m,X,Y,b,r,h='center')=>{x.font=`800 ${b}px Georgia,serif`;x.textAlign=h;x.textBaseline='middle';x.lineJoin='round';x.lineWidth=b*.16;x.strokeStyle='rgba(24,8,10,.6)';x.strokeText(m,X,Y);x.fillStyle=r;x.fillText(m,X,Y)};
 for(const y of yaz){const q=izd(y.p),a=q[0]+(0),b=(y.b?40:30)*(1+.6*Math.exp(-y.t*9));x.globalAlpha=cl(2.6-y.t*2.4,0,1);yz(y.s,zx+(a-zx)*zm+34,zy+(q[1]-zy)*zm-26-y.t*46,b,y.b?'#ffcf5e':'#fff3dc');x.globalAlpha=1}
 if(oyuncu){yz(puan,W/2,40,38+gp*16,'#fff3dc');if(rek){const a=1+tacP*.5;x.drawImage(tac,W/2-34*a,66-11*a,22*a,22*a);yz(rek,W/2-6,67,17*a,'#ffd98a','left')}
  for(let i=0;i<3;i++){const v=i<can,a=!v&&i==can?canP:0;x.save();x.translate(36+i*30,38);x.scale(1+a*.6,1+a*.6);x.globalAlpha=v?1:.3+a*.7;x.drawImage(v||a>.4?okI:okS,-14,-14,28,28);x.restore()}
  const g=Math.abs(rz),r=W-44;x.save();x.translate(r,38);x.scale(rz>0?-1:1,1);x.drawImage(ruzI,-15,-15,30,30);x.restore();const y=rz>0?-1:1;for(let i=0;i<3;i++){x.strokeStyle=g>i*1.05+.3?'#ffd98a':'#fff3';x.lineWidth=3;x.lineCap=x.lineJoin='round';const cx=r-40+y*(i-1)*11;x.beginPath();x.moveTo(cx-y*3,32);x.lineTo(cx+y*3,38);x.lineTo(cx-y*3,44);x.stroke()}}};
let son=0,calis=true;const dongu=n=>{if(!calis)return;raf(dongu);let d=Math.min(.05,(n-son)/1000||0);son=n;if(kutu.clientWidth!=W||kutu.clientHeight!=H)boy();if(dur>0){dur-=d;d=0}adim(d);ciz()};
boy();yeni();const h0=izd([hx(),hy(),hd.z]);zx=h0[0];zy=h0[1];raf(dongu);
return{oynuyor:()=>oyuncu&&performance.now()-sonD<9000,kapat(){calis=false;if(ac)ac.close().catch(()=>{});tuval.width=tuval.height=1},_:{get d(){return{hd,rz,puan,can,cek,ucan,ny,np,sap,oyuncu,zm}},ayar(a,b){ny=a;np=b},hx,hy,EL}}};
