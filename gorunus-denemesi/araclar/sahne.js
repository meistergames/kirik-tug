import * as T from 'three';
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js';
import {MeshoptSimplifier} from 'meshoptimizer';
import {clone} from 'three/addons/utils/SkeletonUtils.js';
await MeshoptSimplifier.ready;MeshoptSimplifier.useExperimentalFeatures=true;
const $=i=>document.getElementById(i),PI=Math.PI,cl=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,k)=>a+(b-a)*k,coarse=matchMedia('(pointer:coarse)').matches;
let sd=11;const R=()=>(sd=(sd*16807)%2147483647)/2147483647;
const S=$('s'),cv=$('c'),rn=new T.WebGLRenderer({canvas:cv,antialias:!coarse,powerPreference:'high-performance'});
rn.toneMapping=T.ACESFilmicToneMapping;rn.toneMappingExposure=1.05;rn.shadowMap.enabled=true;rn.shadowMap.type=T.PCFSoftShadowMap;
const sc=new T.Scene(),cam=new T.PerspectiveCamera(50,2,.1,420);let pr=Math.min(devicePixelRatio||1,coarse?1.5:2),W=1,H=1,rot=false;
function boyut(){const w=innerWidth,h=innerHeight;rot=coarse&&h>w;W=rot?h:w;H=rot?w:h;S.style.width=W+'px';S.style.height=H+'px';S.style.transform=rot?`translateX(${w}px) rotate(90deg)`:'none';rn.setPixelRatio(pr);rn.setSize(W,H,false);cam.aspect=W/H;cam.updateProjectionMatrix()}
addEventListener('resize',boyut);boyut();const pt=e=>rot?{x:e.clientY,y:innerWidth-e.clientX}:{x:e.clientX,y:e.clientY};
/* ışık ve gök */
const hemi=new T.HemisphereLight(),sun=new T.DirectionalLight();sun.castShadow=true;sun.shadow.mapSize.set(coarse?1024:2048,coarse?1024:2048);Object.assign(sun.shadow.camera,{left:-20,right:20,top:20,bottom:-20,near:1,far:110});sun.shadow.bias=-.0006;sun.shadow.normalBias=.03;sc.add(hemi,sun,sun.target);sc.fog=new T.Fog(0,20,120);
const gokM=new T.ShaderMaterial({side:T.BackSide,depthWrite:false,fog:false,uniforms:{a:{value:new T.Color},b:{value:new T.Color},g:{value:new T.Color},d:{value:new T.Vector3}},vertexShader:'varying vec3 v;void main(){v=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
 fragmentShader:'varying vec3 v;uniform vec3 a,b,g,d;float n(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}float s(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(n(i),n(i+vec2(1,0)),f.x),mix(n(i+vec2(0,1)),n(i+1.),f.x),f.y);}void main(){vec3 q=normalize(v);float h=max(q.y,0.);vec3 c=mix(a,b,pow(h,.55));float t=max(dot(q,d),0.);c+=g*(pow(t,8.)*.35+pow(t,60.)*.5+smoothstep(.9985,.9992,t)*2.5);vec2 p=q.xz/(h+.12)*1.6;float k=s(p)*.55+s(p*2.3)*.3+s(p*5.)*.15;c=mix(c,mix(a*1.15,g,.35)+.04,smoothstep(.5,.85,k)*smoothstep(.02,.25,h)*.55);gl_FragColor=vec4(c,1.);\n#include <tonemapping_fragment>\n#include <colorspace_fragment>\n}'});
const gok=new T.Mesh(new T.SphereGeometry(300,32,20),gokM);gok.frustumCulled=false;sc.add(gok);
const ates=new T.PointLight(0xff8a3c,0,16,1.6);ates.position.set(4.2,1.1,3);sc.add(ates);
let gece=false;const pm=new T.PMREMGenerator(rn);let env=null;
function isik(){const o=gece?{h:[0x6f8ad0,0x2a2a3a,2],s:[0xa9c0ff,2],f:0x1c2740,n:14,r:95,a:0x26345a,b:0x080d1e,g:0x6f88c8,d:[-.5,.62,.5],at:70}:{h:[0xd6dcf5,0x8a6a52,2.3],s:[0xffbe86,4.6],f:0xd59a78,n:28,r:150,a:0xe9a77c,b:0x5a6a9c,g:0xffb265,d:[-.6,.5,.5],at:26};
 hemi.color.set(o.h[0]);hemi.groundColor.set(o.h[1]);hemi.intensity=o.h[2];sun.color.set(o.s[0]);sun.intensity=o.s[1];sc.fog.color.set(o.f);sc.fog.near=o.n;sc.fog.far=o.r;const u=gokM.uniforms;u.a.value.set(o.a);u.b.value.set(o.b);u.g.value.set(o.g);u.d.value.set(...o.d).normalize();ates.taban=o.at;$('isik').textContent=gece?'Akşam':'Gece';
 const t=new T.Scene();t.add(new T.Mesh(gok.geometry,gokM));env?.dispose();env=pm.fromScene(t,.03,.1,500);sc.environment=env.texture;sc.traverse(m=>{if(m.material&&m.material.envMapIntensity!=null)m.material.envMapIntensity=m.material.metalness>.5?1.1:.35})}
/* zemin */
const yol=(x,z)=>{const a=Math.abs(x-Math.sin(z*.12)*1.6),b=Math.hypot(x,z-1);return Math.max(cl(1.6-a*.55,0,1),cl(1.7-b/5.2,0,1))};
const yer=(x,z)=>{const r=Math.hypot(x,z);return cl((r-20)/30,0,1)*(1.4*Math.sin(x*.07+1)*Math.cos(z*.06)+.5*Math.sin(x*.15+z*.1))+Math.max(0,r-45)*.12};
{const g=new T.PlaneGeometry(240,240,150,150).rotateX(-PI/2),p=g.attributes.position,c=[],k=new T.Color(),o1=new T.Color(0x5d6b34),o2=new T.Color(0x8a8040),to=new T.Color(0x7a5a42);for(let i=0;i<p.count;i++){const x=p.getX(i),z=p.getZ(i);p.setY(i,yer(x,z));k.copy(o1).lerp(o2,.5+.5*Math.sin(x*.21+Math.sin(z*.17)*2)).lerp(to,yol(x,z)*.92);c.push(k.r,k.g,k.b)}g.setAttribute('color',new T.Float32BufferAttribute(c,3));g.computeVertexNormals();
 const n=256,q=document.createElement('canvas');q.width=q.height=n;const x=q.getContext('2d'),d=x.createImageData(n,n);for(let i=0;i<n*n;i++){const v=205+R()*50;d.data.set([v,v,v,255],i*4)}x.putImageData(d,0,0);x.globalAlpha=.35;for(let i=0;i<260;i++){x.fillStyle=R()<.5?'#999':'#fff';x.beginPath();x.ellipse(R()*n,R()*n,2+R()*6,1+R()*3,R()*3,0,7);x.fill()}const t=new T.CanvasTexture(q);t.wrapS=t.wrapT=T.RepeatWrapping;t.repeat.set(70,70);t.colorSpace=T.SRGBColorSpace;t.anisotropy=4;
 const m=new T.Mesh(g,new T.MeshStandardMaterial({map:t,vertexColors:true,roughness:1}));m.receiveShadow=true;sc.add(m)}
/* yükleme */
const mgr=new T.LoadingManager(),gl=new GLTFLoader(mgr);let son=0;const yuk=(f,b)=>new Promise((r,h)=>gl.load(f,r,e=>{son+=e.loaded-(b.o||0);b.o=e.loaded;$('yb').style.width=cl(son/3.1e6*100,4,100)+'%'},h));
let gi,ga,gd;try{[gi,ga,gd]=await Promise.all([yuk('insan.glb',{}),yuk('at.glb',{}),yuk('dunya.glb',{})])}catch(e){$('ym').textContent='Modeller yüklenemedi. Sayfayı yenile.';throw e}
/* dünya */
const P={};gd.scene.updateMatrixWorld(true);gd.scene.traverse(o=>{if(o.name.startsWith('P_'))P[o.name.slice(2)]=o;if(o.isMesh){o.castShadow=o.receiveShadow=true;const m=o.material;if(/Leaves|Grass|Flowers|Vine/.test(m.name)){m.alphaTest=.45;m.transparent=false;m.side=T.DoubleSide;m.roughness=1;m.metalness=0;if(/TwistedTree/.test(m.name))m.color.set(0x5f7a3a);if(/Grass/.test(m.name))m.color.set(0xb9b070);if(/Pine/.test(m.name))m.color.set(0x8f9c78)}}});
const koy=(n,x,y,z,r=0,s=1,g=sc)=>{const o=P[n].clone();o.position.set(x,y,z);o.rotation.set(0,r,0);o.scale.setScalar(s);g.add(o);return o};
function cok(n,l,golge=true){P[n].updateMatrixWorld(true);const iv=P[n].matrixWorld.clone().invert(),m=new T.Matrix4,q=new T.Quaternion,e=new T.Euler;P[n].traverse(o=>{if(!o.isMesh)return;const i=new T.InstancedMesh(o.geometry,o.material,l.length),b=iv.clone().multiply(o.matrixWorld);l.forEach(([x,z,s,r],k)=>{m.compose(new T.Vector3(x,yer(x,z)-.05,z),q.setFromEuler(e.set(0,r,0)),new T.Vector3(s,s,s)).multiply(b);i.setMatrixAt(k,m)});i.castShadow=golge;i.receiveShadow=true;i.frustumCulled=false;sc.add(i)})}
const EV=[];
function ev(x,z,r,{d=4,kat=1,tas=true}={}){const g=new T.Group();g.position.set(x,yer(x,z),z);g.rotation.y=r;sc.add(g);EV.push({x,z,g});const w=3;
 for(let k=0;k<kat;k++){const y=k*3,t=tas&&!k?'Wall_UnevenBrick_':'Wall_Plaster_',du=t+'Straight',pe=t+(tas&&!k?'Window_Wide_Round':'Window_Wide_Flat'),ka=t+'Door_Flat';
  for(let i=0;i<w;i++){const px=(i-1)*2,on=!k&&i==1?ka:k||i!=1?pe:du;koy(on,px,y,d,0,1,g);koy(i==1&&k?pe:!tas||k?'Wall_Plaster_WoodGrid':du,px,y,-d,PI,1,g);if(on==pe&&pe.endsWith('Flat')){koy('Window_Wide_Flat1',px,y,d,0,1,g);koy('WindowShutters_Wide_Flat_Open',px,y,d,0,1,g)}if(on==ka)koy('Door_1_Flat',px-.52,y,d,0,1,g)}
  for(let i=0;i<d;i++){const pz=(i-(d-1)/2)*2,n=i%2?(tas&&!k?du:'Wall_Plaster_WoodGrid'):pe;for(const q of[1,-1]){koy(n,q*3,y,pz,q*PI/2,1,g);if(n==pe&&pe.endsWith('Flat'))koy('Window_Wide_Flat1',q*3,y,pz,q*PI/2,1,g)}}
  for(const a of[-3,3])for(const b of[-d,d])koy('Corner_Exterior_Wood',a,y,b,0,1.02,g)}
 const y=kat*3;koy('Roof_RoundTiles_6x8',0,y,0,0,1,g);koy('Roof_Front_Brick6',0,y,d,0,1,g);koy('Roof_Front_Brick6',0,y,-d,PI,1,g);koy('Prop_Chimney',1.6,y+1.2,-1.4,0,1,g)}
ev(-11,4,PI/2);ev(-10,16,PI*.62,{kat:2});ev(11,2,-PI/2,{kat:2});ev(12,15,-PI*.6,{tas:false});ev(2,25,PI);ev(-12,-9,PI*.42,{tas:false});ev(13,-11,-PI*.45);
koy('Prop_Wagon',5.6,0,-3.4,.7);for(const[x,z,r,s]of[[6.9,5.2,.3,1],[7.6,6.1,1,.8],[6.8,5.3,.9,.6]])koy('Prop_Crate',x,s==.6?1:0,z,r,s);for(let i=0;i<5;i++){koy('Prop_WoodenFence_Single',-7.2+i*.12,0,-3-i*2,PI/2+.05);koy('Prop_WoodenFence_Single',8+i*.1,yer(8,-16-i*2),-17-i*2,PI/2)}
const uz=(n,a,b,s0,s1)=>{const l=[];let q=0;while(l.length<n&&q++<n*20){const t=R()*2*PI,r=a+R()*(b-a),x=Math.sin(t)*r,z=Math.cos(t)*r;if(yol(x,z)>.25||EV.some(e=>Math.hypot(e.x-x,e.z-z)<6)||Math.hypot(x,z+37)<19)continue;l.push([x,z,s0+R()*(s1-s0),R()*6])}return l},az=coarse?.6:1;
cok('Pine_1',uz(46*az|0,33,85,.9,1.7));cok('Pine_3',uz(40*az|0,30,85,.9,1.7));cok('CommonTree_1',uz(9,21,40,.8,1.15));cok('CommonTree_3',[[-5.5,10.5,.85,1],[7,20,.9,2],[-19,1,1,3],[20,6,.95,4]]);
cok('Grass_Common_Short',uz(650*az|0,5,42,.28,.5),false);cok('Grass_Common_Tall',uz(260*az|0,7,44,.28,.48),false);cok('Flower_3_Group',uz(26,7,28,.25,.4),false);cok('Rock_Medium_1',uz(12,28,60,.3,1));cok('Rock_Medium_2',uz(12,26,60,.3,1));cok('Fern_1',uz(30,12,40,.3,.6),false);
/* ateş */
const alev=[];for(let i=0;i<5;i++){const m=new T.Mesh(new T.ConeGeometry(.16-.02*i,.7-.08*i,7).translate(0,.33,0),new T.MeshBasicMaterial({color:[0xff5a18,0xff8a2a,0xffc060,0xff7020,0xffe0a0][i],transparent:true,opacity:.85,fog:false}));m.position.set(4.2+(i%2-.5)*.16,.12,3+(i>2?.1:-.08));sc.add(m);alev.push(m)}
{const m=new T.MeshStandardMaterial({color:0x3a261c,roughness:1});for(let i=0;i<5;i++){const o=new T.Mesh(new T.CylinderGeometry(.07,.08,.9,7).rotateZ(PI/2-.2),m);o.position.set(4.2,.12,3);o.rotation.y=i*1.25;o.castShadow=true;sc.add(o)}}

/* ---------- insan: gövdeyi giydir ---------- */
let kay=null;gi.scene.updateMatrixWorld(true);gi.scene.traverse(o=>{if(o.isSkinnedMesh){kay??=[];kay.push(o)}});
const kem=kay[0].skeleton.bones,KI={};kem.forEach((b,i)=>KI[b.name]=i);const KP={};const v=new T.Vector3;kem.forEach(b=>KP[b.name]=b.getWorldPosition(new T.Vector3));
const hamP=[],hamN=[],hamB=[],hamW=[],hamI=[];{let o=0;for(const m of kay){const g=m.geometry,p=g.attributes.position,si=g.attributes.skinIndex,sw=g.attributes.skinWeight;for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);m.applyBoneTransform(i,v);v.applyMatrix4(m.matrixWorld);hamP.push(v.x,v.y,v.z);hamB.push([0,1,2,3].map(k=>KI[m.skeleton.bones[si['get'+'XYZW'[k]](i)].name]));hamW.push([0,1,2,3].map(k=>sw['get'+'XYZW'[k]](i)))}
  const ix=g.index;for(let i=0;i<ix.count;i++)hamI.push(ix.getX(i)+o);o+=p.count}
 const g=new T.BufferGeometry;g.setAttribute('position',new T.Float32BufferAttribute(hamP,3));g.setIndex(hamI);g.computeVertexNormals();hamN.push(...g.attributes.normal.array)}
const adi=i=>{const w=hamW[i];let m=0;for(let k=1;k<4;k++)if(w[k]>w[m])m=k;return kem[hamB[i][m]].name};
const DOM=hamW.map((_,i)=>adi(i));
export const teshis={KP,DOM,hamP,hamB};
function parca(){return{p:[],c:[],b:[],w:[],i:[]}}
const kc=new T.Color,nk=(D,x,y,z,c,b,w)=>{D.p.push(x,y,z);kc.set(c);D.c.push(kc.r,kc.g,kc.b);D.b.push(...b);D.w.push(...w);return D.p.length/3-1};
function kati(D,g,kemik,c,m){if(m)g.applyMatrix4(m);const p=g.attributes.position,o=D.p.length/3,b=[KI[kemik],0,0,0];for(let i=0;i<p.count;i++)nk(D,p.getX(i),p.getY(i),p.getZ(i),typeof c=='function'?c(p.getX(i),p.getY(i),p.getZ(i)):c,b,[1,0,0,0]);if(g.index)for(let i=0;i<g.index.count;i++)D.i.push(g.index.getX(i)+o);else for(let i=0;i<p.count;i++)D.i.push(i+o)}
// gövde yarıçapı: zırh ve etek buna oturur
function yari(y,a){const x=Math.sin(a),z=Math.cos(a);let m=.1;for(let i=0;i<DOM.length;i++){if(!/spine|pelvis|clavicle/.test(DOM[i]))continue;const py=hamP[i*3+1];if(Math.abs(py-y)>.045)continue;const r=hamP[i*3]*x+(hamP[i*3+2])*z,t=Math.abs(hamP[i*3]*z-hamP[i*3+2]*x);if(t<.06&&r>m)m=r}return m}
// kaftan: manken kasları görünmesin diye gövde yumuşatılır, dikişler kapanır
const hamT=hamP.slice(),hamNt=hamN.slice();{const an=new Map,gr=[],gi_=[];for(let i=0;i<DOM.length;i++){const k=[0,1,2].map(c=>Math.round(hamP[i*3+c]*2000)).join();let j=an.get(k);if(j==null){j=gr.length;an.set(k,j);gr.push([])}gr[j].push(i);gi_.push(j)}
 const km=gr.map(()=>new Set);for(let i=0;i<hamI.length;i+=3)for(const[a,b]of[[0,1],[1,2],[2,0]]){const x=gi_[hamI[i+a]],y=gi_[hamI[i+b]];if(x!=y){km[x].add(y);km[y].add(x)}}
 let P=gr.map(g=>[0,1,2].map(c=>hamP[g[0]*3+c]));const ag=gr.map(g=>/spine|pelvis/.test(DOM[g[0]])?.5:/clavicle/.test(DOM[g[0]])?.3:/upperarm/.test(DOM[g[0]])?.4:0);
 for(let t=0;t<7;t++)P=P.map((q,j)=>{if(!ag[j])return q;const m=[0,0,0];for(const e of km[j])for(let c=0;c<3;c++)m[c]+=P[e][c]/km[j].size;return q.map((v,c)=>v+(m[c]-v)*ag[j])});
 gr.forEach((g,j)=>{const n=[0,0,0];for(const i of g)for(let c=0;c<3;c++)n[c]+=hamN[i*3+c];const l=Math.hypot(...n)||1;for(const i of g)if(/spine|pelvis|clavicle|arm/.test(DOM[i]))for(let c=0;c<3;c++){hamT[i*3+c]=P[j][c];hamNt[i*3+c]=n[c]/l}})}
const boyY=KP.Head.y+.2,bel=KP.pelvis.y,om=KP.upperarm_l.y;
const eg=new T.Matrix4,yon=(p,y,z)=>{const Y=y.clone().normalize(),Z=z.clone().addScaledVector(Y,-z.dot(Y)).normalize(),X=Y.clone().cross(Z);return new T.Matrix4().makeBasis(X,Y,Z).setPosition(p)};
// yontulmuş baş: küre ağı, yüz hatları ve kıl hacmi. y ölçüleri boyun üstü eklemine göre
const gs=(x,m,s)=>Math.exp(-(((x-m)/s)**2)),yb=(x,a,b)=>{const t=cl((x-a)/(b-a),0,1);return t*t*(3-2*t)};
function yuzYap(K,o){const h=KP.Head,kad=o.sakal===0,sap=o.migfer||o.bork||o.sapka,ten=new T.Color(o.ten),sac=new T.Color(o.sac),tip=kad?-1:(o.sakalT??[1,1,0,1][(o.kaftan>>4)%4]),yas=o.yas??0,U=46,V=[],C=new T.Color,koyu=new T.Color(0x2e1010),dud=ten.clone().lerp(new T.Color(kad?0xa03a34:0x8a4236),kad?.62:.42);
 for(const y of[-.03,-.022,-.012,-.002,.008,.017,.025,.032,.037,.041,.0445,.0468,.049,.0525,.057,.062,.068,.074,.08,.086,.093,.1,.107,.114,.121,.128,.135,.142,.149,.157,.166,.177,.19,.204,.218,.232,.244,.253,.259,.262])V.push(y);
 const cy=.118,b0=K.p.length/3,noi=(a,b)=>Math.sin(a*37+b*61)*Math.sin(a*83-b*29);
 V.forEach((y,j)=>{for(let i=0;i<U;i++){const u=i/U*2*PI,a=u-.52*Math.sin(u),t=cl((y-cy)/(y>cy?.146:.15),-1,1),q=Math.sqrt(Math.max(0,1-Math.pow(Math.abs(t),y>cy?2.5:2))),sx=Math.sin(a),sz=Math.cos(a),on=yb(sz,.1,.55);
  let rx=.0815*Math.pow(q,.82),rz=(sz>0?.1:.112)*Math.pow(q,.8);const ce=yb(y,.1,-.01);rx*=1-ce*(kad?.26:.17);if(sz>0)rz=lerp(rz,.094*Math.pow(q,.45),ce);else rz*=1-ce*.42;
  let x=sx*rx,z=sz*rz,X=Math.abs(x),dz=0,Y=y;
  dz+=on*((.004+.021*yb(y,.13,.084))*gs(x,0,.0085+.006*yb(y,.11,.08))*yb(y,.07,.0785)*yb(y,.152,.128));       // burun
  dz+=on*.0085*gs(X,.0135,.0065)*gs(y,.0785,.0065);                                                        // kanat
  dz-=on*.0125*gs(X,.0315,.0165)*gs(y,.127,.0115);                                                         // göz çukuru
  dz+=on*(kad?.0015:.0062)*gs(X,.027,.022)*gs(y,.147,.0075);                                               // kaş kemiği
  dz+=on*.006*gs(X,.05,.016)*gs(y,.1,.015);dz-=on*(kad?.001:.0035+.003*yas)*gs(X,.046,.013)*gs(y,.062,.016); // elmacık, yanak
  dz+=on*(kad?.0068:.005)*gs(x,0,.017)*gs(y,.0525,.0042);dz+=on*(kad?.0078:.006)*gs(x,0,.015)*gs(y,.0405,.0045);dz-=on*.0045*gs(x,0,.02)*gs(y,.0468,.0021); // dudak
  dz-=on*.0035*gs(x,0,.016)*gs(y,.03,.005);dz+=on*(kad?.005:.0085)*gs(x,0,.016)*gs(y,.01,.012);            // çene
  if(yas)dz-=on*.0022*yas*(gs(X-.02-(.075-y)*.55,0,.0035)*yb(y,.03,.045)*yb(y,.085,.07)+gs(y,.172,.0025)+gs(y,.184,.0025));
  z+=dz;C.copy(ten);
  C.lerp(dud,on*cl(gs(x/(kad?.021:.0215),0,.62)*(gs(y,.0525,.0042)+gs(y,.0405,.0046))*1.25,0,1));if(on>.5&&X<.0215&&Math.abs(y-.0468)<.0006)C.copy(koyu);
  C.multiplyScalar(1-.3*on*gs(X,.0315,.0165)*gs(y,.13,.012)-.1*on*gs(X,.046,.014)*gs(y,.06,.018));C.lerp(new T.Color(0xb0503c),on*(kad?.16:.12)*(gs(X,.047,.015)*gs(y,.09,.014)+.8*gs(x,0,.012)*gs(y,.082,.008)));
  // saç
  const ha=Math.abs(Math.atan2(sx,sz)),cz=ha<.75?.197:ha<1.35?lerp(.197,.125,(ha-.75)/.6):ha<1.75?lerp(.125,.1,(ha-1.35)/.4):lerp(.1,kad?-.03:.03,cl((ha-1.75)/.5,0,1));let sc_=yb(y,cz-.004,cz+.007);
  // sakal, bıyık
  let sk=0;if(tip>=0){sk=yb(sz,.02,.3)*gs(y,.0615,.0055)*yb(X,.034,.026)*yb(z,.02,.06);if(tip>0){const ust=ha<.42?.031:lerp(.034,.118,cl((ha-.42)/1.05,0,1));sk=Math.max(sk,yb(y,ust+.004,ust-.006)*yb(ha,1.62,1.45))}}
  const pr=noi(a*2,y*30);if(sk>.02){const kal=(tip==2?.017:.0095)*sk*(1+.18*pr);x+=sx*kal*.8;z+=sz*kal;if(tip==2)Y-=.052*sk*yb(y,.03,-.02)*yb(sz,.0,.6);C.lerp(sac,cl(sk*1.5,0,1)).multiplyScalar(1+.16*pr*sk)}
  if(sc_>.02){if(!sap){const kal=.0125*sc_*(1+.12*pr);x+=sx*kal*q;z+=sz*kal*q;Y+=.011*sc_*yb(y,.2,.26)}C.lerp(sac,sc_).multiplyScalar(1+.14*pr*sc_)}
  if(sap&&y>.15){const f=1-.13*yb(y,.15,.2);x*=f;z*=f;Y=lerp(Y,Math.min(Y,.222),1)}
  nk(K,x,h.y+Y,h.z+z,C.getHex(),[KI.Head,0,0,0],[1,0,0,0])}});
 for(let j=0;j<V.length-1;j++)for(let i=0;i<U;i++){const a=b0+j*U+i,b=b0+j*U+(i+1)%U;K.i.push(a,b,a+U,b,b+U,a+U)}
 {const L=V.length-1,ust=nk(K,0,h.y+(sap?.224:.275),h.z-.004,sac.getHex(),[KI.Head,0,0,0],[1,0,0,0]),alt=nk(K,0,h.y-.03,h.z+.03,o.ten,[KI.Head,0,0,0],[1,0,0,0]);for(let i=0;i<U;i++){K.i.push(b0+L*U+i,b0+L*U+(i+1)%U,ust);K.i.push(b0+(i+1)%U,b0+i,alt)}}
 const lid=ten.clone().multiplyScalar(.82).getHex();
 for(const s of[1,-1]){const X=s*.0315,Y=.1275,Z=.0785;kati(K,new T.SphereGeometry(.0148,14,10).scale(1.12,.86,.8).translate(X,h.y+Y,h.z+Z),'Head',0xe6dfd4);
  kati(K,new T.SphereGeometry(.0068,12,8).scale(1,1,.4).translate(X-s*.0008,h.y+Y-.0004,h.z+Z+.0108),'Head',o.goz??[0x4a2c18,0x3a2414,0x5a4a2a,0x40301c][(o.kaftan>>8)%4]);kati(K,new T.SphereGeometry(.0034,8,6).scale(1,1,.4).translate(X-s*.0008,h.y+Y-.0004,h.z+Z+.0128),'Head',0x0c0808);kati(K,new T.SphereGeometry(.0012,6,4).translate(X+.0018,h.y+Y+.0024,h.z+Z+.0138),'Head',0xffffff);
  kati(K,new T.SphereGeometry(.0162,16,8,0,2*PI,0,1.3).scale(1.14,.92,.86).rotateX(.34).rotateZ(-s*.06).translate(X,h.y+Y,h.z+Z-.0004),'Head',(x,y,z)=>y<h.y+Y+.0072&&z>h.z+Z+.006?(kad?0x1a100c:0x3a261c):lid);
  kati(K,new T.SphereGeometry(.0158,14,6,0,2*PI,0,.95).scale(1.12,.9,.84).rotateX(PI-.3).translate(X,h.y+Y,h.z+Z-.0004),'Head',lid);
  {const pt=[[.0125,.1435],[.022,.1482],[.034,.1495],[.045,.1462],[.053,.1405]].map(([a,b])=>new T.Vector3(s*a,h.y+b-(kad?0:.0012),h.z+.1035-Math.pow(a/.053,2.2)*.029+(kad?-.004:.0015)));const g=new T.TubeGeometry(new T.CatmullRomCurve3(pt),10,kad?.0021:.0037,5);kati(K,g,'Head',o.sac)}
  if(!o.migfer){kati(K,new T.SphereGeometry(.021,10,8).scale(.34,1.25,.72).rotateY(s*.35).translate(s*.0815,h.y+.112,h.z-.012),'Head',ten.clone().multiplyScalar(.93).getHex());kati(K,new T.TorusGeometry(.0155,.0042,6,12,4.4).scale(.72,1.25,1).rotateZ(-.6).rotateY(PI/2).translate(s*.0885,h.y+.115,h.z-.013),'Head',o.ten)}}}
function giydir(o){
 const K=parca(),M=parca();
 // 1) gövde kumaşı: normaller boyunca şişirilmiş, bölgeye göre renkli
 const o0=0;for(let i=0;i<DOM.length;i++){const n=DOM[i],y=hamP[i*3+1];let c=o.ten,s=0;
  if(/spine|clavicle|pelvis/.test(n)){c=o.kaftan;s=.034;if(y>om+.055){c=o.yaka;s=.026}}else if(/upperarm/.test(n)){c=o.kaftan;s=.014}else if(/lowerarm/.test(n)){const t=Math.abs(hamP[i*3])-Math.abs(KP.lowerarm_l.x),L=Math.abs(KP.hand_l.x)-Math.abs(KP.lowerarm_l.x);c=t>L*.35?o.deri:o.kaftan;s=t>L*.35?.012:.017}
  else if(/hand|index|middle|pinky|ring|thumb/.test(n)){c=o.eldiven??o.ten;s=.001}else if(/thigh/.test(n)){c=o.pantolon;s=.016}else if(/calf/.test(n)){const d=y<KP.calf_l.y-.06;c=d?o.cizme:o.pantolon;s=d?.018:.014}else if(/foot|ball/.test(n)){c=o.cizme;s=.012}
  if(/Head|neck/.test(n)&&y>boyY-.33&&y>KP.Head.y+.1&&hamP[i*3+2]<.03)c=o.sac;
  const kf=/Head/.test(n)?.55:1,X=hamT[i*3]*kf,Y=kf<1?KP.Head.y+.12+(hamT[i*3+1]-KP.Head.y-.12)*kf:hamT[i*3+1],Z=hamT[i*3+2]*kf;
  nk(K,X+hamNt[i*3]*s*kf,Y+hamNt[i*3+1]*s*kf,Z+hamNt[i*3+2]*s*kf,c,hamB[i],hamW[i])}
 for(const i of hamI)K.i.push(i+o0);
 // 2) kaftan eteği: bacaklarla hareket eder, önü yırtmaçlı
 {const ns=22,nh=6,y0=bel+.09,y1=o.uzun?KP.calf_l.y-.06:KP.calf_l.y+.1,b0=K.p.length/3;for(let h=0;h<=nh;h++){const t=h/nh,y=lerp(y0,y1,t);for(let q=0;q<=ns;q++){const a=.12+(2*PI-.24)*q/ns,r=(h?yari(y0,a)+.03+t*.13+Math.sin(a*7)*.012*t:yari(y0,a)+.028),x=Math.sin(a)*r,z=Math.cos(a)*r,sg=cl(x/.12*.5+.5,0,1),w=t*.78;nk(K,x,y,z,t>.9?o.serit:o.kaftan,[KI.pelvis,KI.thigh_l,KI.thigh_r,0],[1-w,w*(KP.thigh_l.x>0?sg:1-sg),w*(KP.thigh_l.x>0?1-sg:sg),0])}}
  for(let h=0;h<nh;h++)for(let q=0;q<ns;q++){const a=b0+h*(ns+1)+q,b=a+1,c=a+ns+1,d=c+1;K.i.push(a,c,b,b,c,d)}}
 // 3) kuşak
 for(let r=0;r<2;r++){const ns=20,b0=K.p.length/3;for(let q=0;q<=ns;q++)for(const h of[0,1]){const a=2*PI*q/ns,y=bel+.06+h*.05+r*.035,rr=yari(bel+.08,a)+.04-r*.004;nk(K,Math.sin(a)*rr,y,Math.cos(a)*rr,r?o.deri:o.kusak,[KI.pelvis,KI.spine_01,0,0],[.5,.5,0,0])}for(let q=0;q<ns;q++){const a=b0+q*2;K.i.push(a,a+2,a+1,a+1,a+2,a+3)}}
 // 4) pullu zırh
 if(o.zirh){const sr=o.zirh+1;for(let r=0;r<sr;r++){const y=om-.02-r*.052,n=20;for(let q=0;q<n;q++){const a=2*PI*(q+(r%2)/2)/n,rr=Math.min(yari(y,a),.2)+.05;const g=new T.BoxGeometry(Math.max(.036,rr*.345),.068,.01).rotateX(-.16).translate(0,0,rr).rotateY(a).translate(0,y,0);kati(M,g,y>KP.spine_03.y?'spine_03':y>KP.spine_02.y?'spine_02':'spine_01',(q+r)%5?o.metal:o.metal2)}}
  for(const s of['l','r']){const p=KP['upperarm_'+s],q=KP['lowerarm_'+s],d=q.clone().sub(p).normalize();for(let k=0;k<3;k++){const g=new T.SphereGeometry(.088-k*.007,10,5,0,2*PI,0,1.35),up=new T.Vector3(0,1,0),c=p.clone().addScaledVector(d,.02+k*.05);kati(M,g,'upperarm_'+s,k%2?o.metal2:o.metal,yon(c,up.addScaledVector(d,.5),d))}}}
 // 5) baş: yüz, sakal, miğfer
 {const h=KP.Head,yz=h.y+.09;yuzYap(K,o);
  if(o.migfer){const pr=o.migfer==2?[[.128,0],[.13,.03],[.122,.075],[.1,.125],[.066,.175],[.03,.22],[.013,.27],[.006,.36],[0,.37]]:[[.128,0],[.128,.025],[.118,.07],[.094,.115],[.056,.155],[.02,.185],[0,.2]],cz=h.z+.005;
   kati(M,new T.LatheGeometry(pr.map(p=>new T.Vector2(...p)),18).translate(0,yz+.074,cz),'Head',o.metal);kati(M,new T.TorusGeometry(.129,.0085,6,22).rotateX(PI/2).translate(0,yz+.082,cz),'Head',o.altin);kati(M,new T.BoxGeometry(.02,.088,.011).translate(0,yz+.044,cz+.132),'Head',o.altin);
   for(const s of[1,-1])kati(M,new T.BoxGeometry(.012,.1,.062).translate(s*.112,yz-.02,cz+.032),'Head',o.metal2);
   const g=new T.CylinderGeometry(.123,.165,.19,18,3,true,.75,2*PI-1.5).translate(0,yz-.045,cz-.004);kati(M,g,'Head',0x6d7078);
   if(o.sorguc){for(let i=0;i<9;i++)kati(K,new T.ConeGeometry(.013,.2,4).translate(0,-.09,0).rotateX(.35+R()*.5).rotateY(i/9*6.28).translate(0,yz+.432,cz),'Head',o.sorguc)}}
  else if(o.bork){for(let i=0;i<20;i++){const a=i/20*2*PI;kati(K,new T.SphereGeometry(.03,6,5).scale(1.1,1.15+.1*Math.sin(i*2.7),.72).rotateY(a).translate(Math.sin(a)*.1,yz+.088,h.z-.004+Math.cos(a)*.113),'Head',o.kurk)}kati(K,new T.CylinderGeometry(.08,.108,.17,18,2).scale(1,1,1.1).rotateX(-.12).translate(0,yz+.172,h.z-.014),'Head',o.bork);kati(K,new T.SphereGeometry(.08,14,6,0,2*PI,0,PI/2).scale(1,.5,1.1).rotateX(-.12).translate(0,yz+.255,h.z-.024),'Head',o.bork)}}
 // 6) kürk yaka
 if(o.kurk&&o.pelerin)for(let i=0;i<13;i++){const a=.75+(2*PI-1.5)*i/12;kati(K,new T.IcosahedronGeometry(.062,1).scale(1.15,.75,1).translate(Math.sin(a)*.165,om+.075+Math.cos(a)*-.02,Math.cos(a)*.135-.02),'spine_03',o.kurk)}
 // 7) pelerin: üç ek kemik
 if(o.pelerin){const nx=9,ny=10,b0=K.p.length/3,PE=[kem.length,kem.length+1,kem.length+2];for(let j=0;j<=ny;j++)for(let i=0;i<=nx;i++){const t=j/ny,q=i/nx*2-1,y=om+.05-t*(om-.2),wd=.2+t*.17,x=q*wd,z=-.13-Math.cos(q*1.25)*.055-t*.06+Math.sin(q*9)*.014*t,s=t*3,k=Math.min(2,Math.floor(s)),f=s-k;nk(K,x,y,z,t>.94?o.serit:o.pelerin,k==0?[KI.spine_03,PE[0],0,0]:[PE[k-1],PE[k],0,0],[1-f,f,0,0])}
  for(let j=0;j<ny;j++)for(let i=0;i<nx;i++){const a=b0+j*(nx+1)+i,b=a+1,c=a+nx+1,d=c+1;K.i.push(a,b,c,b,d,c)}}
 // 8) eldeki silahlar: yumruk ekseninden
 const el=s=>{const a=KP['index_01_'+s],b=KP['pinky_01_'+s],e=a.clone().sub(b).normalize(),c=KP['middle_01_'+s].clone().add(KP['middle_03_'+s]).multiplyScalar(.5),f=KP['hand_'+s].clone().sub(KP['lowerarm_'+s]).normalize();return{e,c,f}};
 if(o.kilic){const{e,c,f}=el('r'),m=yon(c,e,f),A=(g,cc,D=M)=>kati(D,g,'hand_r',cc,m);
  const sh=new T.Shape([[-.019,.06],[-.021,.45],[-.05,.72],[-.105,.93],[-.045,.78],[.012,.6],[.021,.4],[.02,.06]].map(p=>new T.Vector2(...p)));A(new T.ExtrudeGeometry(sh,{depth:.006,bevelEnabled:true,bevelSize:.003,bevelThickness:.003,bevelSegments:1}).rotateY(PI/2),0xe4e8f0);A(new T.BoxGeometry(.03,.022,.17).translate(0,.055,0),o.altin);A(new T.CylinderGeometry(.015,.017,.15,8).translate(0,-.02,0),0x3a221a,K);A(new T.SphereGeometry(.026,8,6).translate(.0,-.105,0),o.altin)}
 if(o.mizrak){const{e,c,f}=el('r'),m=yon(c,e,f);kati(K,new T.CylinderGeometry(.014,.016,2.2,7).translate(0,.35,0),'hand_r',0x6a4630,m);kati(M,new T.ConeGeometry(.032,.24,4).scale(1,1,.4).translate(0,1.56,0),'hand_r',0xdfe3ec,m);for(let i=0;i<7;i++)kati(K,new T.ConeGeometry(.012,.14,4).translate(0,-.07,0).rotateX(.35).rotateY(i*.9).translate(0,1.44,0),'hand_r',o.serit,m)}
 if(o.kalkan){const{f}=el('l'),a=KP.lowerarm_l.clone().lerp(KP.hand_l,.55),k=KP.index_01_l.clone().sub(KP.pinky_01_l).normalize(),n=k.clone().cross(f).normalize();const ic=KP.middle_03_l.clone().sub(KP.middle_01_l);if(n.dot(ic)>0)n.negate();a.addScaledVector(n,.075);const m=yon(a,k,n),A=(g,cc,D)=>kati(D,g,'lowerarm_l',cc,m);
  A(new T.SphereGeometry(.62,22,6,0,2*PI,0,.52).rotateX(PI/2).translate(0,0,-.54),(x,y,z)=>o.kalkan,K);A(new T.TorusGeometry(.308,.013,6,26),o.metal,M);A(new T.SphereGeometry(.075,12,6,0,2*PI,0,1.4).rotateX(PI/2).translate(0,0,.05),o.altin,M);
  // Aldağ işareti: ortasından yarılmış dağ
  for(const s of[1,-1]){const sh=new T.Shape([[.018*s,-.12],[.2*s,-.12],[.05*s,.17],[.018*s,.13]].map(p=>new T.Vector2(...p)));A(new T.ShapeGeometry(sh,1).translate(0,0,.066),o.altin,M)}
  for(let i=0;i<8;i++){const t=i/8*2*PI;A(new T.SphereGeometry(.012,6,4).translate(Math.sin(t)*.275,Math.cos(t)*.275,.018),o.metal,M)}}
 const mk=(D)=>{const g=new T.BufferGeometry;g.setAttribute('position',new T.Float32BufferAttribute(D.p,3));g.setAttribute('color',new T.Float32BufferAttribute(D.c,3));g.setAttribute('skinIndex',new T.Uint16BufferAttribute(D.b,4));g.setAttribute('skinWeight',new T.Float32BufferAttribute(D.w,4));g.setIndex(D.i);g.computeVertexNormals();g.boundingSphere=new T.Sphere(new T.Vector3(0,1,0),2.6);return g};
 return{K:mk(K),M:M.p.length?mk(M):null}}
const kumas=new T.MeshStandardMaterial({vertexColors:true,roughness:.86,side:T.DoubleSide});kumas.onBeforeCompile=s=>{s.vertexShader=s.vertexShader.replace('#include <common>','#include <common>\nvarying vec3 vO;').replace('#include <begin_vertex>','#include <begin_vertex>\nvO=position;');s.fragmentShader=s.fragmentShader.replace('#include <common>','#include <common>\nvarying vec3 vO;float hh(vec3 p){return fract(sin(dot(p,vec3(12.9,78.2,37.7)))*43758.5);}').replace('#include <color_fragment>','#include <color_fragment>\nfloat dk=sin(vO.y*520.)*sin((vO.x+vO.z)*520.)*.07+(hh(floor(vO*46.))-.5)*.1;diffuseColor.rgb*=.97+dk;')};
const celik=new T.MeshStandardMaterial({vertexColors:true,roughness:.36,metalness:.82,side:T.DoubleSide});
const ORT={ten:0xb98262,sac:0x2a1c16,deri:0x4a2f22,cizme:0x35221a,metal:0x9aa0ab,metal2:0x7c818c,altin:0xc79a4a,kurk:0x4a3a30,sakal:1};
const KIY={kahraman:giydir({...ORT,kaftan:0x7d1a22,yaka:0x4a1016,serit:0xc79a4a,kusak:0xc79a4a,pantolon:0x3a2c2a,pelerin:0xa31824,zirh:7,migfer:2,sorguc:0x1c1416,kilic:1,kalkan:0x7d1a22,kurk:0x3a2b24}),
 kilicli:giydir({...ORT,kaftan:0x2d4a63,yaka:0x22384c,serit:0x8fa9b8,kusak:0x8a6a3a,pantolon:0x40352f,zirh:5,migfer:1,kilic:1,kalkan:0x2d4a63,sac:0x1e1512}),
 mizrakli:giydir({...ORT,kaftan:0x35605c,yaka:0x26443f,serit:0xa8b89a,kusak:0x6a3a2a,pantolon:0x4a3c30,migfer:1,mizrak:1,ten:0xa97354,sac:0x4a2f1e}),
 koylu:giydir({...ORT,kaftan:0x8a7352,yaka:0x6a553a,serit:0x6a553a,kusak:0x5a3a2a,pantolon:0x4a4034,bork:0x5a4632,uzun:1,sac:0x6e625a}),
 dusman:giydir({...ORT,kaftan:0x602c26,yaka:0x241616,serit:0x8a3a2a,kusak:0x1e1616,pantolon:0x43362f,zirh:6,migfer:2,sorguc:0x7a1a1a,kilic:1,kalkan:0x2a1c1c,metal:0x6a6c74,metal2:0x50525a,altin:0x8a5a3a})};
const kok=gi.scene,CL=Object.fromEntries(gi.animations.map(a=>[a.name,a])),insan=[];kay.forEach(m=>m.visible=false);
function kisi(t,x,z,a,h='Idle_Loop'){const g=clone(kok);const at=[];g.traverse(o=>{if(o.isSkinnedMesh)at.push(o)});const eski=at[0].skeleton.bones;at.forEach(o=>o.removeFromParent());g.updateMatrixWorld(true);const B=eski.map(b=>b),s3=B[KI.spine_03],pe=[];
 let ust=s3,oy=om+.05;for(let i=0;i<3;i++){const b=new T.Bone;const d=new T.Vector3(0,om+.05-i*(om-.2)/3,-.17);b.position.copy(ust.worldToLocal(d.clone()));if(!i){const q=new T.Quaternion;s3.getWorldQuaternion(q);b.quaternion.copy(q.invert())}ust.add(b);b.updateMatrixWorld(true);pe.push(b);ust=b;B.push(b)}
 const sk=new T.Skeleton(B),dis=new T.Group;for(const[q,m]of[[KIY[t].K,kumas],[KIY[t].M,celik]])if(q){const s=new T.SkinnedMesh(q,m);s.castShadow=s.receiveShadow=true;s.bind(sk,new T.Matrix4);dis.add(s)}
 dis.add(g);dis.position.set(x,yer(x,z),z);dis.rotation.y=a;sc.add(dis);const mx=new T.AnimationMixer(g),k={dis,g,mx,pe,q0:pe.map(b=>b.quaternion.clone()),t,ac:{},su:null,x,z,a,hz:0,f:R()*6};k.oyna=(n,s=.2,bir)=>{if(k.su==n&&!bir)return;const y=k.ac[n]??=mx.clipAction(CL[n]);y.reset();y.setLoop(bir?T.LoopOnce:T.LoopRepeat);y.clampWhenFinished=!!bir;y.fadeIn(s).play();if(k.su&&k.su!=n)k.ac[k.su].fadeOut(s);k.su=n;return y};k.oyna(h,0);mx.update(R()*3);insan.push(k);return k}
const h=kisi('kahraman',0,-6,0);
kisi('kilicli',-3.2,-1.2,1.2,'Idle_Shield_Loop');kisi('mizrakli',-3.4,1.4,1.5);kisi('mizrakli',2.9,.6,.6,'Idle_Talking_Loop');kisi('kilicli',5.6,2.2,-1.1,'Idle_FoldArms_Loop');kisi('koylu',3.1,3.9,2.2,'Idle_Talking_Loop');kisi('koylu',-5.2,6.5,2.4);kisi('dusman',-1.2,9,PI,'Sword_Idle');
const dev=kisi('koylu',-2,16,PI,'Walk_Loop');dev.dev=1;
/* tuğ */
{const g=new T.Group,q=document.createElement('canvas');q.width=256;q.height=360;const x=q.getContext('2d');x.fillStyle='#8e1620';x.beginPath();x.moveTo(0,0);x.lineTo(256,0);x.lineTo(250,250);x.lineTo(214,300);x.lineTo(190,262);x.lineTo(140,352);x.lineTo(118,285);x.lineTo(60,330);x.lineTo(40,280);x.lineTo(0,310);x.fill();x.strokeStyle='#d0a252';x.lineWidth=9;x.strokeRect(14,14,228,210);x.fillStyle='#d0a252';for(const s of[1,-1]){x.beginPath();x.moveTo(128+s*8,190);x.lineTo(128+s*88,190);x.lineTo(128+s*24,62);x.lineTo(128+s*8,82);x.fill()}
 const t=new T.CanvasTexture(q);t.colorSpace=T.SRGBColorSpace;const b=new T.Mesh(new T.PlaneGeometry(1.15,1.6,10,8).translate(.62,2.55,0),new T.MeshStandardMaterial({map:t,alphaTest:.5,side:T.DoubleSide,roughness:.9}));b.castShadow=true;g.add(b);g.bez=b;b.taban=b.geometry.attributes.position.array.slice();
 const od=new T.MeshStandardMaterial({color:0x5a3a28,roughness:.8}),al=new T.MeshStandardMaterial({color:0xc79a4a,metalness:.8,roughness:.35}),ki=new T.MeshStandardMaterial({color:0x1a1214,roughness:1});const add=(ge,m)=>{const o=new T.Mesh(ge,m);o.castShadow=true;g.add(o)};add(new T.CylinderGeometry(.032,.04,4.1,9).translate(0,2.05,0),od);add(new T.SphereGeometry(.09,12,8).translate(0,4.16,0),al);add(new T.ConeGeometry(.035,.26,8).translate(0,4.36,0),al);add(new T.TorusGeometry(.06,.02,6,14).rotateX(PI/2).translate(0,3.95,0),al);for(let i=0;i<22;i++)add(new T.ConeGeometry(.022,.75+R()*.3,4).translate(0,-.45,0).rotateX(.1+R()*.14).rotateY(i/22*6.28).translate(0,3.95,0),ki);
 g.position.set(0,0,2.2);sc.add(g);sc.tug=g}
/* at */
const atG=ga.scene,atM=new T.AnimationMixer(atG),atK=Object.fromEntries(ga.animations.map(a=>[a.name.split('|').pop(),a]));let atS=null;{atG.updateMatrixWorld(true);const b=new T.Box3().setFromObject(atG),s=2.15/(b.max.y-b.min.y);atG.scale.multiplyScalar(s);atG.traverse(o=>{if(o.isMesh){o.castShadow=o.receiveShadow=true;o.frustumCulled=false;o.material=o.material.clone();o.material.roughness=.7;o.material.metalness=0;if(o.material.color.r>.05)o.material.color.set(0x7a4a30)}})}
const at=new T.Group;at.add(atG);at.position.set(-2.4,0,-7.4);at.rotation.y=.7;sc.add(at);const atOyna=n=>{if(atS==n)return;const y=atM.clipAction(atK[n]);y.reset().fadeIn(.25).play();if(atS)atM.clipAction(atK[atS]).fadeOut(.25);atS=n};atOyna('Idle');
/* oyun */
let cy=0,cp=.12,atli=false,vk=0,vt=0,sira=false,kal=0;const G={x:0,y:0},tk={},pp=new Map;
const vurus=()=>{if(vt>.12){sira=true;return}const n=['Sword_Regular_A','Sword_Regular_B','Sword_Regular_C'][vk++%3],y=h.oyna(n,.08,true);y.timeScale=1.45;vt=CL[n].duration/1.45;sira=false};
function binis(){atli=!atli;$('at').textContent=atli?'Attan in':'Ata bin';if(atli){h.x=at.position.x;h.z=at.position.z;h.a=at.rotation.y}else{h.x+=Math.cos(h.a)*1.2;h.z-=Math.sin(h.a)*1.2}vt=0}
$('at').onclick=()=>{if(atli||Math.hypot(at.position.x-h.x,at.position.z-h.z)<60)binis()};$('isik').onclick=()=>{gece=!gece;isik()};$('kal').onclick=()=>{for(let i=0;i<10;i++){const n=kal++,k=kisi(n%2?'mizrakli':'kilicli',(n%10-4.5)*1.25,-14-(n/10|0)*1.6,0,n%2?'Idle_Loop':'Idle_Shield_Loop')}if(kal>=60)$('kal').classList.add('hide')};
$('vur').addEventListener('pointerdown',e=>{e.preventDefault();vurus()});
cv.addEventListener('pointerdown',e=>{const p=pt(e);try{cv.setPointerCapture(e.pointerId)}catch{}if(e.pointerType=='mouse'){if(e.button==0)vurus();pp.set(e.pointerId,{...p,r:'b'});return}if(p.x<W*.45&&![...pp.values()].some(q=>q.r=='j')){pp.set(e.pointerId,{...p,x0:p.x,y0:p.y,r:'j'});$('joy').classList.remove('hide');$('joy').style.left=p.x+'px';$('joy').style.top=p.y+'px';$('joy').firstChild.style.transform=''}else pp.set(e.pointerId,{...p,r:'b'})});
addEventListener('pointermove',e=>{const p=pt(e);if(e.pointerType=='mouse'){cy-=e.movementX*.003;cp=cl(cp+e.movementY*.003,-.2,.8);return}const q=pp.get(e.pointerId);if(!q)return;if(q.r=='j'){let x=p.x-q.x0,y=p.y-q.y0;const l=Math.hypot(x,y),m=Math.min(l,44);if(l){x*=m/l;y*=m/l}G.x=x/44;G.y=-y/44;$('joy').firstChild.style.transform=`translate(${x}px,${y}px)`}else{cy-=(p.x-q.x)*.0052;cp=cl(cp+(p.y-q.y)*.0045,-.2,.8)}q.x=p.x;q.y=p.y});
const br=e=>{const q=pp.get(e.pointerId);pp.delete(e.pointerId);if(q?.r=='j'){G.x=G.y=0;$('joy').classList.add('hide')}};addEventListener('pointerup',br);addEventListener('pointercancel',br);
addEventListener('keydown',e=>{tk[e.code]=1;if(!e.repeat&&e.code=='KeyF')$('at').click()});addEventListener('keyup',e=>tk[e.code]=0);addEventListener('blur',()=>{for(const k in tk)tk[k]=0});addEventListener('contextmenu',e=>e.preventDefault());
const E1=new T.Euler,Q1=new T.Quaternion,bak=new T.Vector3,hd=new T.Vector3;let cd=4.2;
function adim(dt,t){
 let x=G.x+(tk.KeyD?1:0)-(tk.KeyA?1:0),y=G.y+(tk.KeyW?1:0)-(tk.KeyS?1:0);const l=Math.min(1,Math.hypot(x,y)),s=Math.sin(cy),c=Math.cos(cy);if(l>.15&&!pp.size||G.x)cy-=x*dt*.7;
 vt-=dt;if(vt<=0&&sira)vurus();const mx=atli?10:4.6,he=l*mx*(vt>0&&!atli?.25:1);h.hz=lerp(h.hz,he,1-Math.exp(-dt*(atli?2.4:9)));
 if(l>.1){const a=Math.atan2(s*y-c*x,c*y+s*x);let d=(a-h.a)%(2*PI);d=d>PI?d-2*PI:d<-PI?d+2*PI:d;h.a+=d*(1-Math.exp(-dt*(atli?3.5:10)))}
 h.x+=Math.sin(h.a)*h.hz*dt;h.z+=Math.cos(h.a)*h.hz*dt;for(const e of EV){const q=Math.hypot(h.x-e.x,h.z-e.z);if(q<4.9){h.x=e.x+(h.x-e.x)/q*4.9;h.z=e.z+(h.z-e.z)/q*4.9}}const r=Math.hypot(h.x,h.z);if(r>75){h.x*=75/r;h.z*=75/r}
 const gy=yer(h.x,h.z);if(atli){at.position.set(h.x,gy,h.z);at.rotation.y=h.a;atOyna(h.hz>5?'Run':h.hz>.4?'Walk':'Idle');if(atK.Run)atM.timeScale=h.hz>5?h.hz/8:h.hz>.4?1.2:1;h.dis.position.set(h.x-Math.sin(h.a)*.12,gy+BIN+Math.sin(t*(h.hz>5?13:4))*.035*Math.min(1,h.hz/4),h.z-Math.cos(h.a)*.12);if(vt<=0)h.oyna('Driving_Loop')}else{atOyna('Idle');atM.timeScale=1;h.dis.position.set(h.x,gy,h.z);if(vt<=0)h.oyna(h.hz>3.4?'Jog_Fwd_Loop':h.hz>.3?'Walk_Loop':'Idle_Shield_Loop')}
 h.dis.rotation.y=h.a;atM.update(dt);dev.z-=dt*1.25;if(dev.z<-20)dev.z=22;dev.x=Math.sin(dev.z*.12)*1.6-1.4;dev.dis.position.set(dev.x,yer(dev.x,dev.z),dev.z);
 if(sav)savasAdim(dt,t);for(const k of insan){if(sav&&k!=h)continue;k.mx.update(dt);if(k.t=='kahraman')k.pe.forEach((b,i)=>{const e=Math.min(1,k.hz/7);E1.set(.05+e*(.34-i*.06)+Math.sin(t*(3+e*5)-i*.9)*(.03+e*.07),Math.sin(t*2.1-i)*.03,0);b.quaternion.copy(k.q0[i]).multiply(Q1.setFromEuler(E1))})}
 const b=sc.tug.bez,p=b.geometry.attributes.position;for(let i=0;i<p.count;i++){const X=b.taban[i*3],Y=b.taban[i*3+1];p.setZ(i,Math.sin(X*4.5-t*3.6+Y)*.09*X)}p.needsUpdate=true;b.geometry.computeVertexNormals();
 ates.intensity=ates.taban*(1+.14*Math.sin(t*13)+.1*Math.sin(t*23));alev.forEach((m,i)=>m.scale.set(1,1+.3*Math.sin(t*(8+i*3)+i),1));
 const D=atli?6.2:cd,sg=.55;hd.set(h.x-c*sg,gy+(atli?2.5:1.62),h.z+s*sg);bak.set(hd.x-s*Math.cos(cp)*D,hd.y+Math.sin(cp)*D+.12,hd.z-c*Math.cos(cp)*D);for(const e of EV){const q=Math.hypot(bak.x-e.x,bak.z-e.z);e.g.visible=q>5.2||Math.hypot(h.x-e.x,h.z-e.z)<4}bak.y=Math.max(bak.y,yer(bak.x,bak.z)+.35);cam.position.copy(bak);cam.lookAt(hd.x+s*4,hd.y-Math.sin(cp)*4,hd.z+c*4);
 sun.target.position.set(h.x+s*7,0,h.z+c*7);sun.position.copy(gokM.uniforms.d.value).multiplyScalar(50).add(sun.target.position);sun.position.y=Math.max(sun.position.y,16);gok.position.copy(cam.position)}
let BIN=.92;
/* ================= SAVAŞ TESTİ: topluca çizilen kalabalık ================= */
KIY.dusmanM=giydir({...ORT,kaftan:0x4a2420,yaka:0x241616,serit:0x9a4a32,kusak:0x1e1616,pantolon:0x43362f,migfer:1,mizrak:1,metal:0x6a6c74,metal2:0x50525a,altin:0x8a5a3a});
const SAVM=[0,-37];let sav=null,hz=null;
function hazirSavas(){ // hareketleri dokuya yaz
 const k=insan.find(i=>i.t=='kilicli'),sk=k.dis.children[0].skeleton,nb=sk.bones.length,AD=['Idle_Shield_Loop','Jog_Fwd_Loop','Sprint_Loop','Sword_Regular_A','Sword_Regular_B','Sword_Regular_C','Sword_Attack','Hit_Chest','Death01'],FPS=30,kl={};let n=0;for(const a of AD){const f=Math.max(2,Math.ceil(CL[a].duration*FPS));kl[a]={o:n,f,d:CL[a].duration};n+=f}
 const d=new Float32Array(nb*3*n*4),m=new T.Matrix4,yp=k.dis.position.clone(),yr=k.dis.rotation.y;k.dis.position.set(0,0,0);k.dis.rotation.y=0;k.mx.stopAllAction();
 for(const a of AD){const c=kl[a],y=k.mx.clipAction(CL[a]);y.reset();y.setLoop(T.LoopRepeat);y.play();for(let f=0;f<c.f;f++){y.time=Math.min(c.d*.999,f/FPS);k.mx.update(0);k.dis.updateMatrixWorld(true);sk.bones.forEach((b,i)=>{m.multiplyMatrices(b.matrixWorld,sk.boneInverses[i]);const e=m.elements,q=((c.o+f)*nb*3+i*3)*4;for(let r=0;r<3;r++)d.set([e[r],e[r+4],e[r+8],e[r+12]],q+r*4)})}y.stop()}
 k.dis.position.copy(yp);k.dis.rotation.y=yr;k.su=null;k.oyna('Idle_Shield_Loop',0);
 const tx=new T.DataTexture(d,nb*3,n,T.RGBAFormat,T.FloatType);tx.needsUpdate=true;
 const bas=`attribute vec4 skinIndex,skinWeight;attribute vec3 iA;uniform highp sampler2D kt;mat4 km(float b,float r){int x=int(b+.5)*3,y=int(r+.5);vec4 p=texelFetch(kt,ivec2(x,y),0),q=texelFetch(kt,ivec2(x+1,y),0),s=texelFetch(kt,ivec2(x+2,y),0);return mat4(p.x,q.x,s.x,0.,p.y,q.y,s.y,0.,p.z,q.z,s.z,0.,p.w,q.w,s.w,1.);}mat4 sk(float r){mat4 m=km(skinIndex.x,r)*skinWeight.x;if(skinWeight.y>.01)m+=km(skinIndex.y,r)*skinWeight.y;if(skinWeight.z>.01)m+=km(skinIndex.z,r)*skinWeight.z;if(skinWeight.w>.01)m+=km(skinIndex.w,r)*skinWeight.w;return m;}`,
  hes='mat4 SK=sk(iA.x);if(iA.z<.98)SK=SK*iA.z+sk(iA.y)*(1.-iA.z);';
 const yama=(mt,ad,der)=>{const o=mt.onBeforeCompile;mt.onBeforeCompile=(s,r)=>{o&&o(s,r);s.uniforms.kt={value:tx};s.vertexShader=s.vertexShader.replace('#include <common>','#include <common>\n'+bas);if(!der)s.vertexShader=s.vertexShader.replace('#include <beginnormal_vertex>','#include <beginnormal_vertex>\n'+hes+'objectNormal=mat3(SK)*objectNormal;');s.vertexShader=s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\n'+(der?hes:'')+'transformed=(SK*vec4(transformed,1.)).xyz;')};mt.customProgramCacheKey=()=>ad;return mt};
 const kM=kumas.clone();kM.onBeforeCompile=kumas.onBeforeCompile;yama(kM,'kal-kumas');const cM=yama(celik.clone(),'kal-celik'),dM=yama(new T.MeshDepthMaterial({depthPacking:T.RGBADepthPacking,side:T.DoubleSide}),'kal-golge',1);
 const az=(g,o)=>{const p=g.attributes.position.array,ix=new Uint32Array(g.index.array);const[y]=MeshoptSimplifier.simplify(ix,p,3,Math.floor(ix.length*o/3)*3,.06,['Prune']);const u=new Map,yi=new Uint32Array(y.length);y.forEach((v,i)=>{if(!u.has(v))u.set(v,u.size);yi[i]=u.get(v)});const r=new T.BufferGeometry;for(const a of['position','normal','color','skinIndex','skinWeight']){const s=g.attributes[a],q=s.itemSize,arr=new s.array.constructor(u.size*q);for(const[e,j]of u)for(let c=0;c<q;c++)arr[j*q+c]=s.array[e*q+c];r.setAttribute(a,new T.BufferAttribute(arr,q))}r.setIndex(new T.BufferAttribute(yi,1));return r};
 const MX=130,tur={},uc=[];for(const t of['kilicli','mizrakli','dusman','dusmanM']){tur[t]=[];for(const[L,o]of[[0,.6],[1,.22],[2,.09]]){const l=[];for(const[g,mt]of[[KIY[t].K,kM],[KIY[t].M,cM]]){if(!g||L==2&&mt==cM&&0)continue;const y=az(g,o),ia=new T.InstancedBufferAttribute(new Float32Array(MX*3),3);ia.setUsage(T.DynamicDrawUsage);y.setAttribute('iA',ia);const i=new T.InstancedMesh(y,mt,MX);i.instanceMatrix.setUsage(T.DynamicDrawUsage);i.customDepthMaterial=dM;i.castShadow=L<2;i.receiveShadow=L<2;i.frustumCulled=false;i.count=0;i.ucg=y.index.count/3;sc.add(i);l.push(i)}tur[t].push(l);uc.push(t+L+':'+l.reduce((a,i)=>a+i.ucg,0))}}
 return{kl,tur,FPS,uc}}
function asker(t,tak,x,z){return{t,tak,x,z,a:tak?PI:0,can:3,kl:'Idle_Shield_Loop',s:R()*2,es:0,mix:1,h:null,rt:R()*.4,cd:R()*1.4,olu:0,hv:0,mz:t=='mizrakli'||t=='dusmanM',b:.95+R()*.1}}
const cal=(u,k)=>{if(u.kl==k)return;const c=hz.kl[u.kl];u.es=c.o+Math.min(c.f-1,Math.floor((u.don?u.s%c.d:Math.min(u.s,c.d*.99))*hz.FPS));u.mix=0;u.kl=k;u.s=0;u.don=/Loop/.test(k)};
function kur(n){sav.l=sav.l.filter(u=>!u.olu);while(sav.l.length>n)sav.l.pop();for(let i=0;sav.l.length<n;i++)dogur(true)}
function dogur(ilk){const tak=sav.l.filter(u=>u.tak&&!u.olu).length>sav.l.filter(u=>!u.tak&&!u.olu).length?0:1,k=R()<.4,u=asker(tak?k?'dusmanM':'dusman':k?'mizrakli':'kilicli',tak,SAVM[0]+(R()-.5)*22,SAVM[1]+(tak?1:-1)*(ilk?5+R()*7:14+R()*4));u.don=true;sav.l.push(u)}
function savasAdim(dt,t){const l=sav.l,mr=new T.Matrix4;let ya=0;
 for(const u of l){u.s+=dt*(u.hv?1.35:1);u.mix=Math.min(1,u.mix+dt*7);if(u.olu){u.olu+=dt;continue}ya++;u.cd-=dt;
  if((u.rt-=dt)<0||u.h&&u.h.olu){u.rt=.4+R()*.3;let m=1e9;u.h=null;for(const q of l){if(q.tak==u.tak||q.olu)continue;const d=(q.x-u.x)**2+(q.z-u.z)**2;if(d<m){m=d;u.h=q}}if(u.tak){const d=(h.x-u.x)**2+(h.z-u.z)**2;if(d<m)u.h=h}}
  const g=u.h;if(u.hv){const c=hz.kl[u.kl];if(!u.vr&&u.s>c.d*.42){u.vr=1;if(g&&g!=h&&!g.olu&&Math.hypot(g.x-u.x,g.z-u.z)<2.8){g.can-=1;if(g.can<=0){g.olu=.01;g.hv=0;cal(g,'Death01')}else if(!g.hv&&R()<.5)cal(g,'Hit_Chest')}}if(u.s>c.d*.97){u.hv=0;cal(u,'Idle_Shield_Loop')}continue}
  if(u.kl=='Hit_Chest'&&u.s<hz.kl.Hit_Chest.d*.8)continue;if(!g){cal(u,'Idle_Shield_Loop');continue}
  const dx=g.x-u.x,dz=g.z-u.z,d=Math.hypot(dx,dz);let f=(Math.atan2(dx,dz)-u.a)%(2*PI);f=f>PI?f-2*PI:f<-PI?f+2*PI:f;u.a+=f*(1-Math.exp(-dt*8));
  if(d>(u.mz?2.1:1.5)){const v=d>9?5.2:3.6;u.x+=Math.sin(u.a)*v*dt;u.z+=Math.cos(u.a)*v*dt;cal(u,d>9?'Sprint_Loop':'Jog_Fwd_Loop')}else if(u.cd<0){u.cd=1+R()*1.6;u.hv=1;u.vr=0;cal(u,u.mz?'Sword_Attack':['Sword_Regular_A','Sword_Regular_B','Sword_Regular_C'][R()*3|0])}else cal(u,'Idle_Shield_Loop')}
 for(let i=0;i<l.length;i++){const a=l[i];if(a.olu)continue;for(let j=i+1;j<l.length;j++){const b=l[j];if(b.olu)continue;const x=b.x-a.x,z=b.z-a.z,q=x*x+z*z;if(q<.72&&q>1e-5){const s=Math.sqrt(q),k=(.85-s)/s*.4;a.x-=x*k;a.z-=z*k;b.x+=x*k;b.z+=z*k}}const x=a.x-h.x,z=a.z-h.z,q=x*x+z*z;if(q<.72&&q>1e-5){const s=Math.sqrt(q);a.x=h.x+x/s*.85;a.z=h.z+z/s*.85}}
 if(vt>0&&!sav.vr&&vt<sav.vd*.6){sav.vr=1;for(const u of l)if(u.tak&&!u.olu){const x=u.x-h.x,z=u.z-h.z,d=Math.hypot(x,z);if(d<(atli?3.2:2.5)&&(x*Math.sin(h.a)+z*Math.cos(h.a))/d>.25){u.can-=2;u.hv=0;if(u.can<=0){u.olu=.01;cal(u,'Death01');sav.dus++}else cal(u,'Hit_Chest')}}}
 if(vt>(sav.ev||0)){sav.vr=0;sav.vd=vt}sav.ev=vt;
 sav.l=l.filter(u=>u.olu<5);if(ya<sav.n)dogur();
 for(const k in hz.tur)for(const L of hz.tur[k])for(const i of L)i.count=0;const cx=cam.position.x,cz=cam.position.z,s=Math.sin(cy),c=Math.cos(cy);
 for(const u of sav.l){const x=u.x-cx,z=u.z-cz,d=Math.hypot(x,z);if(d>5&&(x*s+z*c)/d<.25)continue;const L=hz.tur[u.t][sav.hafif?d<5?1:2:d<7?0:d<17?1:2],k=hz.kl[u.kl],r=k.o+Math.min(k.f-1,Math.floor((u.don?u.s%k.d:Math.min(u.s,k.d*.99))*hz.FPS));mr.makeRotationY(u.a).scale(bak.set(u.b,u.b,u.b)).setPosition(u.x,yer(u.x,u.z)-Math.max(0,u.olu-4)*.4,u.z);for(const i of L){i.setMatrixAt(i.count,mr);i.geometry.attributes.iA.setXYZ(i.count++,r,u.es,u.mix)}}
 for(const k in hz.tur)for(const L of hz.tur[k])for(const i of L)if(i.count){i.instanceMatrix.needsUpdate=true;i.geometry.attributes.iA.needsUpdate=true}}
/* ölçüm */
const ADM=[[20],[40],[60],[80],[100],[60,1]],SON=[];let ol=null,otoAz=true;
function hafif(a){sav.hafif=a;pr=a?Math.min(1,devicePixelRatio||1):sav.pr0;sun.castShadow=!a;boyut()}
function savasAc(){if(!hz){hz=hazirSavas()}for(const k of insan)if(k!=h)k.dis.visible=false;sav={l:[],n:40,dus:0,pr0:pr};h.x=SAVM[0];h.z=SAVM[1]-9;h.a=0;cy=0;cp=.16;kur(40)}
function savasKapat(){hafif(false);for(const k in hz.tur)for(const L of hz.tur[k])for(const i of L)i.count=0;for(const k of insan)k.dis.visible=true;sav=null;h.x=0;h.z=-6}
function olcBasla(){SON.length=0;otoAz=false;$('sonuc').classList.add('hide');ol={i:-1,t:0,k:[]};sonraki()}
function sonraki(){ol.i++;if(ol.i>=ADM.length)return bitti();const[n,a]=ADM[ol.i];hafif(!!a);sav.n=n;kur(n);ol.t=0;ol.k=[]}
function olc(ms){if(!ol)return;ol.t+=ms/1000;if(ol.t>1.5)ol.k.push(ms);const[n,a]=ADM[ol.i];$('mes').textContent=`Ölçülüyor: ${n} asker${a?', hafif görüntü':''}. Sen de savaş!`;if(ol.t>7.5){const k=ol.k.slice().sort((x,y)=>x-y),o=k.reduce((x,y)=>x+y,0)/k.length;SON.push([n,a,Math.round(1000/o),Math.round(1000/k[Math.floor(k.length*.95)])]);sonraki()}}
function bitti(){ol=null;hafif(false);$('mes').textContent='';const tam=SON.filter(s=>!s[1]),iyi=tam.filter(s=>s[2]>=40&&s[3]>=25).pop(),hf=SON.find(s=>s[1]);const y=iyi?.[0]>=80?'Kalabalık savaş bu telefonda rahat çalışıyor.':iyi?.[0]>=40?`${iyi[0]} askere kadar rahat. Üstü için sadeleştirme gerekir.`:hf[2]>=40?'Hafif görüntüyle çalışıyor, tam görüntü ağır geliyor.':'Bu telefon zorlanıyor, sahneyi hafifletmemiz gerekir.';
 $('sonuc').innerHTML=`<b>${y}</b><table><tr><th>Asker</th><th>Ortalama</th><th>En kötü an</th></tr>${SON.map(s=>`<tr><td>${s[0]}${s[1]?' hafif':''}</td><td>${s[2]}</td><td>${s[3]}</td></tr>`).join('')}</table><p>Kare/sn. 40 ve üstü akıcı, 30 altı takılır. Ekran ${Math.round(W*pr)}×${Math.round(H*pr)}.</p><button id="kap">Savaşa devam</button>`;$('sonuc').classList.remove('hide');$('kap').onclick=()=>$('sonuc').classList.add('hide')}
$('sav').onclick=()=>{if(sav){ol=null;otoAz=true;$('mes').textContent='';$('sonuc').classList.add('hide');savasKapat();$('sav').textContent='Savaş testi';$('kal').classList.remove('hide');return}$('mes').textContent='Ordular hazırlanıyor…';setTimeout(()=>{savasAc();$('sav').textContent='Köye dön';$('kal').classList.add('hide');olcBasla()},60)};
const EK=()=>{Object.assign(self.stil,{savasAc,savasAdim,kur,SON,bitti,hafif});Object.defineProperties(self.stil,{sav:{get:()=>sav},hz:{get:()=>hz}})};
isik();let on=0,ort=16,ks=0,bt=0,dur=false;
function dongu(ms){if(dur)return;requestAnimationFrame(dongu);const dt=Math.min(.05,(ms-on)/1000||.016);ort=ort*.95+(ms-on)*.05;olc(ms-on);on=ms;adim(dt,ms/1000);rn.render(sc,cam);if((bt-=dt)<0){bt=.5;$('bil').textContent=Math.round(1000/ort)+' kare/sn · '+(sav?sav.n+' asker':insan.length+' kişi')}if(otoAz&&++ks>150&&ort>30&&pr>1){ks=0;pr=Math.max(1,pr*.85);boyut()}}
self.stil={sc,cam,rn,insan,h,KP,DOM,adim,G,vurus,binis,CL,gece(v){gece=v;isik()},bakis(a,b,d){cy=a;cp=b;if(d)cd=d},dur(){dur=true},ciz(dt=.016,t=1){adim(dt,t);rn.render(sc,cam)},ekle(){$('kal').click()},T};
EK();$('yuk').style.opacity=0;setTimeout(()=>$('yuk').remove(),900);requestAnimationFrame(dongu);
