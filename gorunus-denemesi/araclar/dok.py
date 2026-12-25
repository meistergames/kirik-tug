from bak import *
import base64,json
s=open('site/sahne.js').read()
k='&&hamP[i*3+2]<.03)c=o.sac;'
assert s.count(k)==1
s=s.replace(k,k+'if(o.migfer&&/Head/.test(n)&&y>KP.Head.y+.12)s=-.035;')+open('dok.js').read()
with sync_playwright() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-unsafe-swiftshader']);g=b.new_context(viewport={'width':300,'height':150}).new_page();g.on('pageerror',lambda e:print('HATA',str(e)[:300]))
    g.route('**/three@0.160.0/**',lambda r:r.fulfill(body=open('node_modules/three/'+r.request.url.split('three@0.160.0/')[1]).read(),content_type='text/javascript'))
    g.route(lambda u:'meshoptimizer@' in u,lambda r:r.fulfill(body=open('node_modules/meshoptimizer/meshopt_simplifier.js').read(),content_type='text/javascript'));g.route('**/fonts.g*/**',lambda r:r.abort());g.route('**/sahne.js',lambda r:r.fulfill(body=s,content_type='text/javascript'))
    g.goto('http://127.0.0.1:8123/index.html');g.wait_for_function('self.DOK&&self.stil',timeout=60000);g.evaluate('stil.dur()')
    o=g.evaluate('DOK()');open('/home/claude/godot/ham.json','w').write(o);j=json.loads(o);print(j['nb'],j['n'],len(o)>>20,'MB',{k:[[len(base64.b64decode(x['i']))//12 for x in l] for l in v] for k,v in j['m'].items()});print({k:round(v['d'],2) for k,v in j['kl'].items()});b.close()
