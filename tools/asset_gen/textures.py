"""Makes every texture in assets/textures. Run: python3 textures.py"""
import numpy as np, cv2, cairocffi as cairo, math, os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/textures/')
N=1024; rng=np.random.default_rng(100)
def noise(fx,fy=None):
    fy=fy or fx; g=rng.random((fy,fx),dtype=np.float32)
    g=np.pad(g,((2,2),(2,2)),mode='wrap')
    # sample a wrapped grid so every texture tiles, whatever the frequency
    u=((np.arange(N)+.5)/N*fx+1.5).astype(np.float32); v=((np.arange(N)+.5)/N*fy+1.5).astype(np.float32)
    mx,my=np.meshgrid(u,v); return np.clip(cv2.remap(g,mx,my,cv2.INTER_CUBIC),0,1)
def fbm(f,o=5,g=.55):
    t=np.zeros((N,N),np.float32);a=1;s=0
    for _ in range(o):
        if f>N: break
        t+=a*noise(f);s+=a;a*=g;f*=2
    return t/s
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,m): return a+(b-a)*(m[...,None] if np.ndim(a)>=1 and np.ndim(b)>=1 and m.ndim==2 and (np.ndim(a)==3 or np.shape(a)==(3,)) else m)
C=lambda *c: np.array(c,np.float32)/255
def flat(c): return np.ones((N,N,3),np.float32)*C(*c)
def save(n,alb,h,r,s=4):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s*8; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s*8
    k=1/np.sqrt(dx*dx+dy*dy+1); nm=np.stack([-dx*k,dy*k,k],-1)*.5+.5
    u=lambda a:(np.clip(a,0,1)*255).astype(np.uint8)
    cv2.imwrite(OUT+n+'_albedo.png',u(alb)[...,::-1]); cv2.imwrite(OUT+n+'_normal.png',u(nm)[...,::-1])
    cv2.imwrite(OUT+n+'_rough.png',u(r))
def lines(n,l,th=1,ang=None):
    m=np.zeros((N,N),np.uint8)
    for _ in range(n):
        x,y=rng.integers(0,N,2); a=rng.uniform(0,6.28) if ang is None else rng.normal(ang,.12); L=rng.uniform(.2,1)*l
        cv2.line(m,(int(x),int(y)),(int(x+L*math.cos(a)),int(y+L*math.sin(a))),int(rng.integers(60,255)),th,cv2.LINE_AA)
    return m.astype(np.float32)/255
big=fbm(4); mid=fbm(16); fine=fbm(128,4); grime=ss(.5,.75,fbm(3,7))
# plaster
a=mix(flat((176,174,160)),C(128,124,106),grime*.75)*(0.9+.2*fine[...,None]); cr=np.abs(fbm(5,6)-.5); cr=1-ss(0,.006,cr); cr*=ss(.5,.62,noise(4))
a=mix(a,C(58,54,46),cr*.8); save('plaster',a,fine*.10+mid*.12-cr*.25,.78+.15*fine,3)
# painted wall, chipped
chip=np.clip(ss(.70,.72,fbm(11,7,.62))+ss(.80,.83,fbm(40,4)),0,1); a=mix(flat((78,98,90)),C(54,68,62),grime); a*=(.92+.16*fine[...,None])
a=mix(a,C(150,145,130)*(.8+.3*fine[...,None]),chip); save('paint',a,-chip*.22+fine*.04+mid*.05,.42+.4*chip+.2*grime,3)
# floor: 4x4 vinyl tiles
y,x=np.mgrid[0:N,0:N]; t=N//4; gx=np.minimum(x%t,t-x%t); gy=np.minimum(y%t,t-y%t); seam=1-ss(1,4,np.minimum(gx,gy).astype(np.float32))
tid=rng.random((4,4),dtype=np.float32)[(y//t),(x//t)]; chk=((x//t+y//t)%2).astype(np.float32)
a=mix(flat((124,122,110)),C(88,92,86),chk)*(.88+.2*tid[...,None]); a*=(.88+.24*fbm(64,4)[...,None]); a=mix(a,C(48,42,34),grime*.7); sc=np.clip(lines(160,120),0,1)
a=mix(a,C(150,148,138),sc*.18); a=mix(a,C(26,24,20),seam*.85); save('floor',a,-seam*.3-sc*.03+tid*.03+fine*.02,.22+.45*grime+.25*sc+.15*mid+.3*seam,3)
# ceiling tile
t=N//2; gx=np.minimum(x%t,t-x%t); gy=np.minimum(y%t,t-y%t); seam=1-ss(6,9,np.minimum(gx,gy).astype(np.float32)); pit=ss(.66,.72,fbm(128,3))
st=ss(.56,.64,fbm(3,6)); ring=np.clip(st*(1-ss(.64,.7,fbm(3,6))),0,1); a=flat((158,156,146))*(.92+.12*fine[...,None]); a=mix(a,C(112,88,54),st*.5); a=mix(a,C(40,40,38),pit*.6); a=mix(a,C(96,98,98),seam)
save('ceiling',a,-pit*.15+seam*.3,.9-.3*seam,3)
# steel painted
w=ss(.6,.68,fbm(8,7)); sc=np.clip(lines(260,90),0,1); a=flat((92,98,98))*(.88+.2*mid[...,None]); a=mix(a,C(84,52,30)*(.7+.6*fine[...,None]),w*.85); a=mix(a,C(160,160,156),sc*.3)
save('steel',a,-w*.1+fine*w*.18-sc*.04+mid*.04,.38+.45*w+.12*mid,3)
# dark metal brushed
br=cv2.blur(rng.random((N,N),dtype=np.float32),(91,1)); br=(br-br.min())/(br.max()-br.min()); a=flat((48,51,54))*(.75+.5*br[...,None]); a=mix(a,C(24,22,20),grime*.5); save('metal',a,br*.06,.3+.25*br+.2*grime,2)
# concrete
ho=ss(.80,.84,fbm(90,3)); a=flat((104,102,97))*(.72+.55*fbm(6,7)[...,None]); a=mix(a,C(40,39,36),ho); save('concrete',a,-ho*.3+mid*.2+fine*.12,.8+.15*fine,3)
# fabric
wv=(np.sin(x*2*np.pi/8)*np.sin(y*2*np.pi/8)+1)/2; a=flat((132,134,124))*(.8+.2*wv[...,None].astype(np.float32))*(.85+.25*big[...,None]); a=mix(a,C(96,78,52),grime*.35); save('fabric',a,wv.astype(np.float32)*.08+big*.5,.95*np.ones((N,N)),3)
# wood laminate
g=cv2.resize(rng.random((256,8),dtype=np.float32),(N,N),interpolation=cv2.INTER_CUBIC); a=mix(flat((104,76,50)),C(60,42,27),np.clip(g*.8+.3*mid,0,1)); a=mix(a,C(36,28,20),grime*.5); save('wood',a,g*.05,.45+.25*grime,2)

# --- pictures -------------------------------------------------------------
def surf(w,h,bg):
    s=cairo.ImageSurface(cairo.FORMAT_RGB24,w,h);c=cairo.Context(s);c.set_source_rgb(*C(*bg));c.paint();return s,c
def wob(c,pts,col,lw,n=3,j=3.5,close=False):
    c.set_line_cap(1);c.set_line_join(1)
    for k in range(n):
        c.set_source_rgba(*[float(v) for v in C(*col)],.62);c.set_line_width(lw*rng.uniform(.6,1.1)); P=[]
        seq=pts+[pts[0]] if close else pts
        for (x0,y0),(x1,y1) in zip(seq,seq[1:]):
            m=max(2,int(math.hypot(x1-x0,y1-y0)/22))
            P+=[(x0+(x1-x0)*i/m+rng.normal(0,j),y0+(y1-y0)*i/m+rng.normal(0,j)) for i in range(m)]
        P.append(seq[-1]); c.move_to(*P[0]); [c.line_to(*p) for p in P[1:]]; c.stroke()
def scrib(c,x,y,w,h,col,lw=7,step=9):
    P=[];yy=y;f=0
    while yy<y+h: P.append((x+(w if f else 0)+rng.normal(0,5),yy+rng.normal(0,3)));yy+=step;f^=1
    wob(c,P,col,lw,1,2)
def ell(x,y,rx,ry,n=18): return [(x+rx*math.cos(i*6.283/n),y+ry*math.sin(i*6.283/n)) for i in range(n)]
def girl(c,x,y,s=1,coat=(226,176,30)):
    wob(c,ell(x,y-95*s,26*s,28*s),(70,44,30),5); scrib(c,x-24*s,y-124*s,48*s,20*s,(90,52,24),6,6)
    wob(c,[(x-18*s,y-66*s),(x+18*s,y-66*s),(x+44*s,y+20*s),(x-44*s,y+20*s)],coat,7,3,close=True); scrib(c,x-30*s,y-56*s,60*s,70*s,coat,8,8)
    for d in(-1,1): wob(c,[(x+d*14*s,y+22*s),(x+d*16*s,y+62*s)],(60,60,70),6); wob(c,[(x+d*24*s,y-48*s),(x+d*58*s,y-14*s)],coat,6)
    c.set_source_rgb(.15,.1,.1); [ (c.arc(x+d*9*s,y-98*s,3.4*s,0,7),c.fill()) for d in(-1,1)]
def out(s,n,grain=.07,vig=.25,blur=0,tone=None):
    h,w=s.get_height(),s.get_width(); a=np.frombuffer(bytes(s.get_data()),np.uint8).reshape(h,w,4)[...,:3].astype(np.float32)/255
    if blur: a=cv2.GaussianBlur(a,(0,0),blur)
    g=cv2.resize(rng.random((h//3,w//3),dtype=np.float32),(w,h)); a*=1-grain+2*grain*g[...,None]*.8
    yy,xx=np.mgrid[0:h,0:w]; r=np.hypot((xx/w-.5)*2,(yy/h-.5)*2); a*=(1-vig*ss(.5,1.4,r))[...,None]
    cv2.imwrite(OUT+n+'.png',(np.clip(a,0,1)*255).astype(np.uint8))
P=(226,218,196)
s,c=surf(640,480,P); wob(c,[(90,380),(90,210)],(110,66,34),9);wob(c,[(90,320),(540,320),(540,380)],(110,66,34),9);scrib(c,110,262,410,56,(70,110,170),9);wob(c,ell(150,250,42,20),(120,120,130),5);wob(c,ell(160,222,24,24),(70,44,30),5);wob(c,[(420,80),(540,80),(540,180),(420,180)],(60,60,70),6,close=True);scrib(c,428,88,104,84,(240,190,50),7,10);out(s,'draw_bed')
s,c=surf(640,480,P); wob(c,[(180,390),(180,200),(470,200),(470,390)],(160,50,40),9);wob(c,[(160,205),(325,95),(490,205)],(160,50,40),9);scrib(c,190,214,270,90,(190,80,60),7,12);wob(c,[(300,390),(300,310),(350,310),(350,390)],(80,50,30),7);scrib(c,20,396,600,40,(70,130,60),9,9);wob(c,[(325,95),(325,40),(370,55),(325,70)],(50,60,130),6);girl(c,90,340,.9);out(s,'draw_school')
s,c=surf(640,480,P); [scrib(c,20,250+i*34,600,26,((50,110,170),(60,130,180),(40,90,150))[i%3],9,8) for i in range(4)];wob(c,ell(530,90,44,44),(236,170,40),8);[wob(c,[(530+60*math.cos(a),90+60*math.sin(a)),(530+88*math.cos(a),90+88*math.sin(a))],(236,170,40),6) for a in np.arange(0,6.2,.7)];scrib(c,20,394,600,60,(210,170,100),9,9);girl(c,150,360,.9);wob(c,[(330,240),(440,240),(420,272),(350,272)],(130,50,40),7,close=True);wob(c,[(385,240),(385,150),(430,215),(385,215)],(80,80,90),6);out(s,'draw_sea')
s,c=surf(640,480,P); scrib(c,225,60,190,350,(30,30,34),10,8);wob(c,[(220,410),(220,55),(420,55),(420,410)],(20,20,24),11);scrib(c,20,412,600,40,(90,90,90),8,9);c.set_source_rgb(.85,.65,.2);c.arc(395,245,9,0,7);c.fill();girl(c,130,352,.8);out(s,'draw_door')
# the drawing pinned in the first room: family, door, signed MARA
s,c=surf(640,480,P); girl(c,300,360,.95);wob(c,ell(160,190,34,36),(70,44,30),6);wob(c,[(160,226),(160,340),(130,410)],(60,60,70),9);wob(c,[(160,340),(190,410)],(60,60,70),9);wob(c,[(160,260),(250,320)],(60,60,70),8);wob(c,[(160,260),(110,320)],(60,60,70),8);scrib(c,126,232,68,100,(150,160,170),8,9)
wob(c,[(450,410),(450,120),(570,120),(570,410)],(20,20,24),9);scrib(c,456,126,108,278,(60,60,66),8,10)
c.select_font_face('Comic Sans MS');L={'M':[(0,60),(4,0),(22,34),(40,0),(46,60)],'A':[(0,60),(20,0),(42,60),(32,38),(9,38)],'R':[(0,60),(0,0),(32,8),(30,28),(2,32),(36,60)]}
for i,ch in enumerate('MARA'): wob(c,[(30+i*62+a,36+b) for a,b in L[ch]],(170,40,50),8,3,1.5)
out(s,'draw_family')
def photo(n,h,old):
    s,c=surf(480,600,(120,112,96)); g=cairo.LinearGradient(0,0,0,600);g.add_color_stop_rgb(0,.22,.21,.2);g.add_color_stop_rgb(1,.42,.39,.34);c.set_source(g);c.paint()
    c.set_source_rgb(.12,.12,.12);c.rectangle(150,90,190,430);c.fill();c.set_source_rgb(.3,.3,.29);c.rectangle(163,103,164,417);c.fill()
    c.set_source_rgb(.36,.33,.28);c.rectangle(0,520,480,80);c.fill()
    b=545;x=245;w=h*.2
    c.set_source_rgba(0,0,0,.35);c.save();c.translate(x,b);c.scale(1,.16);c.arc(0,0,w*1.3,0,7);c.restore();c.fill()
    c.set_source_rgb(.16,.15,.17);c.rectangle(x-w*.4,b-h*.25,w*.3,h*.25);c.rectangle(x+w*.1,b-h*.25,w*.3,h*.25);c.fill()
    g=cairo.LinearGradient(x-w,0,x+w,0);g.add_color_stop_rgb(0,.78,.6,.16);g.add_color_stop_rgb(1,.45,.33,.08);c.set_source(g)
    c.move_to(x-w*.45,b-h*.78);c.curve_to(x-w*.95,b-h*.6,x-w*.9,b-h*.3,x-w*.85,b-h*.2);c.line_to(x+w*.85,b-h*.2);c.curve_to(x+w*.9,b-h*.3,x+w*.95,b-h*.6,x+w*.45,b-h*.78);c.close_path();c.fill()
    c.save();c.translate(x,b-h*.86);c.scale(1,1.15);c.arc(0,0,h*.115,0,7);c.restore();c.fill();c.set_source_rgb(.07,.06,.06);c.save();c.translate(x,b-h*.85);c.scale(1,1.2);c.arc(0,0,h*.075,0,7);c.restore();c.fill()
    out(s,n,.14,.6,1.6)
photo('photo_child',230,0);photo('photo_adult',385,1)
s,c=surf(700,900,(214,206,184));out(s,'paper',.05,.22)
# icon
s,c=surf(256,256,(14,17,18));c.set_source_rgb(.10,.13,.13);c.rectangle(70,34,116,200);c.fill();g=cairo.LinearGradient(0,40,0,234);g.add_color_stop_rgb(0,1,.93,.75);g.add_color_stop_rgb(1,.85,.55,.2);c.set_source(g);c.move_to(128,42);c.line_to(178,42);c.line_to(178,234);c.line_to(128,234);c.fill();c.set_source_rgba(1,.8,.45,.25);c.move_to(128,234);c.line_to(178,234);c.line_to(236,256);c.line_to(60,256);c.fill();s.write_to_png(OUT+'../icons/icon.png')
