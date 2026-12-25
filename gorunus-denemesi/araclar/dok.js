
self.DOK=()=>{const out={tex:null,kl:{},m:{}};const k=h,sk=k.dis.children[0].skeleton,nb=sk.bones.length,FPS=60;let n=0;
 const HIZ={Walk_Loop:.25,Jog_Fwd_Loop:.62,Sprint_Loop:.95,Driving_Loop:.8,Roll:.5,Sword_Regular_A:.3,Sword_Regular_B:.3,Sword_Regular_C:.3,Sword_Attack:.3};
 const AD=Object.keys(CL);for(const a of AD){const f=Math.max(2,Math.round(CL[a].duration*FPS));out.kl[a]={o:n,f,d:CL[a].duration};n+=f}
 const d=new Float32Array(nb*3*n*4),m=new T.Matrix4,E=new T.Euler,Q=new T.Quaternion;k.dis.position.set(0,0,0);k.dis.rotation.set(0,0,0);k.mx.stopAllAction();
 for(const a of AD){const c=out.kl[a],y=k.mx.clipAction(CL[a]),e=HIZ[a]||0;y.reset();y.enabled=true;y.setEffectiveWeight(1);y.setLoop(T.LoopRepeat);y.play();for(let f=0;f<c.f;f++){y.time=Math.min(c.d*.9995,f/FPS);k.mx.update(0);
   const w=2*Math.PI*Math.max(1,Math.round((3+e*6)*c.d/6.283))/c.d;k.pe.forEach((b,i)=>{E.set(.05+e*(.34-i*.06)+Math.sin(w*f/FPS-i*.9)*(.03+e*.07),Math.sin(w*f/FPS-i)*.03,0);b.quaternion.copy(k.q0[i]).multiply(Q.setFromEuler(E))});
   k.dis.updateMatrixWorld(true);sk.bones.forEach((b,i)=>{m.multiplyMatrices(b.matrixWorld,sk.boneInverses[i]);const g=m.elements,q=((c.o+f)*nb*3+i*3)*4;for(let r=0;r<3;r++)d.set([g[r],g[r+4],g[r+8],g[r+12]],q+r*4)})}y.stop()}
 const b64=a=>{const u=new Uint8Array(a.buffer,a.byteOffset,a.byteLength);let s='';for(let i=0;i<u.length;i+=32768)s+=String.fromCharCode(...u.subarray(i,i+32768));return btoa(s)};
 out.nb=nb;out.n=n;out.tex=b64(d);
 const az=(g,o)=>{const p=g.attributes.position.array,ix=new Uint32Array(g.index.array);const y=o==1?ix:MeshoptSimplifier.simplify(ix,p,3,Math.floor(ix.length*o/3)*3,.06,['Prune'])[0];const u=new Map,yi=new Uint32Array(y.length);y.forEach((v,i)=>{if(!u.has(v))u.set(v,u.size);yi[i]=u.get(v)});const r={i:b64(yi)};for(const[a,q]of[['position',3],['normal',3],['color',3],['skinIndex',4],['skinWeight',4]]){const s=g.attributes[a],arr=new Float32Array(u.size*q);for(const[e,j]of u)for(let c=0;c<q;c++)arr[j*q+c]=s.array[e*q+c];r[a]=b64(arr)}return r};
 for(const[t,l]of Object.entries({kahraman:[1],kilicli:[.6,.22,.09],mizrakli:[.6,.22,.09],koylu:[.6,.22,.09],dusman:[.6,.22,.09],dusmanM:[.6,.22,.09]}))out.m[t]=l.map(o=>[KIY[t].K,KIY[t].M].filter(x=>x).map(g=>az(g,o)));
 return JSON.stringify(out)};
