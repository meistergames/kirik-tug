# Simge sayfası: game-icons.net (CC BY 3.0) + düz daire. python3 yap.py icons.json cikti.png
import json,sys,io,cairosvg
from PIL import Image,ImageDraw
d=json.load(open(sys.argv[1]))['icons']
L=['broadsword','high-shot','round-shield','dodging','horse-head','crown-coin','visored-helm','laurels','sun','crossed-swords','shield-echoes','flying-flag','crown','treasure-map']
N=128;S=Image.new('RGBA',(N*4,N*4),(255,255,255,0))
def koy(i,im):S.paste(im,((i%4)*N,(i//4)*N))
for i,n in enumerate(L):
    if n not in d: print('yok',n);continue
    g=cairosvg.svg2png(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -20 552 552" color="#fff">{d[n]["body"].replace("currentColor","#fff")}</svg>'.encode(),output_width=N,output_height=N)
    a=Image.open(io.BytesIO(g)).split()[3];im=Image.new('RGBA',(N,N),(255,255,255,0));im.putalpha(a);koy(i,im)
def daire(f):
    im=Image.new('L',(N*4,N*4),0);f(ImageDraw.Draw(im));a=im.resize((N,N),Image.LANCZOS);o=Image.new('RGBA',(N,N),(255,255,255,0));o.putalpha(a);return o
koy(14,daire(lambda q:q.ellipse((10,10,501,501),fill=255)))
koy(15,daire(lambda q:q.ellipse((10,10,501,501),outline=255,width=16)))
S.save(sys.argv[2])
