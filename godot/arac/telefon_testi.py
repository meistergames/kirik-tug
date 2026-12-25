import http.server,threading
from playwright.sync_api import sync_playwright
class Q(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a,**k):super().__init__(*a,directory='site',**k)
    def log_message(s,*a):pass
sv=http.server.ThreadingHTTPServer(('127.0.0.1',8124),Q);threading.Thread(target=sv.serve_forever,daemon=True).start()
with sync_playwright() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
    def ac(**k):
        g=b.new_context(**k).new_page();g.on('pageerror',lambda e:print('HATA',str(e)[:300]));g.on('console',lambda m:m.type=='error' and print('KONSOL',m.text[:300]))
        g.goto('http://127.0.0.1:8124/index.html');g.wait_for_function("document.getElementById('y').style.display=='none'",timeout=120000);g.wait_for_timeout(7000);return g
    # bilgisayar: 3. bölüm, tıkla, Q, tekerlek
    g=ac(viewport={'width':700,'height':360});g.screenshot(path='w0.png')
    g.mouse.click(494,236);g.wait_for_timeout(24000);g.mouse.click(350,200);g.wait_for_timeout(1500);g.keyboard.press('q');g.wait_for_timeout(1500)
    for i in range(4):g.mouse.wheel(0,120);g.wait_for_timeout(300)
    g.wait_for_timeout(2500);g.screenshot(path='w1.png');print('kilit',g.evaluate('!!document.pointerLockElement'));g.context.close()
    # telefon: iki parmak
    g=ac(viewport={'width':360,'height':700},has_touch=True,is_mobile=True);c=g.context.new_cdp_session(g);L=lambda x,y:(360-y,x)
    T=lambda t,l:c.send('Input.dispatchTouchEvent',{'type':t,'touchPoints':[dict(zip('xy',L(*q)),id=i) for i,q in enumerate(l)]})
    T('touchStart',[(494,236)]);g.wait_for_timeout(600);T('touchEnd',[]);g.wait_for_timeout(24000)
    T('touchStart',[(250,150),(450,150)]);g.wait_for_timeout(900)
    for d in(30,60,85):T('touchMove',[(250+d,150),(450-d,150)]);g.wait_for_timeout(700)
    T('touchEnd',[]);g.wait_for_timeout(2500);g.screenshot(path='w2.png');b.close()
import cv2,numpy as np
cv2.imwrite('w.png',np.vstack([cv2.imread('w0.png'),cv2.imread('w1.png'),cv2.rotate(cv2.imread('w2.png'),cv2.ROTATE_90_COUNTERCLOCKWISE)]))
