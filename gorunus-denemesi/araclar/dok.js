
/* ---- dışa aktarma: askerler, yay, kalkan, at ---- */
const YB=kem.length+3,YO=kem.length+4,V3=(x,y,z)=>new T.Vector3(x,y,z);
const elF=s=>{const a=KP['index_01_'+s],b=KP['pinky_01_'+s],e=a.clone().sub(b).normalize(),c=KP['middle_01_'+s].clone().add(KP['middle_03_'+s]).multiplyScalar(.5),f=KP['hand_'+s].clone().sub(KP['lowerarm_'+s]).normalize();return{e,c,f}};
const birles=(A,B)=>{const n=A.attributes.position.count,g=new T.BufferGeometry;for(const a of['position','color','skinIndex','skinWeight','normal']){const x=A.attributes[a],y=B.attributes[a],r=new Float32Array(x.array.length+y.array.length);r.set(x.array);r.set(y.array,x.array.length);g.setAttribute(a,new T.BufferAttribute(r,x.itemSize))}g.setIndex([...A.index.array,...[...B.index.array].map(i=>i+n)]);return g};
const mkG=D=>{const g=new T.BufferGeometry;g.setAttribute('position',new T.Float32BufferAttribute(D.p,3));g.setAttribute('color',new T.Float32BufferAttribute(D.c,3));g.setAttribute('skinIndex',new T.Float32BufferAttribute(D.b,4));g.setAttribute('skinWeight',new T.Float32BufferAttribute(D.w,4));g.setIndex(D.i);g.computeVertexNormals();return g};
const IP0=(()=>{const{e,c,f}=elF('l');return c.clone().addScaledVector(yonZ(e,f),-.17)})();
function yonZ(e,f){return f.clone().addScaledVector(e,-f.dot(e)).normalize()}
function yayEkle(kiy,o){const D=parca(),{e,c,f}=elF('l'),m=yon(c,e,f),hl=KI.hand_l;
 // kompozit yay: kabzadan geriye kıvrılıp uçları öne dönen iki kol
 const N=18,yol=[];for(let i=0;i<=N;i++){const t=i/N*2-1,a=Math.abs(t);yol.push([Math.sign(t)*(.02+.6*Math.pow(a,.95)),-.21*Math.sin(Math.min(1,a*1.12)*1.75)+.16*Math.max(0,a-.72)/.28])}
 const b0=D.p.length/3;yol.forEach(([y,z],i)=>{const a=Math.abs(i/N*2-1),w=.018-.007*a,d=.013-.006*a;for(const[X,Z]of[[-w,-d],[w,-d],[w,d],[-w,d]]){v.set(X,y,z+Z).applyMatrix4(m);nk(D,v.x,v.y,v.z,a<.14?0x2a1a14:a>.86?0xc79a4a:Z>0?0x6a3a22:0x3a2018,[hl,0,0,0],[1,0,0,0])}});
 for(let i=0;i<N;i++)for(let k=0;k<4;k++){const a=b0+i*4+k,b=b0+i*4+(k+1)%4;D.i.push(a,b,a+4,b,b+4,a+4)}
 // kiriş: uçlar elde, ortası ayrı kemikte
 const uc=[yol[0],yol[N]].map(([y,z])=>V3(0,y,z).applyMatrix4(m));for(const u of uc){const X=V3(1,0,0).transformDirection(m).multiplyScalar(.0035),q=D.p.length/3;for(const[p,b]of[[u,hl],[IP0,YB]])for(const s of[1,-1])nk(D,p.x+X.x*s,p.y+X.y*s,p.z+X.z*s,0xe8dcc0,[b,0,0,0],[1,0,0,0]);D.i.push(q,q+1,q+2,q+1,q+3,q+2)}
 // kirişteki ok: başlangıç noktasında durur, kemiği yerine taşır
 {const o0=D.p.length/3,A=(g,cc)=>{const p=g.attributes.position,s=D.p.length/3;for(let i=0;i<p.count;i++)nk(D,p.getX(i),p.getY(i),p.getZ(i),cc,[YO,0,0,0],[1,0,0,0]);if(g.index)for(const i of g.index.array)D.i.push(i+s);else for(let i=0;i<p.count;i++)D.i.push(i+s)};A(new T.CylinderGeometry(.006,.006,.78,5).rotateX(PI/2).translate(0,0,.39),0xb98a5c);A(new T.ConeGeometry(.013,.06,4).rotateX(PI/2).translate(0,0,.81),0xc8ccd6);for(const r of[0,PI/2])A(new T.PlaneGeometry(.05,.13).rotateX(PI/2).rotateZ(r).translate(0,0,.08),o.tuy||0xf0e6d6)}
 // sadak: sırtta, okları görünür
 {const M4=new T.Matrix4().makeRotationZ(-.5).setPosition(-.05,om-.1,-.17-(o.pelerin?.09:0));kati(D,new T.CylinderGeometry(.062,.048,.5,10,1,false),'spine_03',o.deri||0x4a2f22,M4);kati(D,new T.TorusGeometry(.062,.01,5,12).rotateX(PI/2).translate(0,.24,0),'spine_03',0xc79a4a,M4);for(let i=0;i<8;i++){const x=Math.sin(i*2.4)*.035,z=Math.cos(i*2.4)*.035;kati(D,new T.CylinderGeometry(.005,.005,.2,4).translate(x,.3,z),'spine_03',0xb98a5c,M4);kati(D,new T.BoxGeometry(.034,.09,.004).rotateY(i).translate(x,.37,z),'spine_03',o.tuy||0xf0e6d6,M4)}}
 // belde kınında kılıç
 if(o.kin){const M4=new T.Matrix4().makeRotationX(.75).setPosition(KP.thigh_l.x+.13,bel-.06,-.1);kati(D,new T.BoxGeometry(.022,.8,.05).translate(0,-.2,0),'pelvis',0x3a1a1a,M4);kati(D,new T.BoxGeometry(.03,.022,.14).translate(0,.21,0),'pelvis',0xc79a4a,M4);kati(D,new T.CylinderGeometry(.014,.016,.13,7).translate(0,.28,0),'pelvis',0x2a1a14,M4)}
 return{K:birles(kiy.K,mkG(D)),M:kiy.M}}
{const HB={...ORT,kaftan:0x7d1a22,yaka:0x4a1016,serit:0xc79a4a,kusak:0xc79a4a,pantolon:0x3a2c2a,pelerin:0xa31824,zirh:7,migfer:2,sorguc:0x1c1416,kurk:0x3a2b24};KIY.kahramanY=yayEkle(giydir(HB),{pelerin:1,kin:1});
 KIY.okcu=yayEkle(giydir({...ORT,kaftan:0x4d5f55,yaka:0x33433b,serit:0xb0a888,kusak:0x7a4a2a,pantolon:0x40352f,bork:0x2d4a63,sac:0x2a1c16}),{});
 KIY.dusmanO=yayEkle(giydir({...ORT,kaftan:0x43221f,yaka:0x241616,serit:0x8a4a34,kusak:0x1e1616,pantolon:0x2a2220,bork:0x2a1818,kurk:0x1c1412}),{tuy:0xa84a3a})}
self.DOK=()=>{const out={kl:{},m:{}},k=h,sk=k.dis.children[0].skeleton,B=sk.bones,nb=B.length+2,I4=new T.Matrix4,q1=new T.Quaternion,q2=new T.Quaternion,wp=n=>B[KI[n]].getWorldPosition(V3(0,0,0));
 k.dis.position.set(0,0,0);k.dis.rotation.set(0,0,0);k.mx.stopAllAction();
 const ornek=(a,t)=>{k.mx.stopAllAction();const y=k.mx.clipAction(CL[a]);y.reset();y.enabled=true;y.setEffectiveWeight(1);y.setLoop(T.LoopRepeat);y.play();y.time=Math.min(CL[a].duration*.9995,t%CL[a].duration);k.mx.update(0);k.dis.updateMatrixWorld(true)};
 const al=()=>B.map(b=>[b.quaternion.clone(),b.position.clone()]);
 const rotW=(n,q)=>{const b=B[KI[n]];b.parent.getWorldQuaternion(q1);b.getWorldQuaternion(q2);b.quaternion.copy(q1.invert().multiply(q.clone().multiply(q2)));b.updateMatrixWorld(true)};
 const don=(a,b)=>new T.Quaternion().setFromUnitVectors(a.clone().normalize(),b.clone().normalize());
 const uzuv=(u,l,e,hedef,kutup)=>{const p=wp(u),d=wp(l),c=wp(e),L1=p.distanceTo(d),L2=d.distanceTo(c),y=hedef.clone().sub(p);let D=Math.min(y.length(),(L1+L2)*.995);y.normalize();const ca=cl((L1*L1+D*D-L2*L2)/(2*L1*D),-1,1),kk=kutup.clone().sub(p);kk.addScaledVector(y,-kk.dot(y)).normalize();const di=p.clone().addScaledVector(y,L1*ca).addScaledVector(kk,L1*Math.sqrt(1-ca*ca));rotW(u,don(d.clone().sub(p),di.clone().sub(p)));const d2=wp(l);rotW(l,don(wp(e).sub(d2),p.clone().addScaledVector(y,D).sub(d2)))};
 const bur=(l,e,vek,hed)=>{const f=wp(e).sub(wp(l)).normalize(),a=vek().addScaledVector(f,-vek().dot(f)).normalize(),b=hed.clone().addScaledVector(f,-hed.dot(f)).normalize(),s=Math.atan2(a.clone().cross(b).dot(f),a.dot(b));rotW(l,new T.Quaternion().setFromAxisAngle(f,s))};
 const eks=s=>()=>wp('index_01_'+s).sub(wp('pinky_01_'+s)),yum=s=>wp('middle_01_'+s).add(wp('middle_03_'+s)).multiplyScalar(.5);
 const UST=B.map((b,i)=>{let p=b;while(p){if(p==B[KI.spine_01])return true;p=p.parent}return false});
 const kar=(A,C,w,ust)=>{B.forEach((b,i)=>{if(ust&&!UST[i]){b.quaternion.copy(A[i][0]);b.position.copy(A[i][1])}else{b.quaternion.copy(A[i][0]).slerp(C[i][0],w);b.position.copy(A[i][1]).lerp(C[i][1],w)}});k.dis.updateMatrixWorld(true)};
 const boyun=Object.keys(KI).find(n=>/^neck/.test(n));
 let parmak=null;ornek('Idle_Shield_Loop',0);parmak=al();
 const yumruk=()=>{B.forEach((b,i)=>{if(/index|middle|ring|pinky|thumb/.test(b.name))b.quaternion.copy(parmak[i][0])});k.dis.updateMatrixWorld(true)};
 // yay duruşu: gövde yana döner, sol kol hedefe uzanır, sağ el çeneye çeker
 const nisanAl=(kal,cek)=>{const A=al(),Y=V3(0,1,0),kaf=new T.Quaternion;B[KI.Head].getWorldQuaternion(kaf);yumruk();for(const n of['spine_01','spine_02','spine_03'])rotW(n,new T.Quaternion().setFromAxisAngle(Y,-1.15/3));for(const n of[boyun,'Head'])rotW(n,new T.Quaternion().setFromAxisAngle(Y,.52));
  const ol=wp('upperarm_l'),uz=wp('upperarm_l').distanceTo(wp('lowerarm_l'))+wp('lowerarm_l').distanceTo(wp('hand_l')),bs=wp('Head'),X=lerp(ol.x,bs.x-.06,.6),Yy=bs.y+.02;
  uzuv('upperarm_l','lowerarm_l','hand_l',V3(X,Yy,ol.z+uz*.96),V3(ol.x+.5,Yy-.5,ol.z+.3));rotW('hand_l',don(yum('l').sub(wp('hand_l')),wp('hand_l').sub(wp('lowerarm_l'))));bur('lowerarm_l','hand_l',eks('l'),V3(.12,1,0));
  const sol=yum('l'),kir=sol.clone().add(V3(0,0,-.17)),yan=V3(bs.x-.07,bs.y+.05,bs.z+.1),hed=kir.lerp(yan,cek);for(let i=0;i<3;i++){const s=yum('r').sub(wp('hand_r'));uzuv('upperarm_r','lowerarm_r','hand_r',hed.clone().sub(s),V3(-.6,hed.y+.12,hed.z-.7))}
  if(kal<1){const C=al();kar(A,C,kal)}};
 const kalkanTut=()=>{const A=al(),ol=wp('upperarm_l');const sg=(()=>{const{f}=elF('l'),kk=KP.index_01_l.clone().sub(KP.pinky_01_l).normalize(),n=kk.clone().cross(f),ic=KP.middle_03_l.clone().sub(KP.middle_01_l);return n.dot(ic)>0?-1:1})();
  uzuv('upperarm_l','lowerarm_l','hand_l',V3(ol.x-.24,ol.y-.07,ol.z+.34),V3(ol.x+.35,ol.y-.35,ol.z+.25));bur('lowerarm_l','hand_l',()=>eks('l')().normalize().cross(wp('hand_l').sub(wp('lowerarm_l')).normalize()).multiplyScalar(sg),V3(.1,.12,1))};
 let eyerP=null;const otur=()=>{const p=wp('pelvis');for(const s of['l','r']){const q=s=='l'?1:-1,y=wp('thigh_'+s);uzuv('thigh_'+s,'calf_'+s,'foot_'+s,V3(q*.37,p.y-.6,p.z+.12),V3(q*.75,p.y-.15,p.z+.75));const f=wp('ball_'+s).sub(wp('foot_'+s));rotW('foot_'+s,don(f,V3(q*.12,-.12,1)))}eyerP??=wp('pelvis')};
 const du=(t,a,b)=>{t=cl((t-a)/(b-a),0,1);return t*t*(3-2*t)};
 const TN=[];const ekle=(ad,d,fps,pz,{e=0,ok=null}={})=>TN.push({ad,d,fps,pz,e,ok});
 const HZ={Walk_Loop:.25,Jog_Fwd_Loop:.62,Sprint_Loop:.95,Roll:.5};
 for(const[a,f]of Object.entries({Idle_Loop:24,Idle_Shield_Loop:24,Idle_Talking_Loop:20,Walk_Loop:40,Jog_Fwd_Loop:60,Sprint_Loop:60,Crouch_Fwd_Loop:24,Sword_Regular_A:60,Sword_Regular_B:60,Sword_Regular_C:50,Sword_Attack:50,Hit_Chest:60,Death01:36,Roll:50}))ekle(a,CL[a].duration,f,t=>ornek(a,t),{e:HZ[a]??.12});
 const son=(a,n)=>CL[a].duration;
 ekle('Yay_Cek',.62,60,t=>{ornek('Idle_Loop',0);nisanAl(du(t,0,.26),du(t,.18,.6))},{ok:t=>t>.1});
 ekle('Yay_Yuru_Loop',CL.Walk_Loop.duration,36,t=>{ornek('Walk_Loop',t);nisanAl(1,1)},{ok:t=>true,e:.2});
 ekle('Yay_At',.5,60,t=>{ornek('Idle_Loop',0);nisanAl(1-du(t,.2,.48),t<.03?.6:0)},{});
 ekle('Kalkan_Loop',CL.Idle_Shield_Loop.duration,16,t=>{ornek('Idle_Shield_Loop',t);kalkanTut()});
 ekle('Kalkan_Yuru_Loop',CL.Walk_Loop.duration,36,t=>{ornek('Walk_Loop',t);const A=al();ornek('Idle_Shield_Loop',0);const C=al();kar(A,C,.7,true);kalkanTut()},{e:.2});
 const bin=t=>{ornek('Driving_Loop',t);otur()};
 ekle('At_Loop',CL.Driving_Loop.duration,30,bin,{e:.75});
 for(const[ad,a,d]of[['At_Vur_A','Sword_Regular_A',.43],['At_Vur_B','Sword_Regular_B',.53],['At_Vur_C','Sword_Attack',1.5]])ekle(ad,d,a=='Sword_Attack'?36:60,t=>{bin(0);const A=al();ornek(a,t);const C=al();kar(A,C,du(t,0,.1)*(1-du(t,d-.12,d)),true)},{e:.6});
 ekle('At_Yay_Cek',.62,50,t=>{bin(0);nisanAl(du(t,0,.26),du(t,.18,.6))},{ok:t=>t>.1,e:.6});
 ekle('At_Yay_At',.5,50,t=>{bin(0);nisanAl(1-du(t,.2,.48),t<.03?.6:0)},{e:.6});
 let n=0;for(const c of TN){c.f=Math.max(2,Math.round(c.d*c.fps));out.kl[c.ad]=[n,c.f,c.d,c.fps];c.o=n;n+=c.f}
 const d=new Float32Array(nb*3*n*4),m=new T.Matrix4,E=new T.Euler,Q=new T.Quaternion,koyM=(M,s,i)=>{const g=M.elements,q=(s*nb*3+i*3)*4;for(let r=0;r<3;r++)d.set([g[r],g[r+4],g[r+8],g[r+12]],q+r*4)};
 for(const c of TN){const w=2*PI*Math.max(1,Math.round((3+c.e*6)*c.d/6.283))/c.d;for(let f=0;f<c.f;f++){const t=c.ad.endsWith('Loop')?f/c.f*c.d:f/(c.f-1)*c.d*.999;c.pz(t);k.pe.forEach((b,i)=>{E.set(.05+c.e*(.34-i*.06)+Math.sin(w*t-i*.9)*(.03+c.e*.07),Math.sin(w*t-i)*.03,0);b.quaternion.copy(k.q0[i]).multiply(Q.setFromEuler(E))});k.dis.updateMatrixWorld(true);
   B.forEach((b,i)=>{m.multiplyMatrices(b.matrixWorld,sk.boneInverses[i]);koyM(m,c.o+f,i)});
   if(c.ok&&c.ok(t)){const r=yum('r'),l=yum('l');koyM(m.makeTranslation(r.x-IP0.x,r.y-IP0.y,r.z-IP0.z),c.o+f,YB);const z=l.sub(r).normalize(),x=V3(0,1,0).cross(z).normalize(),y=z.clone().cross(x);koyM(m.makeBasis(x,y,z).setPosition(r),c.o+f,YO)}
   else{const b=B[KI.hand_l];koyM(m.multiplyMatrices(b.matrixWorld,sk.boneInverses[KI.hand_l]),c.o+f,YB);const e=yum('l');koyM(m.makeScale(0,0,0).setPosition(e),c.o+f,YO)}}}
 const b64=a=>{const u=new Uint8Array(a.buffer,a.byteOffset,a.byteLength);let s='';for(let i=0;i<u.length;i+=32768)s+=String.fromCharCode(...u.subarray(i,i+32768));return btoa(s)};
 out.nb=nb;out.n=n;out.tex=b64(d);out.pelvis=eyerP.toArray();
 const UW=i=>/spine_01/.test(kem[i]?.name)?.45:(i>=kem.length&&i<YB)||i==YB||i==YO||UST[i]?1:0;
 const az=(g,o,uw=UW)=>{const p=new Float32Array(g.attributes.position.array),ix=new Uint32Array(g.index.array);const y=o==1?ix:MeshoptSimplifier.simplify(ix,p,3,Math.floor(ix.length*o/3)*3,.06,['Prune'])[0];const u=new Map,yi=new Uint32Array(y.length);y.forEach((v,i)=>{if(!u.has(v))u.set(v,u.size);yi[i]=u.get(v)});const r={i:b64(yi)},us=new Float32Array(u.size);for(const[a,q]of[['position',3],['normal',3],['color',3],['skinIndex',4],['skinWeight',4]]){const s=g.attributes[a],arr=new Float32Array(u.size*q);for(const[e,j]of u)for(let c=0;c<q;c++)arr[j*q+c]=s.array[e*q+c];r[a]=b64(arr)}const si=g.attributes.skinIndex.array,sw=g.attributes.skinWeight.array;for(const[e,j]of u)for(let c=0;c<4;c++)us[j]+=uw(si[e*4+c])*sw[e*4+c];r.ust=b64(us);return r};
 for(const[t,l]of Object.entries({kahraman:[1],kahramanY:[1],kilicli:[.6,.22,.09],mizrakli:[.6,.22,.09],okcu:[.6,.22,.09],koylu:[.6,.22,.09],dusman:[.6,.22,.09],dusmanM:[.6,.22,.09],dusmanO:[.6,.22,.09]}))out.m[t]=l.map(o=>[KIY[t].K,KIY[t].M].filter(x=>x).map(g=>az(g,o)));
 /* ---- at ---- */
 {atM.stopAllAction();at.position.set(0,0,0);at.rotation.set(0,0,0);const ms=[];atG.traverse(o=>{if(o.isSkinnedMesh)ms.push(o)});at.updateMatrixWorld(true);const S=ms[0].skeleton.bones,N=S.length,W0=S.map(b=>b.matrixWorld.clone().invert());
  let P=[],F=[],Bz=[];const an=new Map;for(const o of ms){const g=o.geometry,p=g.attributes.position,si=g.attributes.skinIndex,sw=g.attributes.skinWeight,yer=[],koyu=o.material.color.r<.05;for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);o.applyBoneTransform(i,v);v.applyMatrix4(o.matrixWorld);const a=[v.x,v.y,v.z].map(x=>Math.round(x*400)).join();let j=an.get(a);if(j==null){j=P.length;an.set(a,j);P.push([v.x,v.y,v.z]);const w=new Float32Array(N);for(let c=0;c<4;c++)w[S.indexOf(o.skeleton.bones[si['get'+'XYZW'[c]](i)])]+=sw['get'+'XYZW'[c]](i);Bz.push(w)}yer.push(j)}for(let i=0;i<g.index.count;i+=3){const a=yer[g.index.getX(i)],b=yer[g.index.getX(i+1)],c=yer[g.index.getX(i+2)];if(a!=b&&b!=c&&a!=c)F.push([a,b,c,koyu])}}
  // Loop bölmesi: köşeli gövde yumuşar
  for(let it=0;it<2;it++){const ke=new Map,ko=P.map(()=>new Set),sn=P.map(()=>[]);for(const[a,b,c]of F)for(const[x,y,z]of[[a,b,c],[b,c,a],[c,a,b]]){const q=x<y?x+'_'+y:y+'_'+x;(ke.get(q)??ke.set(q,[x,y,[]]).get(q))[2].push(z);ko[x].add(y);ko[y].add(x)}for(const[x,y,z]of ke.values())if(z.length!=2){sn[x].push(y);sn[y].push(x)}
   const kt=(l)=>{const p=[0,0,0],w=new Float32Array(N);for(const[i,k]of l){for(let c=0;c<3;c++)p[c]+=P[i][c]*k;for(let c=0;c<N;c++)w[c]+=Bz[i][c]*k}return[p,w]};const nP=[],nB=[],yk=new Map;P.forEach((_,i)=>{const s=sn[i],l=[...ko[i]];let r;if(s.length==2)r=kt([[i,.75],[s[0],.125],[s[1],.125]]);else if(s.length)r=kt([[i,1]]);else{const n=l.length,be=(it?1:.72)*(n==3?3/16:3/(8*n));r=kt([[i,1-n*be],...l.map(j=>[j,be])])}nP.push(r[0]);nB.push(r[1])});
   for(const[q,[x,y,z]]of ke){const r=z.length==2?kt([[x,.375],[y,.375],[z[0],.125],[z[1],.125]]):kt([[x,.5],[y,.5]]);yk.set(q,nP.length);nP.push(r[0]);nB.push(r[1])}const e=(x,y)=>yk.get(x<y?x+'_'+y:y+'_'+x),nF=[];for(const[a,b,c,k]of F){const p=e(a,b),q=e(b,c),r=e(c,a);nF.push([a,p,r,k],[p,b,q,k],[r,q,c,k],[p,q,r,k])}P=nP;Bz=nB;F=nF}
  const D=parca(),top4=w=>{const l=[...w].map((x,i)=>[x,i]).sort((a,b)=>b[0]-a[0]).slice(0,4),t=l.reduce((a,x)=>a+x[0],0)||1;return[l.map(x=>x[1]),l.map(x=>x[0]/t)]};
  const bb=new T.Box3;P.forEach(p=>bb.expandByPoint(V3(...p)));const BZ=P.map(top4b);function top4b(_,i){return top4(Bz[i])}const adN=i=>S[BZ[i][0][0]].name;
  const doru=new T.Color(0x82492b),siyah=new T.Color(0x17100e),acik=new T.Color(0xa66b3f);const kop={};const rk=(i,koyu)=>{const[x,y,z]=P[i],c=doru.clone().lerp(acik,cl(1-(y-bb.max.y*.35)/.5,0,1)*.35);if(koyu)return siyah;c.lerp(siyah,cl((.52-y)/.22,0,1)*.92);if(/Head/.test(adN(i))){c.lerp(siyah,cl((z-(bb.max.z-.2))/.16,0,1)*.7);if(Math.abs(x)<.035&&y>bb.max.y*.7&&z>bb.max.z-.5)c.set(0xd8cfc4)}return c};
  for(const[a,b,c,k]of F){for(const i of[a,b,c]){const q=i+(k?'k':'');kop[q]??=nk(D,...P[i],rk(i,k),...BZ[i])}D.i.push(...[a,b,c].map(i=>kop[i+(k?'k':'')]))}
  // gövdeye oturan örtü, eyer ve kayışlar
  const gov=P.map((p,i)=>i).filter(i=>!/Leg|Foot|Tail|Neck|Head/.test(adN(i))),sirt=gov.reduce((m,i)=>Math.abs(P[i][2])<.12&&P[i][1]>m?P[i][1]:m,0);let alt=9;gov.forEach(i=>{if(Math.abs(P[i][2])<.2)alt=Math.min(alt,P[i][1])});const ox=(sirt+alt)/2,zs=0;
  const yr=(z,a)=>{const X=Math.sin(a),Y=Math.cos(a);let m=.05;for(const i of gov){const p=P[i];if(Math.abs(p[2]-z)>.09)continue;const r=p[0]*X+(p[1]-ox)*Y,t=Math.abs(p[0]*Y-(p[1]-ox)*X);if(t<.07&&r>m)m=r}return m};
  const yakin=(x,y,z)=>{let m=9,e=0;for(const i of gov){const p=P[i],d=(p[0]-x)**2+(p[1]-y)**2+(p[2]-z)**2;if(d<m){m=d;e=i}}return BZ[e]};
  const yama=(z0,z1,a0,nz,na,kal,rkF)=>{const b0=D.p.length/3;for(let j=0;j<=nz;j++)for(let i=0;i<=na;i++){const z=lerp(z0,z1,j/nz),a=lerp(-a0,a0,i/na),r=yr(z,a)+(typeof kal=='function'?kal(j/nz,i/na):kal),x=Math.sin(a)*r,y=ox+Math.cos(a)*r;nk(D,x,y,z,rkF(j/nz,i/na),...yakin(x,y,z))}for(let j=0;j<nz;j++)for(let i=0;i<na;i++){const a=b0+j*(na+1)+i,b=a+1,c=a+na+1,e=c+1;D.i.push(a,c,b,b,c,e)}};
  yama(zs-.42,zs+.34,1.75,14,30,.022,(j,i)=>{const e=Math.min(j,1-j)*14,g=Math.min(i,1-i)*30;return e<.9||g<.9?0xc79a4a:e<2.1||g<2.1?0x3a0e14:0x8a1a24});
  yama(zs-.24,zs+.2,.95,12,16,(j,i)=>.045+.1*Math.pow(Math.abs(j*2-1),3)*Math.max(0,1-Math.abs(i*2-1)*1.4),(j,i)=>Math.min(j,1-j)<.05||Math.min(i,1-i)<.05?0x2a1610:0x55301e);
  yama(zs-.03,zs+.03,3.1,2,34,.035,()=>0x2a1610);
  for(const s of[1,-1])for(const[a,b]of[[.95,1.95]]){const g=new T.TorusGeometry(.055,.009,5,12).rotateY(PI/2),r=yr(zs+.1,s*1.9)+.05;const x=Math.sin(s*1.9)*r,y=ox+Math.cos(1.9)*r;g.translate(x,y-.05,zs+.1);const w=yakin(x,y,zs),p=g.attributes.position,o=D.p.length/3;for(let i=0;i<p.count;i++)nk(D,p.getX(i),p.getY(i),p.getZ(i),0x9aa0ab,...w);for(const i of g.index.array)D.i.push(i+o)}
  // başlık ve dizgin
  const bas=P.map((p,i)=>i).filter(i=>/Head/.test(adN(i))),bz=bas.map(i=>P[i][2]),z0=Math.min(...bz),z1=Math.max(...bz),hb=S.findIndex(b=>b.name=='Head'),halka=(t,c)=>{const z=lerp(z0,z1,t),l=bas.filter(i=>Math.abs(P[i][2]-z)<.07);if(l.length<4)return null;const xs=l.map(i=>Math.abs(P[i][0])),ys=l.map(i=>P[i][1]),a=Math.max(...xs)+.012,y0=Math.min(...ys)-.01,y1=Math.max(...ys)+.01,g=new T.TorusGeometry(1,.012/((a+(y1-y0)/2)/2),5,20).scale(a,(y1-y0)/2,.6*a),p=g.attributes.position,o=D.p.length/3;for(let i=0;i<p.count;i++)nk(D,p.getX(i),p.getY(i)+(y0+y1)/2,p.getZ(i)+z,c,[hb,0,0,0],[1,0,0,0]);for(const i of g.index.array)D.i.push(i+o);return[a,(y0+y1)/2,z]};
  const u=halka(.72,0x8a1a24);if(u)for(const s of[1,-1]){const A=V3(s*u[0],u[1],u[2]),Z=V3(s*.05,sirt+.13,zs+.24),o=D.p.length/3,w=yakin(0,sirt,zs+.2),nn=10;for(let i=0;i<=nn;i++){const t=i/nn,p=A.clone().lerp(Z,t);p.x+=s*.16*Math.sin(t*PI);p.y-=.1*Math.sin(t*PI);for(const e of[.011,-.011])nk(D,p.x,p.y+e,p.z,0x2a1610,[hb,w[0][0],0,0],[1-t,t,0,0])}for(let i=0;i<nn;i++){const a=o+i*2;D.i.push(a,a+1,a+2,a+1,a+3,a+2)}}
  const g=mkG(D),ts=[];let nn=0;out.atkl={};for(const[a,f]of[['Idle',20],['Walk',36],['Run',60],['Death',36],['Jump',30]]){const c=atK[a],F=Math.max(2,Math.round(c.duration*f));out.atkl[a=='Death'||a=='Jump'?a:a+'_Loop']=[nn,F,c.duration,f];ts.push([a,nn,F,f]);nn+=F}
  const td=new Float32Array(N*3*nn*4),ey=[],sw=yakin(0,sirt,zs);for(const[a,o,F,f]of ts){atM.stopAllAction();const y=atM.clipAction(atK[a]);y.reset();y.enabled=true;y.setEffectiveWeight(1);y.setLoop(T.LoopRepeat);y.play();atM.timeScale=1;for(let i=0;i<F;i++){y.time=Math.min(atK[a].duration*.999,i/f);atM.update(0);at.updateMatrixWorld(true);const M=S.map((b,k)=>new T.Matrix4().multiplyMatrices(b.matrixWorld,W0[k]));M.forEach((x,k)=>{const e=x.elements,q=((o+i)*N*3+k*3)*4;for(let r=0;r<3;r++)td.set([e[r],e[r+4],e[r+8],e[r+12]],q+r*4)});const p=V3(0,0,0);for(let c=0;c<4;c++)p.addScaledVector(V3(0,sirt+.045,zs-.02).applyMatrix4(M[sw[0][c]]),sw[1][c]);ey.push(+p.y.toFixed(3),+p.z.toFixed(3))}}
  out.at={nb:N,n:nn,tex:b64(td),eyer:ey};out.m.at=[1,.3,.1].map(o=>[az(g,o,()=>0)]);out.atb=[bb.min.toArray(),bb.max.toArray(),sirt,alt]}
 return JSON.stringify(out)};
