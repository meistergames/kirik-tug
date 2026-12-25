import http.server,threading
from playwright.sync_api import sync_playwright
class Q(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a,**k):super().__init__(*a,directory='site',**k)
    def log_message(s,*a):pass
sv=http.server.ThreadingHTTPServer(('127.0.0.1',8124),Q);threading.Thread(target=sv.serve_forever,daemon=True).start()
with sync_playwright() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
    g=b.new_context(viewport={'width':390,'height':760},device_scale_factor=1,has_touch=True,is_mobile=True).new_page()
    g.on('pageerror',lambda e:print('HATA',str(e)[:300]));g.on('console',lambda m:m.type in('error','warning') and print('KONSOL',m.text[:300]))
    g.goto('http://127.0.0.1:8124/index.html');g.wait_for_function("document.getElementById('y').style.display=='none'||document.getElementById('c').style.display=='none'",timeout=120000);g.wait_for_timeout(9000);g.screenshot(path='w0.png')
    # kart dik ekranda döner: 'Savaşa gir' mantıksal ortada, y~0.8
    c=g.context.new_cdp_session(g)
    def dok(x,y,t=250):
        c.send('Input.dispatchTouchEvent',{'type':'touchStart','touchPoints':[{'x':x,'y':y,'id':1}]});g.wait_for_timeout(t);c.send('Input.dispatchTouchEvent',{'type':'touchEnd','touchPoints':[]});g.wait_for_timeout(1500)
    dok(390-295,380,900);g.wait_for_timeout(5000);g.screenshot(path='w1.png')
    L=lambda x,y:(390-y,x)  # yatay -> dik ekran
    x,y=L(760-46,27);dok(x,y,120);g.wait_for_timeout(2500);g.screenshot(path='w1.png')
    x,y=L(300,365);dok(x,y,120)  # bir birlik kartı
    x,y=L(420,170);dok(x,y,120);g.wait_for_timeout(500)
    a,b_=L(600,200);c.send('Input.dispatchTouchEvent',{'type':'touchStart','touchPoints':[{'x':a,'y':b_,'id':1}]});g.wait_for_timeout(700);a2,b2=L(500,190);c.send('Input.dispatchTouchEvent',{'type':'touchMove','touchPoints':[{'x':a2,'y':b2,'id':1}]});g.wait_for_timeout(700);c.send('Input.dispatchTouchEvent',{'type':'touchEnd','touchPoints':[]})
    g.wait_for_timeout(6000);g.screenshot(path='w2.png');b.close()
import cv2,numpy as np
cv2.imwrite('w.png',np.vstack([cv2.rotate(cv2.imread(f'w{i}.png'),cv2.ROTATE_90_COUNTERCLOCKWISE) for i in range(3)]))
