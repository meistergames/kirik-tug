import http.server,threading,sys,json,collections
from playwright.sync_api import sync_playwright
class Q(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a,**k):super().__init__(*a,directory='site',**k)
    def log_message(s,*a):pass
sv=http.server.ThreadingHTTPServer(('127.0.0.1',0),Q);threading.Thread(target=sv.serve_forever,daemon=True).start()
JS='''
window.K=[];window.G={};window.O=[];let ci=false,cur=null;
const raf=window.requestAnimationFrame.bind(window);
window.requestAnimationFrame=f=>raf(t=>{const a=performance.now();const o=cur;cur={};f(t);const d=performance.now()-a;K.push([a,d]);if(d>14)O.push([a|0,d|0,cur]);cur=o;});
const P=WebGL2RenderingContext.prototype;
for(const n of ['drawElements','drawElementsInstanced','drawArrays','drawArraysInstanced'])P[n]=function(){};
for(const n of Object.getOwnPropertyNames(P)){let d=Object.getOwnPropertyDescriptor(P,n);if(typeof d.value!=='function'||n.startsWith('draw'))continue;const g=d.value;
P[n]=function(...a){const t=performance.now();const r=g.apply(this,a);const e=performance.now()-t;const q=G[n]||(G[n]=[0,0,0]);q[0]++;q[1]+=e;if(e>q[2])q[2]=e;if(cur){cur[n]=(cur[n]||0)+e;}return r;};}
const ss=P.shaderSource;P.shaderSource=function(s,t){const L=t.split(String.fromCharCode(10));O.push([performance.now()|0,'SHADER',L.filter(q=>q.startsWith('#define ')&&q.length<48).map(q=>q.slice(8)).slice(0,60).join(' ')+' || '+L.filter(q=>q.includes('m_')).slice(0,5).join(' ').slice(0,200)]);return ss.call(this,s,t)};const gp=P.getParameter;window.PP={};P.getParameter=function(x){const q=PP[x]||(PP[x]=[0,0,(new Error).stack.split(String.fromCharCode(10)).slice(2,9).map(s=>s.trim().slice(0,60)).join('|')]);const t=performance.now();const r=gp.call(this,x);q[0]++;q[1]+=performance.now()-t;return r};
for(const n of ['decodeAudioData','createBuffer']){const g=BaseAudioContext.prototype[n];BaseAudioContext.prototype[n]=function(...a){const t=performance.now();const r=g.apply(this,a);O.push([t|0,'ses '+n,a[1]||0]);return r}}
'''
with sync_playwright() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--autoplay-policy=no-user-gesture-required'])
    g=b.new_context(viewport={'width':844,'height':390}).new_page();g.add_init_script(JS)
    g.on('console',lambda m:m.type=='error' and print('KONSOL',m.text[:200]))
    g.goto('http://127.0.0.1:%d/index.html'%sv.server_address[1]);g.wait_for_function("document.getElementById('y').style.display=='none'",timeout=120000);g.wait_for_timeout(5000)
    print('acilis',g.evaluate('performance.now()|0'))
    if len(sys.argv)<3: 
        b.close();b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']);g=b.new_page(viewport={'width':844,'height':390});g.goto('http://127.0.0.1:%d/index.html'%sv.server_address[1]);g.wait_for_timeout(22000);g.screenshot(path='m.png');sys.exit()
    x,y=map(int,sys.argv[1:3]);g.mouse.click(x,y);g.wait_for_timeout(6000)
    for i in range(14):g.mouse.click(620,350);g.wait_for_timeout(500)
    t0=g.evaluate('performance.now()');g.evaluate('window.G2=JSON.stringify(G)');print('yuru',int(t0))
    c=g.context.new_cdp_session(g);c.send('Profiler.enable');c.send('Profiler.setSamplingInterval',{'interval':500});c.send('Profiler.start')
    g.keyboard.down('w')
    for i in range(12):g.wait_for_timeout(5000);g.mouse.move(420+i%2*60,200)
    pr=c.send('Profiler.stop')['profile'];g.keyboard.up('w')
    K=[d for t,d in g.evaluate('K') if t>t0];K.sort();n=len(K)
    print('kare',n,'orta %.1f %%95 %.1f %%99 %.1f en kötü %.1f ms'%(K[n//2],K[int(n*.95)],K[int(n*.99)],K[-1]))
    for o in g.evaluate('O'):print(o[0],o[1],sorted(((k,round(v,1)) for k,v in o[2].items()),key=lambda q:-q[1])[:4] if isinstance(o[2],dict) else o[2]) if o[0]>t0 and (o[1].__class__ is str or o[1]>19) else 0
    G=g.evaluate('G');G2=json.loads(g.evaluate('G2'));D={k:[round(v[i]-G2.get(k,[0,0,0])[i],1) for i in(0,1)] for k,v in G.items()}
    print(sorted(D.items(),key=lambda q:-q[1][1])[:12]);print({k:v for k,v in D.items() if 'compile' in k or 'link' in k})
    self_=collections.Counter();N={q['id']:q for q in pr['nodes']}
    for i,dt in zip(pr['samples'],pr['timeDeltas']):self_[N[i]['callFrame']['functionName'] or '?']+=dt/1000
    print([(k[:40],int(v)) for k,v in self_.most_common(22)])
    print('PARAM',g.evaluate('PP'))
    b.close()
