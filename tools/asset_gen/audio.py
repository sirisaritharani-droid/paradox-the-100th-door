"""Makes the sounds in assets/audio. Voices need kokoro-onnx and its model files (Apache 2.0).
Run:  python3 audio.py                 every sound and every voice line
      python3 audio.py sfx/latch eva_tide    only these (a sound path, or a voice line id)
Model folder (kokoro-v1.0.int8.onnx + voices-v1.0.bin): env KOKORO_DIR, default ~/kokoro-models.
Everything is still calculated, so one sound comes out identical to the same sound in a full run."""
import numpy as np, subprocess, os, sys, json
WANT=set(sys.argv[1:])   # empty = make everything
MODELS=os.environ.get('KOKORO_DIR',os.path.expanduser('~/kokoro-models'))
from scipy.signal import butter, sosfilt, fftconvolve
SR=32000; HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../../assets/audio/')
rng=np.random.default_rng(7)
T=lambda d: np.arange(int(d*SR))/SR
nz=lambda d: rng.normal(0,1,int(d*SR))
def bp(x,lo=None,hi=None,o=2):
    if lo and hi: s=butter(o,[lo,hi],'band',fs=SR,output='sos')
    elif lo: s=butter(o,lo,'high',fs=SR,output='sos')
    else: s=butter(o,hi,'low',fs=SR,output='sos')
    return sosfilt(s,x)
def env(d,a,k): t=T(d); return np.minimum(t/a,1)*np.exp(-k*t)
def mixat(L,*p):
    o=np.zeros(int(L*SR))
    for at,x in p: i=int(at*SR); n=min(len(x),len(o)-i); o[i:i+n]+=x[:n]
    return o
IR=nz(1.8)*np.exp(-3.6*T(1.8)); IR=bp(IR,150,4200); IR/=np.sqrt((IR**2).sum())
def verb(x,w=.25): return np.concatenate([x,np.zeros(int(1.2*SR))])+w*fftconvolve(x,IR)[:len(x)+int(1.2*SR)]
def save(path,x,peak=.8,fade=.01):
    if WANT and path not in WANT and path.split('/')[-1] not in WANT: return
    x=x/np.abs(x).max()*peak
    if fade: n=int(fade*SR); x[-n:]*=np.linspace(1,0,n); x[:32]*=np.linspace(0,1,32)
    # ffmpeg here has no libvorbis, so the Ogg Vorbis encoder is oggenc (brew install vorbis-tools)
    p=subprocess.Popen(['oggenc','-Q','-r','-B','16','-C','1','-R',str(SR),'-q','4','-o',OUT+path+'.ogg','-'],stdin=subprocess.PIPE)
    p.communicate((x*32767).astype('<i2').tobytes())
def loop(x,f=1.5):
    n=int(f*SR); r=np.sqrt(np.linspace(0,1,n)); y=x[n:].copy(); y[-n:]=y[-n:]*r[::-1]+x[:n]*r; return y
def tone(f,d,k=0): return np.sin(2*np.pi*f*T(d))*np.exp(-k*T(d))
def clang(fs,d,k): return sum(tone(f*rng.uniform(.99,1.01),d,k*(1+.3*i))/(1+i*.6) for i,f in enumerate(fs))
# one-shots
for i in range(4):
    save(f'sfx/step_{i}',mixat(.3,(0,bp(nz(.2),70,rng.uniform(380,600))*env(.2,.004,34)),(.035,bp(nz(.12),900,3200)*env(.12,.01,45)*.22)),.6)
save('sfx/latch',verb(mixat(.5,(0,bp(nz(.05),800,6000)*env(.05,.001,90)),(.09,clang([310,730,1180],.35,22)*.6)),.2))
t=T(1.7); cr=bp(np.sign(np.sin(2*np.pi*np.cumsum(62+26*np.sin(t*3.1)+14*np.sin(t*7.7))/SR))*(.4+.6*rng.random(len(t))),260,1700)*np.sin(np.pi*t/1.7)**.7
save('sfx/door_open',verb(mixat(2.2,(0,bp(nz(.06),600,5000)*env(.06,.001,70)*.8),(.12,cr*.5),(.1,bp(nz(1.8),40,180)*np.sin(np.pi*T(1.8)/1.8)*1.1),(1.75,clang([88,143,231],.4,10)*.8)),.35))
save('sfx/door_locked',verb(mixat(.5,(0,clang([190,420,900],.16,30)),(.13,clang([180,400,860],.2,26))),.2))
kn=bp(nz(.16),60,420)*env(.16,.002,30)+clang([96,170],.16,24)*.5
KNOCK=kn
save('sfx/knock',verb(mixat(2.1,(0,kn),(.55,kn*.95),(1.1,kn*1.1)),.5))
save('sfx/pickup',mixat(.3,(0,bp(nz(.06),1200,6000)*env(.06,.003,60)*.5),(.05,tone(620,.2,20)*.25),(.1,tone(930,.2,18)*.25)),.45)
save('sfx/paper',bp(nz(.45),1800,9000)*(.3+.7*rng.random(int(.45*SR)))*np.sin(np.pi*T(.45)/.45)**.5*np.abs(np.sin(T(.45)*22)),.35)
save('sfx/switch',mixat(.15,(0,bp(nz(.03),1500,8000)*env(.03,.001,120)),(.04,bp(nz(.03),900,5000)*env(.03,.001,120)*.6)),.5)
save('sfx/key',mixat(.08,(0,bp(nz(.04),1800,9000)*env(.04,.001,110)),(0,tone(170,.05,70)*.5)),.35)
save('sfx/beep',tone(1040,.09,6)+.2*tone(2080,.09,9),.3)
save('sfx/error',mixat(.5,(0,np.sign(tone(150,.16))*.5),(.22,np.sign(tone(124,.24))*.5)),.3)
save('sfx/success',verb(mixat(.8,(0,tone(523,.3,6)),(.12,tone(784,.4,5)),(.24,tone(1046,.5,5))),.25),.35)
d=3.4;t=T(d);f=18+92*np.minimum(t/2.2,1)**1.6
save('sfx/power_up',verb(sum(np.sin(2*np.pi*np.cumsum(f*h)/SR)/h for h in(1,2,3,5))*np.minimum(t/1.6,1)*np.exp(-np.maximum(t-2.4,0)*2.5)+mixat(d,(0,clang([120,260,540],.5,12)*2),(1.9,clang([70,118],.9,5)*1.6)),.3))
d=1.6;t=T(d);save('sfx/power_down',verb(np.sin(2*np.pi*np.cumsum(110*np.exp(-2.2*t))/SR)*np.exp(-1.3*t)+mixat(d,(0,clang([90,200,470],.5,11))),.4))
save('sfx/flicker',bp(nz(.35),1500,7000)*(np.sin(T(.35)*2*np.pi*50)>.55)*(rng.random(int(.35*SR))>.3),.25)
d=5;t=T(d);save('sfx/sting',verb((sum(np.sin(2*np.pi*f*t+np.sin(t*5.1+f)*.6) for f in(73.4,77.8,110,116.5,233))*np.minimum(t/.05,1)*np.exp(-.9*t)+bp(nz(d),40,120)*np.exp(-1.5*t)*2),.6),.75)
d=6;t=T(d);save('sfx/white_out',sum(np.sin(2*np.pi*f*t)*np.minimum(t/4.5,1)**2 for f in(196,293.7,440,587.3,880))+bp(nz(d),300,5000)*np.minimum(t/5,1)**3*.9,.6,.6)
# loops
d=24.;t=T(d);m=lambda p,s:(.6+.4*np.sin(2*np.pi*t/p+s))
dr=tone(49,d)*m(8,0)+.7*tone(73.5,d)*m(12,1)+.35*tone(98.2,d)*m(6,2)+.22*tone(116.5,d)*m(24,3)+bp(nz(d),40,160)*.5*m(12,4)+bp(nz(d),300,900)*.05*m(8,1)
save('ambient/drone',loop(dr,3),.55,0)
hum=sum(tone(100*h,6)/h**1.2 for h in(1,2,3,4,6))*.5+bp(nz(6),100,420)*.2; save('ambient/hum',loop(hum,1),.4,0)
fan=bp(nz(8),120,1400)*.5+bp(nz(8),60,200)*.8+.12*tone(233,8)+.08*tone(349,8); save('ambient/servers',loop(fan,1),.45,0)
h=bp(nz(6),1500,9000)*.5+bp(nz(6),60,200)*.3; h+=(rng.random(len(h))>.9996)*rng.normal(0,9,len(h)); save('ambient/tape',loop(h,1),.25,0)
# Door 006: the lamp, the cut-outs, the wall, and the music box
d=.6;t=T(d);save('sfx/lamp_slide',mixat(d,(0,bp(nz(d),120,1100)*np.sin(np.pi*t/d)**1.4*.6),(.5,bp(nz(.1),60,300)*env(.1,.002,40)*.7),(.5,tone(110,.1,40)*.4)),.5)
tick=lambda f:bp(nz(.06),700,3200)*env(.06,.001,80)*.7+tone(f,.06,70)*.5
save('sfx/cutout_turn',mixat(.22,(0,tick(310)),(.09,tick(260)*.8)),.5)
d=3.6;t=T(d);save('sfx/panel_slide',verb(mixat(d,(0,bp(nz(d),35,190)*np.sin(np.pi*t/d)**.6*1.2),(0,bp(nz(d),500,2600)*(.4+.6*rng.random(len(t)))*np.sin(np.pi*t/d)**1.2*.35),(3.1,clang([70,121,203],.5,9)*1.3)),.2),.45)
d=19.2;nt=0.6;t=T(d);mb=np.zeros(len(t))
melody=[(0,659),(1,784),(2,659),(3,523),(4,587),(5,0),(6,523),(7,440),(8,523),(9,587),(10,659),(11,0),(12,784),(13,659),(14,587),(15,523),(16,587),(17,0),(18,523),(19,0),(20,440),(22,523),(24,494),(26,440),(28,392)]
for k,f in melody:
    if f: mb+=mixat(d,(k*nt,sum(tone(f*m,1.4,3.2*m)*a for m,a in((1,1),(2.76,.28),(5.4,.1)))*.6))
mb=verb(mb[:len(t)],.5)[:len(t)]
save('ambient/nursery',loop(mb,1.5),.35,0)
# Door 007: the study door. Door 008: the house
save('sfx/knock_hit',verb(mixat(.4,(0,bp(nz(.14),70,520)*env(.14,.002,32)+clang([110,190,310],.14,28)*.45)),.35),.7)
d=.5;t=T(d);save('sfx/bolt',verb(mixat(d,(0,bp(nz(.04),900,6000)*env(.04,.001,90)),(.04,clang([210,540,1300],.25,26)*.9),(.2,clang([150,420],.2,30)*.6)),.2),.55)
d=.9;t=T(d);save('sfx/scribble',bp(nz(d),2500,8000)*(.3+.7*(np.sin(t*70)>0))*(np.sin(np.pi*t/d)**.8)*(.5+.5*np.abs(np.sin(t*9))),.3)
save('sfx/shoe_drop',mixat(.5,(0,bp(nz(.12),60,420)*env(.12,.003,26)*.9),(.14,bp(nz(.08),80,300)*env(.08,.003,34)*.4)),.5)
# Door 009: the party. Door 010: the dollhouse
nt=.4;T0=0;mb=np.zeros(int(11*SR))
tune=[(.75,392),(.25,392),(1,440),(1,392),(1,523),(2,494),(.75,392),(.25,392),(1,440),(1,392),(1,587),(2,523),(.75,392),(.25,392),(1,784),(1,659),(1,523),(1,494),(1,440),(.75,698),(.25,698),(1,659),(1,523),(1,587),(2,523)]
for l,f in tune:
    mb+=mixat(11,(T0*nt,sum(tone(f*m*(1-.004*T0/24),1.6,3.4*m)*a for m,a in((1,1),(2.76,.26),(5.4,.09)))*.6)); T0+=l
save('sfx/party_song',verb(mb,.5),.45)
d=1.6;t=T(d);save('sfx/candle_light',verb(mixat(d,(0,bp(nz(.5),900,5000)*np.sin(np.pi*T(.5)/.5)**1.5*.4),(.1,bp(nz(.05),2500,9000)*env(.05,.001,80)*.5),(.5,bp(nz(1.0),1500,6000)*(rng.random(int(SR))>.97)*.3)),.2),.4)
save('sfx/piece_lift',mixat(.2,(0,bp(nz(.05),500,3000)*env(.05,.002,60)*.6),(.02,tone(420,.1,40)*.3)),.4)
save('sfx/piece_set',mixat(.3,(0,bp(nz(.05),300,2500)*env(.05,.001,70)*.8),(0,tone(240,.12,40)*.6),(.11,bp(nz(.04),300,2500)*env(.04,.001,80)*.4),(.11,tone(310,.08,50)*.3)),.5)
d=4.5;t=T(d);save('sfx/glass_chime',verb(sum(tone(f,d,1.1+i*.3)*a for i,(f,a) in enumerate([(293.7,1),(440,.6),(587.3,.5),(880,.3),(1318,.12)]))*np.minimum(t/.4,1),.55),.5)
# Door 011: the reception on opening day
d=.9;t=T(d);save('sfx/turnstile',verb(mixat(d,*[(i*.07,bp(nz(.03),1200,6000)*env(.03,.001,110)*.5+tone(520,.03,90)*.3) for i in range(9)],(.66,clang([140,330,690],.25,24)*.9),(.66,bp(nz(.08),60,400)*env(.08,.002,40)*.7)),.2),.5)
save('sfx/badge_beep',mixat(.3,(0,tone(1320,.08,8)),(.1,tone(1760,.12,7))),.3)
d=20.;t=T(d);crowd=np.zeros(len(t))
for v in range(9):
    rate=rng.uniform(3.2,5.2); syl=(np.sin(2*np.pi*rate*t+rng.uniform(0,6))>.1)*(np.sin(2*np.pi*rng.uniform(.08,.2)*t+rng.uniform(0,6))>-.2)
    crowd+=bp(nz(d),rng.uniform(220,320),rng.uniform(700,1100))*bp(syl.astype(float),None,14)*rng.uniform(.5,1)
steps=sum(mixat(d,(at,bp(nz(.06),200,1800)*env(.06,.002,60)*.25)) for at in np.cumsum(rng.uniform(.45,.7,30)))
chime=mixat(d,(6.5,tone(659,2.4,1.6)*.35),(6.9,tone(523,2.8,1.4)*.35))
save('ambient/reception',loop(verb(crowd*.6+steps+chime,.45)[:len(t)],2),.4,0)
# Door 012: the cards
d=.35;t=T(d);save('sfx/card_flip',mixat(d,(0,bp(nz(.12),1500,7000)*np.sin(np.pi*T(.12)/.12)*.5),(.12,bp(nz(.05),600,4000)*env(.05,.001,90)*.8)),.4)
save('sfx/card_match',verb(mixat(.6,(0,tone(784,.3,9)*.5),(.09,tone(1046,.4,8)*.4)),.3),.3)
# Door 013: the office at night
step=lambda k:mixat(.25,(0,bp(nz(.25),50,300+60*k)*env(.25,.004,22)),(0,bp(nz(.08),600,2400)*env(.08,.003,50)*.15))
save('sfx/footsteps_stop',verb(mixat(4.4,*[(i*.72,step(i)*(.35+.16*i)) for i in range(5)],(3.6,bp(nz(.5),200,900)*env(.5,.05,6)*.25)),.4),.6)
d=8.;t=T(d);br=np.zeros(len(t))
for k in range(4):
    a0=.2+k*2.0; br+=mixat(d,(a0,bp(nz(.9),300,1600)*np.sin(np.pi*T(.9)/.9)**2*.8),(a0+1.0,bp(nz(1.1),200,1100)*np.sin(np.pi*T(1.1)/1.1)**2*.6))
save('sfx/breath_door',verb(br,.3)[:len(t)],.45)
d=2.2;t=T(d);cr=bp(np.sign(np.sin(2*np.pi*np.cumsum(40+30*np.sin(t*2.3)+18*np.sin(t*6.1))/SR))*(.3+.7*rng.random(len(t))),300,2200)*np.sin(np.pi*t/d)**.8
save('sfx/door_creak',verb(cr,.4),.45)
save('sfx/lamp_click',mixat(.2,(0,bp(nz(.02),1500,8000)*env(.02,.001,150)),(.03,tone(900,.03,120)*.4)),.45)
d=12.;t=T(d);tick=sum(mixat(d,(i*1.0,bp(nz(.03),1800,6000)*env(.03,.001,120)*(.5 if i%2 else .35))) for i in range(12))
save('ambient/office_night',loop(tick+sum(tone(60*h,d)/h**1.5 for h in(1,2,3))*.04+bp(nz(d),60,240)*.08,1),.3,0)
# Door 014: the marble board. Door 015: the orrery. Door 016: wet concrete
d=1.0;t=T(d);save('sfx/marble_roll',verb(bp(nz(d),500,3200)*(.45+.55*np.abs(np.sin(t*41)))*np.sin(np.pi*t/d)**.7*.5+bp(nz(d),70,380)*np.sin(np.pi*t/d)*.35,.2),.4)
save('sfx/marble_tap',mixat(.3,(0,clang([1900,3100,4700],.14,38)*.5),(0,bp(nz(.012),2000,9000)*env(.012,.0005,260)*.7)),.4)
save('sfx/marble_home',verb(mixat(1.0,(0,bp(nz(.06),300,2500)*env(.06,.001,70)*.7),(.05,clang([2200,3300],.12,36)*.4),(.2,tone(880,.6,6)*.3),(.32,tone(1320,.7,6)*.25)),.3),.45)
save('sfx/crank_turn',mixat(.8,*[(i*.11,bp(nz(.025),700,4200)*env(.025,.001,110)*.6+tone(280+18*i,.025,70)*.25) for i in range(6)],(0,bp(nz(.8),150,700)*np.sin(np.pi*T(.8)/.8)*.22)),.4)
save('sfx/ring_tick',mixat(.15,(0,clang([2400,3700],.1,55)*.5),(0,bp(nz(.012),2500,7000)*env(.012,.0005,260)*.4)),.3)
save('sfx/drawer_click',verb(mixat(.6,(0,bp(nz(.03),400,2500)*env(.03,.001,100)*.8),(0,tone(180,.12,36)*.5),(.14,bp(nz(.4),150,900)*env(.4,.02,8)*.3)),.15),.45)
d=1.3;t=T(d);save('sfx/plastic_flap',bp(nz(d),1500,8500)*(rng.random(len(t))>.955)*3*np.sin(np.pi*t/d)**.7+bp(nz(d),90,520)*(.5+.5*np.sin(t*17))*np.sin(np.pi*t/d)*.2,.4)
save('sfx/kneel',mixat(.7,(0,bp(nz(.25),200,1600)*np.sin(np.pi*T(.25)/.25)*.35),(.25,bp(nz(.07),60,400)*env(.07,.002,36)*.8),(.27,bp(nz(.05),600,3000)*env(.05,.001,60)*.2)),.45)
d=16.;t=T(d);wind=bp(nz(d),140,800)*(.5+.5*np.sin(2*np.pi*t/8))*.35;mixer=bp(nz(d),60,260)*(.6+.4*np.sin(2*np.pi*3.1*t))*.22
save('ambient/building_site',loop(verb(wind+mixer+mixat(d,(5.0,clang([220,610],.5,9)*.08),(11.5,clang([180,470],.5,9)*.06)),.3)[:len(t)],1.5),.3,0)
# Door 017: the quiet ward
save('sfx/monitor_beep',mixat(.4,(0,tone(1000,.2,9)*.8),(0,tone(2000,.2,11)*.12)),.3)
d=1.4;t=T(d);save('sfx/curtain_rail',verb(bp(nz(d),2500,9000)*(rng.random(len(t))>.94)*2.5*np.sin(np.pi*t/d)+bp(nz(d),150,900)*np.sin(np.pi*t/d)**2*.3,.2),.4)
save('sfx/coat_hang',mixat(.9,(0,bp(nz(.4),200,2000)*np.sin(np.pi*T(.4)/.4)*.4),(.4,bp(nz(.04),800,5000)*env(.04,.001,90)*.6),(.42,tone(420,.12,36)*.2)),.4)
d=12.;t=T(d);save('ambient/ward_night',loop(sum(tone(50*h,d)/h**1.5 for h in(1,2,3))*.06+bp(nz(d),60,320)*.05+mixat(d,(3.1,bp(nz(.3),400,1800)*np.sin(np.pi*T(.3)/.3)*.05),(8.4,bp(nz(.4),300,1400)*np.sin(np.pi*T(.4)/.4)*.04)),1),.3,0)
# Door 018: between stations
save('sfx/dial_step',mixat(.12,(0,bp(nz(.012),1800,7000)*env(.012,.0005,260)*.7),(0,tone(260,.05,60)*.3)),.35)
d=14.;t=T(d);hs=bp(nz(d),1500,9000)*(.6+.4*np.sin(2*np.pi*.37*t))+bp(nz(d),300,1200)*.15
save('ambient/radio_hiss',loop(hs[:len(t)],1.5),.4,0)
save('sfx/station_lock',verb(mixat(1.2,(0,tone(880,.25,10)*.4),(.08,tone(1320,.6,6)*.3),(.2,tone(1760,.7,6)*.2),(0,bp(nz(.4),2000,7000)*np.exp(-9*T(.4))*.15)),.3),.4)
save('sfx/knock_door',verb(mixat(.5,(0,bp(nz(.08),60,500)*env(.08,.002,26)*.9),(0,clang([95,170,260],.2,26)*.5)),.3),.7)
d=1.1;t=T(d);fl=bp(nz(d),800,6000)*(rng.random(len(t))>.985)*3+tone(100,d)*.05*(rng.random(len(t))>.5)
save('sfx/lamp_flicker',bp(fl,200,7000)*np.minimum(1,(1.1-t)*8),.4)
# Door 019: the last ordinary evening
d=14.;t=T(d);rn=bp(nz(d),1800,9000)*.5+bp(nz(d),300,900)*.25
rn=rn*(.8+.2*np.sin(2*np.pi*.23*t))
save('ambient/rain_window',loop(rn,1.5),.4,0)
d=14.;t=T(d);notes=[262,330,392,330,294,349,440,349];rd=np.zeros(len(t))
for i,f in enumerate(notes*2):
    a=int(i*.875*SR); seg=tone(f,.9,3)*.25+tone(f*2,.9,5)*.08
    n=min(len(seg),len(rd)-a)
    if n>0: rd[a:a+n]+=seg[:n]
rd=bp(rd,200,3500)+bp(nz(d),1000,5000)*.05
save('ambient/radio_low',loop(rd,1.5),.35,0)
save('sfx/chair_scrape',bp(nz(.55),300,2200)*np.sin(np.pi*T(.55)/.55)*(.6+.4*np.sin(2*np.pi*18*T(.55))),.4)
save('sfx/drip',verb(mixat(.8,(0,tone(1400,.08,60)*.5),(.01,tone(700,.15,35)*.4)),.35),.5)
# Door 020: security
save('sfx/plate_step',mixat(.3,(0,bp(nz(.1),60,420)*env(.1,.002,40)*.9),(0,clang([180,430],.12,45)*.35),(.05,bp(nz(.04),1500,6000)*env(.04,.001,120)*.25)),.5)
d=.6;t=T(d);ws=np.sin(2*np.pi*(260*t+120*t**2))*np.minimum(t/.05,1)*np.exp(-5*t)
save('sfx/camera_turn',mixat(.7,(0,bp(nz(d),400,1800)*env(d,.04,6)*.25),(0,ws*.25),(.34,bp(nz(.05),900,5000)*env(.05,.001,90)*.5)),.4)
d=.7;t=T(d);bz=np.sign(np.sin(2*np.pi*190*t))*.5+np.sin(2*np.pi*95*t)*.3
bz=bz*(np.sin(2*np.pi*9*t)>-.2)*np.minimum(t/.01,1)*np.minimum((d-t)/.05,1)
save('sfx/camera_alarm',bp(bz,120,2200),.35)
save('sfx/badge_deny',mixat(.7,(0,tone(220,.18,6)*.6),(.22,tone(165,.34,5)*.6),(0,bp(nz(.02),800,4000)*env(.02,.001,160)*.3)),.5)
d=2.2;t=T(d);sw=np.sin(2*np.pi*(300*t+260*t**2))*np.minimum(t/.2,1)*np.minimum((d-t)/.3,1)*.35
save('sfx/hand_scan',verb(mixat(d+.8,(0,sw),(1.9,tone(880,.5,6)*.4),(2.05,tone(1320,.6,6)*.3)),.2),.45)
d=3.0;pr=np.zeros(int(d*SR))
for i in range(int(d/.07)):
    a=int(i*.07*SR);seg=bp(nz(.025),1500,7000)*env(.025,.001,150)*(.5+.5*rng.random())
    n=min(len(seg),len(pr)-a)
    if n>0: pr[a:a+n]+=seg[:n]
pr+=bp(nz(d),150,600)*.04
save('sfx/printer',pr,.4)
d=2.6;t=T(d);hum=np.sin(2*np.pi*60*t)*.25+np.sin(2*np.pi*120*t)*.12+bp(nz(d),2000,9000)*.03
hum*=np.minimum(t/1.2,1)
save('sfx/monitors_on',mixat(d,(0,hum),(0,bp(nz(.18),50,300)*env(.18,.002,16)*1.2),(0,clang([90,180],.5,9)*.3)),.5)
d=14.;t=T(d);sh=(np.sin(2*np.pi*50*t)*.5+np.sin(2*np.pi*100*t+.7)*.25+np.sin(2*np.pi*150*t)*.08+bp(nz(d),400,1500)*.02)*(.85+.15*np.sin(2*np.pi*.17*t))
save('ambient/security_hum',loop(sh,1.5),.3,0)
# World 2: the ruins
d=16.;t=T(d);gust=(.55+.45*np.sin(2*np.pi*t/7+1)*np.sin(2*np.pi*t/11))
wd=bp(nz(d),180,900)*.5*gust+bp(nz(d),700,2600)*.12*gust**2+bp(nz(d),40,120)*.35+.05*tone(82.4,d)*(.6+.4*np.sin(2*np.pi*t/13))
save('ambient/ruin_wind',loop(wd,2),.4,0)
# Door 021: clay lifted from a niche, and a soft stone grind
save('sfx/clay_lift',verb(mixat(.5,(0,bp(nz(.14),500,2600)*env(.14,.005,30)),(.11,clang([410,660],.1,34)*.35),(.13,bp(nz(.05),200,900)*env(.05,.002,60)*.8)),.15),.45)
d=2.6;t=T(d);gr=bp(nz(d),60,520)*(.6+.4*np.abs(np.sin(t*13+np.sin(t*3.7)*2)))+bp(nz(d),700,2200)*.12*rng.random(len(t))
save('sfx/gate_grind',verb(gr*np.minimum(t/.25,1)*np.minimum((d-t)/.4,1)+mixat(d,(2.25,clang([72,110,170],.35,11)*1.6)),.3),.65)
# Door 022: a cold flame catching, the tuning fork, and the room's quiet bed
d=.9;t=T(d);save('sfx/lamp_whoomph',verb(mixat(d,(0,bp(nz(.5),90,700)*np.sin(np.pi*np.minimum(T(.5)/.5,1))**.6*np.exp(-2.5*T(.5))*1.4),(.04,bp(nz(.6),1800,6000)*env(.6,.08,7)*.25)),.2),.55)
d=3.2;t=T(d);save('sfx/fork_chime',verb((np.sin(2*np.pi*440*t)+.5*np.sin(2*np.pi*442.5*t)+.18*np.sin(2*np.pi*1320*t)*np.exp(-2*t))*np.minimum(t/.01,1)*np.exp(-1.1*t),.3),.45)
d=14.;t=T(d);bed=bp(nz(d),60,240)*.18+.05*tone(110,d)*(.6+.4*np.sin(2*np.pi*t/7))+.025*tone(165,d)*(.5+.5*np.sin(2*np.pi*t/11+2))
for at in (2.1,5.7,9.4,12.2): bed+=mixat(d,(at,bp(nz(.08),1500,5000)*env(.08,.002,60)*.12))
save('ambient/bed_lamps',loop(bed,1.5),.25,0)
# Door 023: heavy stone on stone, the boom of the sun-stone dropping out, and the room's quiet bed
d=.45;t=T(d);save('sfx/stone_slide',verb((bp(nz(d),70,600)+bp(nz(d),900,2600)*.14*rng.random(len(t)))*np.sin(np.pi*t/d)**.5+mixat(d,(.34,clang([95,150],.1,30)*.9)),.15),.6)
d=2.2;t=T(d);save('sfx/stone_boom',verb(mixat(d,(0,np.sin(2*np.pi*np.cumsum(70*np.exp(-1.5*T(1.6))+28)/SR)*np.exp(-2.6*T(1.6))*1.6),(0,bp(nz(.5),40,300)*env(.5,.003,9)*1.3),(.05,clang([58,97,143],1.2,3.5)*.6),(.45,bp(nz(.3),300,1800)*env(.3,.01,14)*.25)),.4),.85)
d=14.;t=T(d);bed=bp(nz(d),35,130)*.3*(.7+.3*np.sin(2*np.pi*t/9))+.04*tone(73.4,d)
for at in (3.4,8.8): bed+=mixat(d,(at,bp(nz(1.2),90,420)*np.sin(np.pi*T(1.2)/1.2)*.16))
save('ambient/bed_gate',loop(bed,1.5),.25,0)
# Door 024: stone grinding very quietly, a held breath, the flicker's thump, the soft sigh Calm scares uses, and the hall's bed
d=1.6;t=T(d);save('sfx/watcher_grind',bp(nz(d),120,900)*(.4+.6*np.abs(np.sin(t*19+np.sin(t*5)*3)))*np.sin(np.pi*t/d)**.8+bp(nz(d),1500,3500)*.06*rng.random(len(t))*np.sin(np.pi*t/d),.35)
d=2.0;t=T(d);save('sfx/held_breath',bp(nz(d),250,1100,3)*np.minimum(t/.9,1)**2*np.minimum((d-t)/.08,1),.3)
d=1.3;t=T(d);save('sfx/flicker_thump',verb(mixat(d,(0,bp(nz(.35),1500,7000)*(np.sin(T(.35)*2*np.pi*50)>.55)*.35),(.05,np.sin(2*np.pi*np.cumsum(58*np.exp(-2*T(.8))+22)/SR)*np.exp(-5*T(.8))*1.8),(.05,bp(nz(.3),30,160)*env(.3,.003,14))),.3),.8)
d=2.2;t=T(d);save('sfx/soft_sigh',verb(bp(nz(d),200,900)*np.sin(np.pi*t/d)**2,.3),.22)
d=14.;t=T(d);bed=bp(nz(d),40,160)*.22+.03*tone(58.3,d)*(.6+.4*np.sin(2*np.pi*t/11))+bp(nz(d),2500,6000)*.012*(.5+.5*np.sin(2*np.pi*t/5.3))
save('ambient/bed_watchers',loop(bed,1.5),.2,0)
# Door 025: paper taken up, a tiny splash, and rain on stone
d=.55;save('sfx/paper_crumple',bp(nz(d),1500,8000)*(rng.random(int(d*SR))>.75)*np.sin(np.pi*T(d)/d)**.4+bp(nz(d),600,2000)*.2*np.sin(np.pi*T(d)/d),.35)
d=.6;t=T(d);save('sfx/boat_splash',verb(mixat(d,(0,bp(nz(.2),900,6000)*env(.2,.004,20)),(.04,np.sin(2*np.pi*np.cumsum(500+900*T(.12)/.12)/SR)*env(.12,.003,30)*.5),(.17,np.sin(2*np.pi*np.cumsum(700+700*T(.08)/.08)/SR)*env(.08,.002,45)*.3)),.2),.4)
d=14.;t=T(d);rn=bp(nz(d),1200,7000)*.16+bp(nz(d),200,900)*.1
for k in range(520): rn+=mixat(d,(rng.random()*13.9,bp(nz(.02),2000,8000)*env(.02,.001,220)*rng.random()*.9))
save('ambient/rain_ruin',loop(rn,1.5),.35,0)
# Door 026: a stone click, paper tearing, a warm chord, and the hall's bed
d=.25;save('sfx/mural_click',verb(mixat(d,(0,bp(nz(.04),900,4500)*env(.04,.001,90)),(.012,clang([520,830,1210],.18,26)*.5)),.15),.5)
d=.5;t=T(d);save('sfx/paper_rip',mixat(d,(0,bp(nz(.34),1800,9000)*(rng.random(len(T(.34)))>.55)*np.sin(np.pi*T(.34)/.34)**.5),(.34,np.sin(2*np.pi*np.cumsum(90*np.exp(-6*T(.15))+40)/SR)*env(.15,.003,22)*1.2)),.4)
d=3.4;t=T(d);save('sfx/warm_chord',verb(sum((np.sin(2*np.pi*f*t)+.25*np.sin(4*np.pi*f*t)*np.exp(-2*t))*np.minimum(t/(.04+.06*i),1) for i,f in enumerate((196.,246.9,293.7,392.)))*np.exp(-.9*t),.35),.45)
d=14.;t=T(d);bed=bp(nz(d),70,300)*.18+.035*tone(98,d)*(.6+.4*np.sin(2*np.pi*t/9))+.018*tone(146.8,d)*(.5+.5*np.sin(2*np.pi*t/6+1))
save('ambient/bed_mural',loop(bed,1.5),.2,0)
# Door 027: a whisper, a step that is not the player's, a soft breath, a far door, and the gallery's bed
d=1.3;t=T(d);save('sfx/gallery_whisper',verb(bp(nz(d),1400,4200)*(.5+.5*np.sin(2*np.pi*7*t+3*np.sin(2*np.pi*2.3*t)))**2*np.sin(np.pi*t/d),.45),.3)
d=.3;save('sfx/dry_step',verb(mixat(d,(0,bp(nz(.07),700,3500)*env(.07,.002,55)),(0,bp(nz(.1),60,240)*env(.1,.003,40)*1.4)),.3),.45)
d=2.4;t=T(d);save('sfx/gallery_breath',bp(nz(d),300,1300,3)*(np.sin(np.pi*np.minimum(t/1.0,1))**2+.6*np.sin(np.pi*np.clip((t-1.25)/1.1,0,1))**2),.22)
d=1.6;save('sfx/far_door',verb(mixat(d,(0,bp(nz(.4),50,400)*env(.4,.004,11)),(.03,clang([88,131],.6,7)*.5)),.8),.5)
d=14.;t=T(d);bed=bp(nz(d),30,110)*.25+.02*tone(55,d)*(.6+.4*np.sin(2*np.pi*t/9))
save('ambient/bed_gallery',loop(bed,1.5),.18,0)
# Door 028: a slow oar in black water, a stone growl, a sigh, and the hall's bed
d=1.3;t=T(d);save('sfx/oar_water',verb(bp(nz(d),250,1800)*np.sin(np.pi*np.minimum(t/1.2,1))**2*(.7+.3*np.sin(2*np.pi*5*t))+mixat(d,(.05,bp(nz(.15),900,4000)*env(.15,.01,22)*.6),(.85,bp(nz(.2),700,3000)*env(.2,.02,18)*.4)),.2),.4)
d=1.4;t=T(d);save('sfx/stone_growl',verb((bp(nz(d),45,220)*1.6+np.sin(2*np.pi*np.cumsum(62-18*t/d)/SR)*.7)*(.5+.5*np.abs(np.sin(2*np.pi*13*t)))*np.sin(np.pi*t/d),.3),.55)
d=2.4;t=T(d);save('sfx/ferry_sigh',verb(bp(nz(d),250,1000,3)*np.sin(np.pi*t/d)**2+.12*(tone(196,d)+tone(293.7,d))*np.sin(np.pi*t/d)**2,.35),.3)
d=14.;t=T(d);bed=bp(nz(d),50,200)*.2+bp(nz(d),300,900)*.05*(.5+.5*np.sin(2*np.pi*t/6))+.02*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/13))
save('ambient/bed_ferry',loop(bed,1.5),.2,0)
# Door 029: cloth rustling as the view rises, and the square: a murmur and a far carousel (an original little waltz)
d=2.0;t=T(d);save('sfx/cloth_rise',bp(nz(d),700,5000)*(.35+.65*np.abs(np.sin(2*np.pi*3.3*t+2*np.sin(2*np.pi*1.1*t))))**2*np.sin(np.pi*t/d),.3)
d=14.4;t=T(d);bed=bp(nz(d),250,900)*.09*(.7+.3*np.sin(2*np.pi*t/4.7))+bp(nz(d),900,2200)*.022*(.5+.5*np.sin(2*np.pi*t/3.1+1))
tune=[523.3,659.3,784,698.5,659.3,587.3,587.3,698.5,880,784,698.5,659.3,523.3,659.3,784,880,784,659.3,698.5,587.3,493.9,523.3,0,0]
far=np.zeros(len(t))
for k,f in enumerate(tune):
    if f: far+=mixat(d,(k*.6,(tone(f,.9,4)+.3*tone(f*2,.9,6))*np.minimum(T(.9)/.012,1)))
for k in range(24): far+=mixat(d,(k*.6,tone((130.8,196,196)[k%3]*(1,1,1,1.122)[(k//6)%4],.5,7)*.5*np.minimum(T(.5)/.01,1)))
bed+=verb(bp(far,300,2400),.6)[:len(t)]*.035
save('ambient/bed_fair',loop(bed,1.2),.25,0)
# Door 030: a stone ball on slate, a ramp set down, a bowl's ring, and the room's bed
d=.45;t=T(d);save('sfx/ball_roll',bp(nz(d),120,1100)*(.55+.45*np.sin(2*np.pi*23*t))*np.minimum(t/.04,1)*np.minimum((d-t)/.12,1),.4)
d=.2;save('sfx/ramp_clack',verb(mixat(d,(0,bp(nz(.03),1200,5000)*env(.03,.001,120)),(.004,clang([730,1140],.12,35)*.6)),.12),.5)
d=3.0;t=T(d);save('sfx/bowl_ring',verb(clang([523,1311,2093],d,1.6)*np.minimum(t/.004,1),.25),.5)
d=14.;t=T(d);bed=bp(nz(d),60,250)*.18+.02*tone(123.5,d)*(.6+.4*np.sin(2*np.pi*t/8))
save('ambient/bed_rolling',loop(bed,1.5),.2,0)
# Door 031: marble sliding on marble, a low tone rising in the ears, the breath out, and the hall's bed
d=1.6;t=T(d);save('sfx/marble_slide',verb(bp(nz(d),90,700)*(.7+.3*np.sin(2*np.pi*31*t))*np.sin(np.pi*t/d)**.6,.2),.45)
d=9.0;t=T(d);save('sfx/pressure_rise',np.sin(2*np.pi*np.cumsum(42+38*(t/d)**1.5)/SR)*np.minimum(t/5,1)*np.minimum((d-t)/1.5,1)+.3*bp(nz(d),40,110)*np.minimum(t/6,1)*np.minimum((d-t)/1.5,1),.5)
d=3.2;t=T(d);save('sfx/long_breath',verb(bp(nz(d),300,1400,3)*np.minimum(t/.5,1)*np.exp(-1.1*t),.3),.45)
d=14.;t=T(d);bed=bp(nz(d),45,160)*.15+.018*tone(65.4,d)*(.6+.4*np.sin(2*np.pi*t/9))
save('ambient/bed_narrow',loop(bed,1.5),.2,0)
# Door 032: the seesaw creaking over, a stone landing, a small bell, and the hall's bed
d=.8;t=T(d);save('sfx/seesaw_creak',verb(bp(np.sign(np.sin(2*np.pi*np.cumsum(54+30*np.sin(t*7)+9*np.sin(t*19))/SR))*(.4+.6*rng.random(len(t))),200,1400)*np.sin(np.pi*t/d)**.7,.2),.4)
d=.4;save('sfx/stone_thump',verb(mixat(d,(0,bp(nz(.12),50,260)*env(.12,.002,34)),(0,clang([74,139],.2,22)*.5)),.2),.6)
d=2.2;t=T(d);save('sfx/small_bell',verb(clang([1568,3136,4186],d,2.4)*np.minimum(t/.003,1),.25),.45)
d=14.;t=T(d);bed=bp(nz(d),55,220)*.16+.018*tone(98,d)*(.6+.4*np.sin(2*np.pi*t/7))
save('ambient/bed_seesaw',loop(bed,1.5),.2,0)
# Door 033: night insects, a soft chime for each lamp that turns, the vase's ring
d=1.6;t=T(d);save('sfx/flower_chime',verb((tone(880,d,3)+.5*tone(1318.5,d,3.5))*np.minimum(t/.01,1),.3),.4)
d=2.6;t=T(d);save('sfx/vase_ring',verb(clang([392,987,1568],d,1.8)*np.minimum(t/.006,1),.25),.5)
d=14.;t=T(d);bed=bp(nz(d),60,200)*.1
for f,rate,off in((4100,5.3,0),(4650,3.9,.4),(3600,2.7,.8)): bed+=.012*tone(f,d)*(np.sin(2*np.pi*rate*t+off)>.4)*np.clip(np.sin(2*np.pi*t/(d/int(3+off*5))+off*9),0,1)
save('ambient/bed_garden',loop(bed,1.5),.2,0)
# Door 034: a crayon scratching on stone, one long bright note, and the hall's bed
d=.55;t=T(d);save('sfx/crayon_scratch',bp(nz(d),900,3800)*(.45+.55*rng.random(len(t)))*(.6+.4*np.sin(2*np.pi*34*t))*np.minimum(t/.03,1)*np.minimum((d-t)/.1,1),.35)
d=4.5;t=T(d);save('sfx/long_note',verb((tone(784,d)+.45*tone(1176,d)+.25*tone(1568,d))*np.minimum(t/.08,1)*np.exp(-.55*t),.35),.4)
d=14.;t=T(d);bed=bp(nz(d),50,190)*.15+.016*tone(110,d)*(.6+.4*np.sin(2*np.pi*t/10))
save('ambient/bed_oneline',loop(bed,1.5),.2,0)
# Door 035: a ring lifted, a hollow ring-down on the pole, a chime, and the tall room's bed
d=.18;save('sfx/ring_clack',verb(mixat(d,(0,bp(nz(.025),1500,6000)*env(.025,.001,150)),(.003,clang([640,1010],.14,32)*.5)),.1),.45)
d=.7;t=T(d);save('sfx/ring_down',verb(clang([262,414,690],d,7)*np.minimum(t/.003,1)+mixat(d,(.09,clang([270,430],.2,20)*.4),(.16,clang([268,426],.15,26)*.2)),.18),.5)
d=1.4;t=T(d);save('sfx/ring_chime',verb((tone(659.3,d,3.5)+.4*tone(1318.5,d,5))*np.minimum(t/.008,1),.3),.4)
d=14.;t=T(d);bed=bp(nz(d),55,210)*.14+.017*tone(92.5,d)*(.6+.4*np.sin(2*np.pi*t/11))
save('ambient/bed_rings',loop(bed,1.5),.2,0)
# Door 036: wax drawn across stone, big crayons rolling against each other, and the room's bed
d=.5;t=T(d);save('sfx/wax_stroke',bp(nz(d),400,2400)*(.5+.5*rng.random(len(t)))*np.sin(np.pi*t/d),.3)
d=1.3;save('sfx/crayon_roll',verb(mixat(d,*[(.09*i+.05*rng.random(),(bp(nz(.1),300,1800)*env(.1,.002,45)+clang([rng.uniform(180,320)],.1,40)*.4)*(1-i/14)) for i in range(11)]),.2),.45)
d=14.;t=T(d);bed=bp(nz(d),55,230)*.14+.016*tone(130.8,d)*(.6+.4*np.sin(2*np.pi*t/9))
save('ambient/bed_crayons',loop(bed,1.5),.2,0)
# Door 037: small wet feet running off, the bridge groaning, and the empty halls
d=1.2;save('sfx/wet_steps',verb(mixat(d,*[(.23*i,(bp(nz(.09),250,2200)*env(.09,.003,55))*(1-.14*i)) for i in range(4)]),.5),.35)
d=3.0;t=T(d);save('sfx/bridge_groan',verb(bp(np.sign(np.sin(2*np.pi*np.cumsum(31+9*np.sin(t*2.3)+5*np.sin(t*9))/SR))*(.4+.6*rng.random(len(t))),60,500)*np.sin(np.pi*t/d)**1.5,.4),.45)
d=14.;t=T(d);bed=bp(nz(d),45,150)*.16+bp(nz(d),400,900)*.018*(.5+.5*np.sin(2*np.pi*t/7))
save('ambient/bed_calling',loop(bed,1.5),.2,0)
# Door 038: a pencil touching paper, a knuckle on stone, a ring for each difference, and the hall's bed
d=.22;t=T(d);save('sfx/pencil_tap',bp(nz(d),1500,6000)*(.5+.5*np.sin(2*np.pi*40*t))*np.sin(np.pi*t/d),.3)
d=.2;save('sfx/stone_tap',verb(mixat(d,(0,bp(nz(.03),600,3000)*env(.03,.001,130)),(0,clang([410,680],.12,40)*.4)),.15),.45)
d=2.0;t=T(d);save('sfx/difference_ring',verb(clang([880,1760,2640],d,2.2)*np.minimum(t/.004,1),.25),.4)
d=14.;t=T(d);bed=bp(nz(d),55,200)*.13+.016*tone(146.8,d)*(.6+.4*np.sin(2*np.pi*t/8))
save('ambient/bed_walls',loop(bed,1.5),.2,0)
# Door 039: paper lifting, a pin going in, and the hall's bed
d=.7;t=T(d);save('sfx/paper_flutter',bp(nz(d),900,7000)*(.4+.6*np.abs(np.sin(2*np.pi*9*t)))*np.sin(np.pi*t/d)**2,.35)
d=.25;save('sfx/pin_press',verb(mixat(d,(0,bp(nz(.012),2500,8000)*env(.012,.001,300)),(.02,clang([300,520],.1,60)*.5)),.12),.45)
d=14.;t=T(d);bed=bp(nz(d),120,500)*.07*(.6+.4*np.sin(2*np.pi*t/7))+.015*tone(110,d)
save('ambient/bed_pinned',loop(bed,1.5),.2,0)
# Door 040: the Guardian's lamp drawing breath, his stone moving, and the hall's deep bed
d=2.6;t=T(d);save('sfx/lamp_flame',verb(bp(nz(d),150,1800)*np.sin(np.pi*t/d)**2*(.8+.2*np.sin(2*np.pi*11*t))+tone(98,d)*.25*np.sin(np.pi*t/d),.3)[:len(t)],.5)
d=2.4;t=T(d);save('sfx/guardian_move',verb(bp(nz(d),35,240)*(.7+.3*np.sin(2*np.pi*7*t))*np.sin(np.pi*t/d),.35)[:len(t)],.7)
d=14.;t=T(d);bed=bp(nz(d),40,140)*.16+.02*tone(73.4,d)*(.65+.35*np.sin(2*np.pi*t/9))+.008*tone(220,d)*(.5+.5*np.sin(2*np.pi*t/6))
save('ambient/bed_guardian',loop(bed,1.5),.24,0)
# Door 040: a mirror dragged along its groove, and a crystal answering the light
d=.8;t=T(d);save('sfx/mirror_slide',verb(mixat(d,(0,bp(nz(.75),90,900)*np.sin(np.pi*T(.75)/.75)*(.7+.3*np.sin(2*np.pi*23*T(.75)))),(.72,clang([170,290],.08,50)*.3)),.2)[:len(t)],.55)
d=2.4;t=T(d);save('sfx/crystal_chord',verb((clang([523.25,659.25,783.99],d,1.6)+clang([1046.5],d,2.4)*.4)*np.minimum(t/.02,1),.35),.4)
# Door 040: a great sheet of paper turning, and a long soft breath let out
d=1.1;t=T(d);save('sfx/paper_turn',verb(bp(nz(d),500,6000)*np.sin(np.pi*t/d)**2*(.55+.45*np.sin(2*np.pi*6*t*(1+t))),.25)[:len(t)],.4)
d=3.4;t=T(d);save('sfx/long_exhale',verb(bp(nz(d),180,1400)*np.minimum(t/.5,1)*np.exp(-t*.9)*np.minimum((d-t)/.4,1),.3)[:len(t)],.4)
# World 3: the digital prison. A low server hum, a soft fan, and now and then a small dry tick
d=14.;t=T(d);ph=sum(tone(55*h,d)/h**1.6 for h in(1,2,3,4))*.22*(.85+.15*np.sin(2*np.pi*t/7))+bp(nz(d),200,900)*.07
ph+=mixat(d,(2.3,bp(nz(.02),2000,6000)*env(.02,.001,200)*.12),(6.9,bp(nz(.02),2500,7000)*env(.02,.001,220)*.09),(11.2,tone(880,.12,30)*.03))
save('ambient/prison_hum',loop(ph,1.5),.3,0)
# World 3, the cells: a steel door sliding into the floor
d=1.7;t=T(d);save('sfx/cell_open',verb(mixat(d,(0,bp(nz(1.5),120,1500)*np.sin(np.pi*T(1.5)/1.5)*(.7+.3*np.sin(2*np.pi*31*T(1.5)))),(.02,clang([190,310],.12,30)*.35),(1.45,clang([95,160],.2,18)*.6)),.2)[:len(t)],.5)
# Door 041: one big button, a machine waking, and its three notes. The bed is a sleeping machine
save('sfx/button_clunk',verb(mixat(.4,(0,bp(nz(.05),300,2500)*env(.05,.001,90)),(.005,tone(96,.3,18)*.9),(.13,bp(nz(.04),500,3000)*env(.04,.001,110)*.5)),.1),.6)
d=2.6;t=T(d);save('sfx/hum_rise',verb(sum(np.sin(2*np.pi*np.cumsum(f*(40+t*55))/SR)/h for h,f in ((1,1),(2,2),(3,3)))*np.minimum(t/1.8,1)*np.minimum((d-t)/.4,1)+bp(nz(d),800,4000)*.05*t/d,.2)[:len(t)],.4)
save('sfx/startup_chime',verb(mixat(1.8,(0,tone(392,1.4,3)),(.16,tone(587.3,1.4,3)),(.34,tone(784,1.4,2.6))),.3),.45)
d=12.;t=T(d);bed=bp(nz(d),60,200)*.14+.02*tone(110,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,(4.2,bp(nz(.02),2000,5000)*env(.02,.001,200)*.06))
save('ambient/bed_switch',loop(bed,1.5),.2,0)
# Door 042: a footstep that ticks and comes back as its own echo, two notes held together, and a bed of slow paired tones
save('sfx/step_tick',verb(mixat(.5,(0,bp(nz(.04),900,4000)*env(.04,.001,120)),(0,tone(520,.12,45)*.5),(.17,bp(nz(.04),600,2500)*env(.04,.001,130)*.45),(.17,tone(390,.12,45)*.25)),.15),.45)
save('sfx/twin_chord',verb(mixat(2.0,(0,tone(440,1.8,2.2)+tone(659.3,1.8,2.2)),(.0,tone(880,1.0,4)*.25)),.3),.45)
d=12.;t=T(d);bed=bp(nz(d),60,220)*.12+.018*(tone(98,d)+tone(98.6,d))*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_copycat',loop(bed,1.5),.2,0)
# Door 043: a screen ticking on, a step behind you, a screen going out, and a bed of thin static
save('sfx/screen_tick',mixat(.35,(0,bp(nz(.015),2000,7000)*env(.015,.001,250)),(.012,tone(1180,.2,28)*.25),(.012,bp(nz(.3),3000,8000)*env(.3,.01,16)*.12)),.3)
save('sfx/feed_step',verb(bp(nz(.22),60,320)*env(.22,.006,30),.3),.4)
d=.9;t=T(d);save('sfx/screen_off',verb(np.sin(2*np.pi*np.cumsum(900*np.exp(-5*t)+40)/SR)*np.exp(-3*t)+mixat(d,(0,bp(nz(.03),800,4000)*env(.03,.001,120))),.25),.4)
d=12.;t=T(d);bed=bp(nz(d),2500,6000)*.018*(.6+.4*np.sin(2*np.pi*t/4))+bp(nz(d),45,130)*.13+.012*tone(61.7,d)
save('ambient/bed_feed',loop(bed,1.5),.2,0)
# Door 044: a wooden hop, a drop into a tin bin, and a bed like a quiet playroom
save('sfx/toy_hop',mixat(.3,(0,bp(nz(.04),700,3500)*env(.04,.001,120)),(0,tone(330,.12,40)*.6),(.12,bp(nz(.05),500,2500)*env(.05,.001,90)*.7),(.12,tone(250,.14,35)*.5)),.5)
save('sfx/bin_drop',verb(mixat(.7,(0,clang([410,980,1630,2250],.5,11)),(0,bp(nz(.05),1000,6000)*env(.05,.001,90)*.5),(.14,clang([430,1010],.2,22)*.35)),.2),.45)
d=12.;t=T(d);bed=bp(nz(d),80,260)*.12+.012*tone(130.8,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,(3.1,tone(523,.8,5)*.02),(8.4,tone(440,.8,5)*.018))
save('ambient/bed_tidy',loop(bed,1.5),.2,0)
# Door 045: something coming back, a tape button, a child humming (made here, not a voice), and the lift waking
d=1.4;t=T(d);save('sfx/restore_shimmer',verb(sum(np.sin(2*np.pi*f*t)*np.clip((t-i*.12)/.2,0,1) for i,f in enumerate((523,659,784,1046)))*np.sin(np.pi*t/d)+bp(nz(d),3000,8000)*.3*t/d*np.sin(np.pi*t/d),.35),.4)
save('sfx/tape_button',mixat(.25,(0,bp(nz(.03),900,5000)*env(.03,.001,120)),(.005,tone(140,.1,40)*.7),(.09,bp(nz(.02),1500,6000)*env(.02,.001,160)*.5)),.5)
def hum(f,d):
    t=T(d); ph=2*np.pi*np.cumsum(f*(1+.012*np.sin(2*np.pi*5.5*t)*np.minimum(t/.3,1)))/SR
    x=sum(np.sin(ph*h)*a for h,a in ((1,1),(2,.35),(3,.12),(4,.05)))
    return bp(x,200,1800)*np.minimum(t/.09,1)*np.minimum((d-t)/.16,1)
notes=[(392,.6),(440,.6),(392,.6),(330,1.0),(349,.6),(392,.6),(330,.6),(262,1.4)]; at=0; parts=[]
for f,n in notes: parts.append((at,hum(f*1.12,n))); at+=n*.93
save('sfx/child_hum',verb(mixat(at+.8,*parts),.55),.45)
d=1.8;t=T(d);save('sfx/lift_start',verb(np.sin(2*np.pi*np.cumsum(40+50*np.minimum(t/1.4,1))/SR)*np.minimum(t/.6,1)*np.minimum((d-t)/.4,1)+mixat(d,(0,clang([130,260],.4,9)*.6)),.3),.5)
d=5.2;t=T(d);ride=(np.sin(2*np.pi*72*t)*.6+np.sin(2*np.pi*108*t)*.25+bp(nz(d),60,500)*.5*(.8+.2*np.sin(2*np.pi*7*t)))*np.minimum(t/.7,1)*np.minimum((d-t)/.7,1)
save('sfx/lift_ride',verb(ride+mixat(d,(4.6,clang([150,310],.4,10)*.8)),.15),.5)
d=12.;t=T(d);bed=bp(nz(d),70,220)*.11+bp(nz(d),2000,7000)*.01+.012*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_recorder',loop(bed,1.5),.2,0)
# Door 046: paint poured, a ripple running across a floor, a clean chime, and a bed of slow drips
d=.9;t=T(d);save('sfx/paint_pour',bp(nz(d),300,2200)*(.5+.5*np.abs(np.sin(2*np.pi*(7*t+6*t*t))))*np.sin(np.pi*t/d)**1.2+np.sin(2*np.pi*np.cumsum(260+340*t+40*np.sin(2*np.pi*13*t))/SR)*.25*np.sin(np.pi*t/d),.45)
drop=lambda f:np.sin(2*np.pi*np.cumsum(f*(1+2.5*T(.09)))/SR)*env(.09,.004,40)
save('sfx/paint_ripple',verb(mixat(.9,*[(.07*i,drop(f)*(1-i*.09)) for i,f in enumerate((420,500,470,590,560,690,660,780))]),.25),.35)
save('sfx/paint_chime',verb(mixat(1.6,(0,tone(659.3,1.3,3)),(.1,tone(987.8,1.3,3)),(.2,tone(1318.5,1.2,3.5)*.6)),.3),.45)
d=12.;t=T(d);bed=bp(nz(d),70,240)*.11+.012*tone(123.5,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,(1.7,drop(700)*.1),(5.9,drop(520)*.08),(9.6,drop(860)*.06))
save('ambient/bed_paint',loop(bed,1.5),.2,0)
# Door 047: a soft camera shutter, and a bed with a slow clockwork tick
save('sfx/shutter',mixat(.25,(0,bp(nz(.025),1200,6000)*env(.025,.001,150)),(.07,bp(nz(.03),700,3500)*env(.03,.001,110)*.7),(.07,tone(180,.08,60)*.3)),.4)
d=12.;t=T(d);bed=bp(nz(d),70,220)*.11+.012*tone(98.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(k*1.5+.4,bp(nz(.015),1500,4000)*env(.015,.001,250)*.05) for k in range(7)])
save('ambient/bed_frames',loop(bed,1.5),.2,0)
# Door 048: a doll set down, a lamp clicking, a soft all-clear, and a bed like a night light
save('sfx/doll_set',mixat(.25,(0,bp(nz(.05),200,1800)*env(.05,.002,80)),(.0,tone(150,.18,35)*.7)),.5)
save('sfx/lamp_click',mixat(.12,(0,bp(nz(.012),2000,8000)*env(.012,.001,300)),(.01,tone(2100,.08,70)*.3)),.35)
save('sfx/all_clear',verb(mixat(2.0,(0,tone(392,1.7,2.4)),(.18,tone(493.9,1.6,2.4)),(.36,tone(587.3,1.5,2.4))),.35),.4)
d=12.;t=T(d);bed=bp(nz(d),60,180)*.11+.012*tone(82.4,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_watch',loop(bed,1.5),.2,0)
# Door 049: a dry click as floor goes, something hollow falling a long way, and a bed of empty air
save('sfx/delete_click',mixat(.09,(0,bp(nz(.012),1500,7000)*env(.012,.001,350)),(.004,tone(430,.05,120)*.4)),.4)
save('sfx/hollow_drop',verb(mixat(1.4,(0,np.sin(2*np.pi*np.cumsum(180*np.exp(-2.5*T(.9))+40)/SR)*env(.9,.01,4)),(.7,bp(nz(.2),60,250)*env(.2,.005,25)*.5)),.6),.4)
d=12.;t=T(d);bed=bp(nz(d),40,110)*.11+.012*tone(55.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+bp(nz(d),600,1400)*.008
save('ambient/bed_delete',loop(bed,1.5),.2,0)
# Door 050: a screen click, a soft wrong buzz, and a bed like an old projector left running
save('sfx/screen_click',mixat(.15,(0,bp(nz(.02),900,5000)*env(.02,.001,180)),(.003,tone(720,.1,45)*.4)),.4)
d=.4;t=T(d);save('sfx/soft_wrong',bp(np.sign(np.sin(2*np.pi*95*t)),60,900)*np.minimum(t/.03,1)*np.minimum((d-t)/.12,1),.22)
d=12.;t=T(d);bed=bp(nz(d),90,320)*.11+.012*tone(103.8,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(k*.25,bp(nz(.01),1500,5000)*env(.01,.001,300)*.015) for k in range(46)])
save('ambient/bed_fake',loop(bed,1.5),.2,0)
# Door 051: copies whispering away, and a bed with a printer running somewhere far off
d=1.8;t=T(d);save('sfx/copies_fade',verb(bp(nz(d),1800,6500)*np.exp(-1.6*t)*(.55+.45*np.sin(2*np.pi*(14-5*t)*t))*np.minimum(t/.06,1),.3),.3)
d=12.;t=T(d);bed=bp(nz(d),80,260)*.11+.012*tone(92.5,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(a+k*.11,bp(nz(.07),2000,5500)*env(.07,.02,40)*.03) for a in (1.0,7.3) for k in range(12)])
save('ambient/bed_print',loop(bed,1.5),.2,0)
# Door 052: a copy blip, a wooden block clack, the bridge settling, and a soft bed
save('sfx/turn_click',mixat(.12,(0,bp(nz(.012),900,5000)*env(.012,.001,260)),(.03,tone(520,.06,70)*.5)),.35)
save('sfx/copy_blip',mixat(.16,(0,tone(660,.07,30)*np.minimum(T(.07)/.005,1)),(.07,tone(990,.08,35)*np.minimum(T(.08)/.005,1))),.28)
save('sfx/block_clack',mixat(.18,(0,bp(nz(.02),600,4000)*env(.02,.001,200)),(0,tone(420,.12,48)*.7),(0,tone(910,.06,90)*.3)),.45)
save('sfx/bridge_settle',verb(mixat(1.6,(0,bp(nz(.9),80,400)*env(.9,.3,4)),(.85,tone(140,.4,14)),(.86,bp(nz(.05),500,3000)*env(.05,.001,90)*.5),(1.05,tone(320,.15,35)*.4)),.2),.6)
d=12.;t=T(d);bed=bp(nz(d),80,240)*.11+.012*tone(110.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_paste',loop(bed,1.5),.2,0)
# Door 053: a chair creak, a clock that skips, and a bed with an unsteady tick
save('sfx/chair_creak',mixat(.6,(0,bp(np.sign(np.sin(2*np.pi*np.cumsum(38+22*T(.5)+6*np.sin(31*T(.5)))/SR)),200,1800)*np.sin(np.pi*T(.5)/.5)**2)),.3)
save('sfx/clock_skip',mixat(.7,*[(a,bp(nz(.014),1500,5000)*env(.014,.001,260)) for a in (0,.09,.13,.42)]),.35)
d=12.;t=T(d);bed=bp(nz(d),60,190)*.11+.012*tone(77.8,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(a,bp(nz(.012),1400,4200)*env(.012,.001,280)*.05) for a in (.3,1.3,2.3,2.55,4.4,5.4,5.62,8.1,9.1,10.1,10.3,11.4)])
save('ambient/bed_wrong',loop(bed,1.5),.2,0)
# Door 054: beads rattling, a chime when they are all in place, and a soft bed
save('sfx/bead_rattle',mixat(.3,*[(a,bp(nz(.012),1800,6500)*env(.012,.001,280)*rng.uniform(.5,1)) for a in (0,.025,.04,.075,.1,.15,.19)]),.3)
save('sfx/settled_chime',verb(mixat(1.4,(0,tone(587,1.0,4)*np.minimum(T(1.0)/.01,1)),(.12,tone(740,1.0,4)*.8),(.24,tone(880,1.0,4)*.7)),.2),.4)
d=12.;t=T(d);bed=bp(nz(d),80,230)*.11+.012*tone(123.5,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_beads',loop(bed,1.5),.2,0)
# Door 055: a small giggle, a lock coming open, and a bed like a quiet study
def _hee(f,d=.11): t=T(d); return (np.sin(2*np.pi*np.cumsum(f*(1+.25*t/d))/SR)+.35*np.sin(4*np.pi*np.cumsum(f*(1+.25*t/d))/SR)+.25*bp(nz(d),2500,6000))*np.sin(np.pi*t/d)**2
save('sfx/child_giggle',verb(mixat(.9,(0,_hee(780)),(.14,_hee(860)*.9),(.27,_hee(820)*.8),(.41,_hee(940,.16)*.7)),.3),.3)
save('sfx/lock_click',mixat(.3,(0,bp(nz(.02),900,5000)*env(.02,.001,170)),(.08,clang([620,1470,2300],.18,40)*.6)),.45)
d=12.;t=T(d);bed=bp(nz(d),60,200)*.11+.012*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_boss',loop(bed,1.5),.2,0)
# Door 056: a box sliding, a lid, a small happy squeak, and a soft bed
d=.7;t=T(d);save('sfx/box_slide',bp(nz(d),250,1600)*np.sin(np.pi*t/d)**1.5*(.8+.2*np.sin(2*np.pi*23*t)),.22)
save('sfx/box_lid',mixat(.2,(0,bp(nz(.025),500,3000)*env(.025,.001,150)),(0,tone(260,.12,45)*.6),(.05,bp(nz(.02),900,4000)*env(.02,.001,190)*.4)),.35)
d=.35;t=T(d);save('sfx/toy_squeak',np.sin(2*np.pi*np.cumsum(1100+700*np.sin(np.pi*t/d))/SR)*np.sin(np.pi*t/d)**2,.25)
d=12.;t=T(d);bed=bp(nz(d),80,250)*.11+.012*tone(130.8,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_rabbit',loop(bed,1.5),.2,0)
# Door 057: a steel shutter (and a soft one for calm scares), a motor, a held tone, and a low bed
save('sfx/steel_slam',verb(mixat(.6,(0,bp(nz(.06),200,3500)*env(.06,.001,70)),(0,clang([140,233,371,620],.5,11)*.7),(0,tone(62,.3,14))),.3),.6)
save('sfx/slam_soft',verb(mixat(.5,(0,bp(nz(.12),100,700)*env(.12,.02,30)),(0,tone(90,.3,16)*.6)),.3),.25)
d=1.6;t=T(d);save('sfx/motor_whine',(np.sin(2*np.pi*np.cumsum(180+140*np.minimum(t/.5,1))/SR)*.6+bp(nz(d),400,1500)*.3)*np.minimum(t/.2,1)*np.minimum((d-t)/.4,1),.22)
d=2.8;t=T(d);save('sfx/held_tone',(tone(311,d)+.5*tone(466.5,d))*np.minimum(t/.6,1)*np.minimum((d-t)/.9,1),.14)
d=12.;t=T(d);bed=bp(nz(d),40,150)*.11+.012*tone(61.7,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_lockdown',loop(bed,1.5),.2,0)
# Door 058: a heavy wooden block tipping over, and falling a long way
save('sfx/wood_thump',mixat(.22,(0,tone(96,.18,26)*.9),(0,tone(233,.1,45)*.35),(0,bp(nz(.035),200,1400)*env(.035,.001,120))),.5)
d=1.3;t=T(d);save('sfx/long_drop',mixat(1.8,(0,np.sin(2*np.pi*np.cumsum(520-330*t/d)/SR)*np.sin(np.pi*t/d)**1.5*.25),(1.35,tone(58,.4,11)*.8),(1.35,bp(nz(.06),100,600)*env(.06,.001,60)*.5)),.35)
d=12.;t=T(d);bed=bp(nz(d),60,210)*.11+.012*tone(98,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_block',loop(bed,1.5),.2,0)
# Door 059: a very quiet hum in an emptied store
d=12.;t=T(d);save('ambient/bed_file',loop(bp(nz(d),40,120)*.05+.014*tone(65.4,d)*(.7+.3*np.sin(2*np.pi*t/12)),1.5),.12,0)
# Door 060: a tile falling away, his soft step, a lock letting go, one key, a long low power-down
save('sfx/tile_drop',mixat(.9,(0,bp(nz(.03),600,4000)*env(.03,.001,130)*.7),(.01,np.sin(2*np.pi*np.cumsum(300-190*T(.5)/.5)/SR)*env(.5,.01,7)*.5),(.55,tone(72,.3,15)*.5)),.45)
save('sfx/soft_step',mixat(.2,(0,tone(130,.12,40)*.7),(0,bp(nz(.05),200,900)*env(.05,.004,70)*.6)),.4)
save('sfx/lock_release',mixat(.5,(0,bp(nz(.02),1200,6000)*env(.02,.001,180)),(.09,tone(180,.25,18)*.7),(.09,tone(540,.3,14)*.25)),.45)
save('sfx/key_type',mixat(.09,(0,bp(nz(.018),1500,7000)*env(.018,.001,220)),(0,tone(420,.06,90)*.4)),.4)
d=3.0;t=T(d);save('sfx/power_down',np.sin(2*np.pi*np.cumsum(150*np.exp(-t*.75)+28)/SR)*np.minimum(t*8,1)*np.exp(-t*.9)+bp(nz(d),60,300)*np.exp(-t*1.4)*.2,.4)
d=12.;t=T(d);bed=bp(nz(d),300,900)*.11+.012*tone(220,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_admin',loop(bed,1.5),.2,0)
# World 4: the long hallway. A low warm hum, and two clocks that do not agree
d=12.;t=T(d);hum=sum(tone(65.4*h,d)/h**1.8 for h in(1,2,3))*.16*(.85+.15*np.sin(2*np.pi*t/6))+bp(nz(d),150,600)*.05
hum+=mixat(d,*[(i*1.0,bp(nz(.015),2000,5000)*env(.015,.001,260)*.16) for i in range(12)],*[(.4+i*1.5,bp(nz(.02),900,2500)*env(.02,.001,200)*.11) for i in range(8)])
save('ambient/timeline_hum',loop(hum,.2),.26,0)
# World 4: going back and coming forward, a core set in its cradle. Door 061: a study clock
d=1.1;t=T(d);save('sfx/time_shift',mixat(1.5,(0,bp(nz(d),500,3500)*np.sin(np.pi*t/d)**2*.35),(.45,tone(587,.9,4)*.3),(.55,tone(880,.9,4)*.22)),.4)
save('sfx/core_set',mixat(.7,(0,bp(nz(.02),900,5000)*env(.02,.001,180)),(.02,tone(196,.3,14)*.6),(.1,tone(784,.6,6)*.3)),.45)
d=12.;t=T(d);bed=bp(nz(d),60,200)*.11+.012*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(i*1.0+.2,bp(nz(.015),1800,4500)*env(.015,.001,260)*.2) for i in range(11)])
save('ambient/bed_study',loop(bed,1.5),.2,0)
# Door 062: a plank giving, a cushion landed on, a quiet kitchen with a dripping tap
d=.45;t=T(d);save('sfx/plank_creak',bp(nz(d),250,900)*(.5+.5*np.sin(2*np.pi*38*t))*np.sin(np.pi*t/d)**2,.35)
save('sfx/cushion_thump',mixat(.5,(0,bp(nz(.25),40,320)*env(.25,.004,22)),(.01,tone(78,.3,16)*.7)),.5)
d=12.;t=T(d);bed=bp(nz(d),50,160)*.11+.012*tone(65.4,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(i*2.0+.7,tone(1250,.12,30)*.12) for i in range(6)])
save('ambient/bed_floor',loop(bed,1.5),.2,0)
# Door 063: a seed pressed into soil, a wooden peg lifted, a sill garden with a far bird
save('sfx/seed_pat',mixat(.3,(0,bp(nz(.12),200,1400)*env(.12,.004,40)),(.07,bp(nz(.08),150,800)*env(.08,.004,50)*.7)),.4)
save('sfx/peg_lift',mixat(.8,(0,bp(nz(.03),900,3000)*env(.03,.001,140)*.8),(.06,tone(523,.5,7)*.35),(.18,tone(698,.55,6)*.3)),.45)
d=12.;t=T(d);bed=bp(nz(d),80,420)*.11+.012*tone(98.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,tone(f,.09,35)*.1) for x,f in ((2.1,2400),(2.25,2900),(7.6,2600),(7.73,3100))])
save('ambient/bed_garden',loop(bed,1.5),.2,0)
# Door 064: cloth settling and one low note, and a long quiet corridor
save('sfx/still_note',mixat(2.6,(0,bp(nz(.5),600,2500)*np.sin(np.pi*T(.5)/.5)**2*.18),(.25,tone(98,2.2,1.4)*.5),(.25,tone(147,2.0,2)*.18)),.4)
d=12.;t=T(d);bed=bp(nz(d),40,120)*.11+.012*tone(49.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,bp(nz(.3),300,900)*env(.3,.05,12)*.08) for x in (3.4,9.8)])
save('ambient/bed_still',loop(bed,1.5),.2,0)
# Door 065: a toy picked up, a toy tucked away, a bedroom with a slow music-box note
save('sfx/toy_lift',mixat(.35,(0,bp(nz(.1),500,2000)*env(.1,.004,45)*.6),(.05,tone(660,.25,14)*.35)),.4)
save('sfx/toy_stow',mixat(.45,(0,bp(nz(.18),150,700)*env(.18,.006,25)),(.1,tone(330,.3,12)*.3)),.45)
d=12.;t=T(d);bed=bp(nz(d),60,220)*.11+.012*tone(73.4,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,tone(f,1.1,4)*.06) for x,f in ((1.5,1047),(2.3,880),(3.1,1319),(8.4,988))])
save('ambient/bed_hide',loop(bed,1.5),.2,0)
# Door 066: a pencil drawn across paint, and a house settling
save('sfx/pencil_tick',mixat(.4,(0,bp(nz(.18),2000,6000)*np.sin(np.pi*T(.18)/.18)*.5),(.2,bp(nz(.02),900,3000)*env(.02,.001,160))),.35)
d=12.;t=T(d);bed=bp(nz(d),50,200)*.11+.012*tone(82.4,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,bp(nz(.04),400,1400)*env(.04,.001,90)*.2) for x in (2.6,7.1,10.4)])
save('ambient/bed_marks',loop(bed,1.5),.2,0)
# Door 067: a wooden wagon rolled along a rail, its little bell, and a playroom hum
d=.45;t=T(d);save('sfx/wagon_roll',bp(nz(d),120,800)*(.55+.45*(np.sin(2*np.pi*17*t)>0))*np.sin(np.pi*t/d),.35)
save('sfx/toy_bell',mixat(1.6,(0,tone(1568,1.4,3)*.5),(.01,tone(2349,.9,5)*.25),(.45,tone(1568,1.1,4)*.35)),.45)
d=12.;t=T(d);bed=bp(nz(d),60,240)*.11+.012*tone(92.5,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,bp(nz(.025),700,2200)*env(.025,.001,130)*.14) for x in (1.9,2.15,6.6,6.85,11.0)])
save('ambient/bed_engine',loop(bed,1.5),.2,0)
# Door 068: one knock on a wardrobe door, and a very still night
save('sfx/wardrobe_knock',mixat(.5,(0,bp(nz(.05),200,900)*env(.05,.001,70)),(.004,tone(118,.3,16)*.8),(.01,tone(236,.2,24)*.3)),.6)
d=12.;t=T(d);bed=bp(nz(d),35,110)*.11+.012*tone(41.2,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,bp(nz(.2),2500,5000)*env(.2,.06,14)*.025) for x in (2.2,5.0,9.6)])
save('ambient/bed_waiting',loop(bed,1.5),.2,0)
# Door 069: a gear seated on its pin, a clock starting up, and a kitchen that was quiet
save('sfx/gear_click',mixat(.3,(0,bp(nz(.015),1500,5000)*env(.015,.001,220)),(.012,tone(820,.2,22)*.4),(.09,bp(nz(.012),1000,4000)*env(.012,.001,260)*.6)),.45)
save('sfx/clock_start',mixat(2.6,*[(i*.5,bp(nz(.02),1200,4200)*env(.02,.001,180)*(.5+.1*i)) for i in range(4)],(1.9,tone(659,.7,5)*.3),(1.9,tone(988,.5,7)*.15)),.45)
d=12.;t=T(d);bed=bp(nz(d),55,190)*.11+.012*tone(69.3,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,bp(nz(.05),300,1000)*env(.05,.002,80)*.1) for x in (3.1,8.8)])
save('ambient/bed_clock',loop(bed,1.5),.2,0)
# Door 070: an old camera, and rain on a porch
save('sfx/camera_shutter',mixat(.9,(0,bp(nz(.012),1500,6000)*env(.012,.001,300)),(.07,bp(nz(.02),700,3000)*env(.02,.001,180)*.8),(.2,bp(nz(.45),2000,5000)*(np.sin(2*np.pi*34*T(.45))>0)*.12)),.5)
d=12.;t=T(d);bed=bp(nz(d),200,2600)*.11+.012*tone(58.3,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[((i*0.83)%11.5,bp(nz(.012),1800,5200)*env(.012,.001,300)*.14) for i in range(14)])
save('ambient/bed_porch',loop(bed,1.5),.2,0)
# Door 071: china toy plates set down, and a playroom afternoon
save('sfx/plate_clack',mixat(.45,(0,tone(1180,.18,22)*.4+bp(nz(.18),1500,4000)*env(.18,.001,60)*.4),(.09,tone(940,.2,20)*.3),(.16,tone(1420,.16,28)*.2)),.4)
d=12.;t=T(d);bed=bp(nz(d),70,260)*.11+.012*tone(103.8,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,tone(f,.6,7)*.07) for x,f in ((2.4,1760),(7.9,1568))])
save('ambient/bed_plates',loop(bed,1.5),.2,0)
# Door 072: a wet scoop into a jar, a jar tipped out, a quiet painting table
d=.5;t=T(d);save('sfx/scoop_pour',mixat(d,(0,bp(nz(.3),300,1500)*np.sin(np.pi*T(.3)/.3)*.5),(.24,np.sin(2*np.pi*np.cumsum(380+900*T(.12)/.12)/SR)*env(.12,.004,30)*.5)),.4)
d=.9;t=T(d);save('sfx/jar_empty',bp(nz(d),200,2400)*np.sin(np.pi*t/d)**2*(.7+.3*np.sin(2*np.pi*11*t)),.35)
d=12.;t=T(d);bed=bp(nz(d),90,300)*.11+.012*tone(110.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(x,tone(f,.5,9)*.05) for x,f in ((3.3,1319),(9.1,1480))])
save('ambient/bed_paint',loop(bed,1.5),.2,0)
# Door 073: the warning chime, every clock stopping at once, and ticking the wrong way round
save('sfx/night_chime',verb(mixat(2.4,(0,tone(622,1.6,2.4)*.35),(.5,tone(466,1.8,2.2)*.35)),.45),.4)
save('sfx/clocks_stop',mixat(1.8,(0,bp(nz(.03),1200,4200)*env(.03,.001,160)),(.02,tone(110,1.6,2)*.4)),.45)
d=12.;t=T(d);bed=bp(nz(d),45,130)*.11+.012*tone(55.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(i*.75,(bp(nz(.012),1500,4000)*env(.012,.001,300))[::-1]*.14) for i in range(16)])
save('ambient/bed_night',loop(bed,1.5),.2,0)
# Door 074: a wet potato pressed onto paper
save('sfx/potato_stamp',mixat(.5,(0,bp(nz(.09),150,900)*env(.09,.004,40)),(.02,tone(92,.18,14)*.5),(.16,bp(nz(.05),900,3000)*env(.05,.002,90)*.25)),.5)
# Door 075: one slow pencil line on paper
save('sfx/pencil_line',mixat(.8,(0,bp(nz(.7),1800,5200)*env(.7,.12,4)),(.04,bp(nz(.6),300,900)*env(.6,.1,5)*.4)),.3)
# Door 076: a button picked up off a wooden table
save('sfx/button_take',mixat(.3,(0,bp(nz(.015),2200,6000)*env(.015,.001,240)),(.05,tone(880,.1,30)*.25),(.07,bp(nz(.02),700,1800)*env(.02,.001,160)*.6)),.4)
# Door 077: an old door on dry hinges
save('sfx/door_creak',verb(mixat(1.5,(0,bp(nz(1.2),500,1400)*env(1.2,.3,3)*(1+np.sin(2*np.pi*23*np.arange(int(1.2*SR))/SR))*.4),(.02,tone(74,.6,5)*.3)),.3),.4)
# Door 078: a wooden crate dragged one square
save('sfx/crate_push',mixat(.5,(0,bp(nz(.32),90,700)*env(.32,.05,5)),(.27,tone(70,.16,16)*.6),(.29,bp(nz(.03),600,2000)*env(.03,.001,120)*.4)),.5)
# Door 079: a raincoat moved, and water dripping from it
save('sfx/coat_rustle',mixat(.6,(0,bp(nz(.3),700,3200)*env(.3,.08,6)),(.2,bp(nz(.25),500,2400)*env(.25,.06,8)*.7)),.35)
save('sfx/coat_drip',verb(mixat(1.8,*[(t,tone(f,.07,45)*env(.07,.002,50)*.7) for t,f in ((.0,900),(.55,760),(1.25,830))]),.3),.45)
# Door 080: the Timekeeper ticks; the hand moves on, or is turned back; the hour strikes
save('sfx/keeper_step',mixat(1.6,*[(i*.16,bp(nz(.02),1500,5000)*env(.02,.001,200)*(.4+.07*i)) for i in range(7)],(1.15,tone(196,.45,7)*.5)),.5)
save('sfx/keeper_back',mixat(1.0,*[(i*.07,(bp(nz(.02),1200,4000)*env(.02,.001,220))*(.6-.05*i)) for i in range(10)],(.7,tone(98,.3,9)*.4)),.4)
save('sfx/keeper_hour',verb(mixat(4.0,(0,tone(262,3.5,1.1)*.4),(0,tone(523,3.0,1.6)*.2),(1.4,tone(262,2.6,1.3)*.35)),.5),.55)
d=12.;t=T(d);bed=bp(nz(d),40,110)*.11+.012*tone(49.0,d)*(.6+.4*np.sin(2*np.pi*t/6))+mixat(d,*[(i*1.0,bp(nz(.015),900,3200)*env(.015,.001,260)*.3) for i in range(12)],*[(i*1.0+.5,bp(nz(.015),500,1800)*env(.015,.001,260)*.2) for i in range(12)])
save('ambient/bed_keeper',loop(bed,1.5),.2,0)
# World 5: the last corridor. The lab's hum again, with water somewhere and one slow clock
d=12.;t=T(d);hum=sum(tone(55*h,d)/h**1.7 for h in(1,2,3))*.17*(.82+.18*np.sin(2*np.pi*t/6))+bp(nz(d),120,500)*.05
hum+=mixat(d,*[(i*2.0,bp(nz(.015),1800,4500)*env(.015,.001,260)*.14) for i in range(6)],*[(x,tone(f,.5,11)*.05) for x,f in((1.3,1318),(5.7,988),(8.9,1175))])
save('ambient/final_hum',loop(hum,.2),.26,0)
# Door 081: a small latch and a light going off, in a child's room at night
save('sfx/goodnight_latch',mixat(.6,(0,bp(nz(.02),900,3500)*env(.02,.001,180)),(.09,bp(nz(.012),2000,6000)*env(.012,.001,300)*.6),(.1,tone(392,.45,9)*.25)),.45)
d=12.;t=T(d);bed=bp(nz(d),50,200)*.11+.012*tone(73.4,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_goodnight',loop(bed,1.5),.2,0)
# Door 082: a pin in wood, a small chord when a board is done, and thread humming
save('sfx/pin_click',mixat(.25,(0,bp(nz(.012),1200,5000)*env(.012,.001,260)),(.008,tone(523,.2,30)*.3)),.45)
save('sfx/board_done',mixat(1.3,(0,tone(440,1.0,4)*.4),(.12,tone(554,1.0,4)*.32),(.24,tone(659,1.0,4)*.28)),.45)
d=12.;t=T(d);bed=bp(nz(d),60,240)*.11+.012*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_threads',loop(bed,1.5),.2,0)
# Door 083: something not being there any more
save('sfx/thing_gone',mixat(1.2,(0,bp(nz(.5),200,900)*np.sin(np.pi*T(.5)/.5)**2*.3),(.3,tone(98,.8,5)*.4)),.3)
d=12.;t=T(d);bed=bp(nz(d),45,160)*.11+.012*tone(61.7,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_less',loop(bed,1.5),.2,0)
# Door 084: a shoe on chalk
save('sfx/chalk_hop',mixat(.45,(0,bp(nz(.1),1500,5000)*env(.1,.01,45)*.5),(.09,bp(nz(.06),120,700)*env(.06,.002,60))),.45)
d=12.;t=T(d);bed=bp(nz(d),70,300)*.11+.012*tone(98.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_court',loop(bed,1.5),.2,0)
# Door 085: glass on glass
save('sfx/marble_up',mixat(.3,(0,clang([2100,3300],.22,26)*.4)),.35)
save('sfx/marble_in',mixat(.5,(0,clang([1700,2650,4100],.3,18)*.45),(.07,clang([1750,2700],.2,30)*.2)),.4)
d=12.;t=T(d);bed=bp(nz(d),80,340)*.11+.012*tone(103.8,d)*(.6+.4*np.sin(2*np.pi*t/6))+bp(nz(d),2500,6000)*.012
save('ambient/bed_jars',loop(bed,1.5),.2,0)
# Door 086: four small things into a tin, and its lid
save('sfx/tin_clay',mixat(.5,(0,bp(nz(.04),300,1500)*env(.04,.001,90)),(.005,clang([640,1900],.3,16)*.25)),.4)
save('sfx/tin_paper',mixat(.6,(0,bp(nz(.3),2500,7000)*env(.3,.05,12)*.4),(.02,clang([2400],.2,30)*.1)),.35)
save('sfx/tin_wood',mixat(.4,(0,bp(nz(.05),150,900)*env(.05,.001,70)),(.004,tone(210,.2,25)*.5)),.45)
save('sfx/tin_lid',mixat(1.0,(0,clang([520,1240,2380],.7,7)*.45),(.03,bp(nz(.05),600,3000)*env(.05,.001,80)*.5)),.45)
d=12.;t=T(d);bed=bp(nz(d),40,130)*.11+.012*tone(55.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_tin',loop(bed,1.5),.2,0)
# Door 087: round scissors
save('sfx/snip',mixat(.35,(0,bp(nz(.012),3000,9000)*env(.012,.001,280)),(.07,bp(nz(.015),2000,8000)*env(.015,.001,220)*.9),(.072,tone(2900,.1,60)*.15)),.45)
d=12.;t=T(d);bed=bp(nz(d),120,420)*.11+.012*tone(130.8,d)*(.6+.4*np.sin(2*np.pi*t/6))*.7
save('ambient/bed_snow',loop(bed,1.5),.2,0)
# Door 088: an old frame shifting, and a glass that catches up
save('sfx/frame_creak',mixat(.9,(0,bp(nz(.4),300,1400)*np.sin(np.pi*T(.4)/.4)*(.5+.5*np.sin(2*np.pi*23*T(.4)))*.5),(.42,bp(nz(.02),500,2000)*env(.02,.001,140)*.4)),.35)
save('sfx/mirror_late',mixat(1.6,(0,tone(196,1.4,2.5)*.35),(.05,tone(294,1.3,3)*.2)),.35)
d=12.;t=T(d);bed=bp(nz(d),55,150)*.11+.012*tone(65.4,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_photos',loop(bed,1.5),.2,0)
# Door 089: a plank laid on water, and a bath duck
save('sfx/plank_set',mixat(.6,(0,bp(nz(.05),200,1200)*env(.05,.002,70)),(.03,bp(nz(.25),600,3000)*env(.25,.02,14)*.3)),.4)
q=T(.22);save('sfx/duck',mixat(.5,(0,np.sin(2*np.pi*(620*q-500*q*q))*np.sign(np.sin(2*np.pi*31*q))*.2*np.sin(np.pi*q/.22))),.35)
d=12.;t=T(d);bed=bp(nz(d),150,520)*.11+.012*tone(92.5,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_bath',loop(bed,1.5),.2,0)
# Door 090: china set down, and a cup sliding on wood
save('sfx/cup_down',mixat(.5,(0,clang([1900,3100,4300],.25,24)*.35),(.004,bp(nz(.02),300,1200)*env(.02,.001,160))),.4)
q=T(1.4);save('sfx/cup_slide',mixat(1.8,(0,bp(nz(1.4),500,2600)*np.sin(np.pi*q/1.4)*(.6+.4*np.sin(2*np.pi*17*q))*.3),(1.4,clang([2000,3200],.3,20)*.2)),.35)
d=12.;t=T(d);bed=bp(nz(d),60,210)*.11+.012*tone(82.4,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_tea',loop(bed,1.5),.2,0)
# Door 091: kite cloth and a gust
save('sfx/kite_flap',mixat(.45,(0,bp(nz(.12),300,2500)*env(.12,.004,30)),(.11,bp(nz(.14),250,1800)*env(.14,.004,26)*.7),(.24,bp(nz(.1),300,2000)*env(.1,.004,34)*.4)),.4)
q=T(1.1);save('sfx/gust',bp(nz(1.1),250,900)*np.sin(np.pi*q/1.1)**2*.6,.3)
d=12.;t=T(d);bed=bp(nz(d),200,900)*.11+.012*tone(73.4,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_hill',loop(bed,1.5),.2,0)
# Door 092: a coat moving, and a chair taking weight
q=T(.5);save('sfx/coat_turn',bp(nz(.5),500,2600)*np.sin(np.pi*q/.5)**2*.4*(.7+.3*np.sin(2*np.pi*9*q)),.25)
q=T(.55);save('sfx/chair_creak',np.sin(2*np.pi*(190*q+60*q*q))*np.sign(np.sin(2*np.pi*23*q))*.3*np.sin(np.pi*q/.55)**2+bp(nz(.55),900,2000)*np.sin(np.pi*q/.55)*.04,.3)
d=12.;t=T(d);bed=bp(nz(d),90,340)*.11+.012*tone(58.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_chairs',loop(bed,1.5),.2,0)
# Door 093: wooden dominoes, and the ring closing
q=T(.09);save('sfx/wood_clack',(bp(nz(.09),700,3800)*.5+np.sin(2*np.pi*720*q)*.35)*np.exp(-55*q),.4)
save('sfx/ring_chime',mixat(1.6,*[(k*.14,np.sin(2*np.pi*f*T(1.0))*np.exp(-4*T(1.0))*.18) for k,f in enumerate([523.25,659.25,783.99,1046.5])]),.35)
d=12.;t=T(d);bed=bp(nz(d),110,420)*.11+.012*tone(65.6,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_rug',loop(bed,1.5),.2,0)
# Door 094: an eraser on paper
q=T(.15);save('sfx/rub_out',bp(nz(.15),900,4200)*np.sin(np.pi*q/.15)*.3,.25)
d=12.;t=T(d);bed=bp(nz(d),100,380)*.11+.012*tone(69.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_drawing',loop(bed,1.5),.2,0)
# Door 095: a tape starting, hiss and a soft clunk
save('sfx/tape_hiss',mixat(1.1,(0,bp(nz(.05),150,900)*env(.05,.002,60)),(.03,bp(nz(1.0),2500,9000)*.12*np.sin(np.pi*T(1.0))**.5)),.3)
d=12.;t=T(d);bed=bp(nz(d),60,260)*.11+.012*tone(49.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_last',loop(bed,1.5),.2,0)
# Door 096: wicker, a pulley wheel, a lever that will not go
save('sfx/basket_creak',mixat(.25,(0,bp(nz(.09),500,2200)*env(.09,.004,35)),(.08,bp(nz(.12),350,1600)*env(.12,.004,30)*.6)),.35)
q=T(1.1);save('sfx/pulley',(np.sin(2*np.pi*(310*q+25*np.sin(2*np.pi*3*q)))*.12*(.5+.5*np.sign(np.sin(2*np.pi*9*q)))+bp(nz(1.1),200,1200)*.3)*np.sin(np.pi*q/1.1)**.5,.4)
q=T(.2);save('sfx/lever_stuck',mixat(.35,(0,np.sin(2*np.pi*150*q)*np.exp(-30*q)+bp(nz(.2),600,2500)*np.exp(-60*q)*.5),(.14,np.sin(2*np.pi*120*q)*np.exp(-35*q)*.6)),.4)
d=12.;t=T(d);bed=bp(nz(d),160,700)*.11+.012*tone(87.3,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_treehouse',loop(bed,1.5),.2,0)
# Door 097: a window light sliding along
q=T(.22);save('sfx/window_slide',bp(nz(.22),500,2400)*np.sin(np.pi*q/.22)*.25+np.sin(2*np.pi*(420+500*q)*q)*np.sin(np.pi*q/.22)*.12,.3)
d=12.;t=T(d);bed=bp(nz(d),50,220)*.11+.012*tone(41.2,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_car',loop(bed,1.5),.2,0)
# Door 098: a pedal going down and blocks moving
q=T(.5);save('sfx/pedal_clunk',mixat(.6,(0,np.sin(2*np.pi*95*T(.12))*np.exp(-25*T(.12))),(.08,bp(nz(.5),120,800)*np.sin(np.pi*q/.5)*.4),(.45,np.sin(2*np.pi*70*T(.14))*np.exp(-28*T(.14))*.7)),.45)
save('sfx/hop',mixat(.18,(0,bp(nz(.08),150,900)*env(.08,.003,45))),.3)
d=12.;t=T(d);bed=bp(nz(d),80,320)*.11+.012*tone(55.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_blocks',loop(bed,1.5),.2,0)
# Door 099: being remembered, and a gate drawing back
q=T(.9);save('sfx/remember',(np.sin(2*np.pi*(660*q-240*q*q))*.2+np.sin(2*np.pi*(990*q-360*q*q))*.12)*np.sin(np.pi*q/.9)**.6,.35)
q=T(.35);save('sfx/gate_slide',bp(nz(.35),300,1500)*np.sin(np.pi*q/.35)*.35+np.sin(2*np.pi*180*q)*np.exp(-14*q)*.2,.35)
d=12.;t=T(d);bed=bp(nz(d),100,360)*.11+.012*tone(98.0,d)*(.6+.4*np.sin(2*np.pi*t/6))
save('ambient/bed_core',loop(bed,1.5),.2,0)
# Door 100: the last door, and what comes after it. One knock is the first of the three in sfx/knock, with nothing changed
KN=KNOCK
save('sfx/knock_one',verb(mixat(.5,(0,KN)),.5))
d=2.6;q=T(d);save('sfx/hundred_open',verb(mixat(d,(0,clang([64,121,198],.5,9)*.7),(.15,bp(np.sign(np.sin(2*np.pi*np.cumsum(38+16*np.sin(q*2.1))/SR))*(.5+.5*rng.random(len(q))),90,700)*np.sin(np.pi*q/d)**.8*.5),(.1,bp(nz(2.4),30,150)*np.sin(np.pi*T(2.4)/2.4)*.8)),.5),.6)
d=1.4;save('sfx/hundred_shut',verb(mixat(d,(0,bp(nz(.7),40,260)*np.sin(np.pi*T(.7)/.7)*.5),(.68,clang([52,96,171,260],.7,7)*1.5),(.68,bp(nz(.12),50,500)*env(.12,.002,30)),(1.0,clang([310,730,1180],.3,24)*.5)),.55),.75)
d=3.2;q=T(d);save('sfx/machine_quiet',verb(sum(np.sin(2*np.pi*np.cumsum(f*(1-.45*q/d))/SR)*a for f,a in((98,.6),(147,.4),(196,.25)))*np.minimum(q/.05,1)*(1-q/d)**1.4,.4),.45)
# somebody waking on the far side of a steel door: a breath, the cot, a small confused sound
d=5.2;q=T(1.1);wake=mixat(d,(.2,bp(nz(1.1),300,1500)*np.sin(np.pi*q/1.1)**2*.9),(1.7,bp(np.sign(np.sin(2*np.pi*np.cumsum(70+30*np.sin(T(.8)*9))/SR)),200,1200)*np.sin(np.pi*T(.8)/.8)*.35),(2.5,bp(nz(.5),150,700)*np.sin(np.pi*T(.5)/.5)*.4),
    (3.4,bp(sum(np.sin(2*np.pi*np.cumsum((118+22*T(.7)/.7)*h)/SR)/h for h in(1,2,3,4,5)),150,900)*np.sin(np.pi*T(.7)/.7)**1.5*.5),(4.2,bp(nz(.9),250,1100)*np.sin(np.pi*T(.9)/.9)**2*.5))
save('sfx/wake_behind',verb(bp(wake,None,620),.35),.5)
d=14.;t=T(d);bed=bp(nz(d),40,180)*.10+.014*tone(36.7,d)*(.6+.4*np.sin(2*np.pi*t/7))+.006*tone(293.7,d)*(.5+.5*np.sin(2*np.pi*t/14))
save('ambient/bed_threshold',loop(bed,1.5),.22,0)
# the morning outside: a light wind and a few birds a long way off
d=24.;t=T(d);air=bp(nz(d),200,900)*(.6+.4*np.sin(2*np.pi*t/8))*.10
for at in (1.4,4.9,5.6,9.8,13.2,13.9,17.5,20.4):
    f0=rng.uniform(2300,3300)
    for k in range(3):
        q=T(.12); air+=mixat(d,(at+k*.17,np.sin(2*np.pi*np.cumsum(f0+500*np.sin(np.pi*q/.12+k))/SR)*np.sin(np.pi*q/.12)**2*rng.uniform(.03,.06)))
save('ambient/morning',loop(verb(air,.4)[:len(t)],1.5),.25,0)
# the music at the end: her music box, slower, over soft held chords
def held(fs,d): q=T(d); return sum((np.sin(2*np.pi*f*q)+.3*np.sin(2*np.pi*f*1.003*q)+.12*np.sin(4*np.pi*f*q))/(1+.3*i) for i,f in enumerate(fs))*np.minimum(q/1.4,1)*np.minimum((d-q)/1.6,1)
chimes=lambda f:sum(tone(f*m,2.2,2.4*m)*a for m,a in((1,1),(2.76,.2),(5.4,.05)))
C=[(130.8,196,329.6),(110,220,329.6),(87.3,174.6,261.6),(98,196,293.7)]
C2=[(110,164.8,261.6),(87.3,174.6,261.6),(130.8,196,329.6),(98,196,246.9)]
B=.8
def song(bars,tune,L):
    o=np.zeros(int((L+3)*SR))
    for i,c in enumerate(bars): o+=mixat(L+3,(i*4*B,held(c,4*B+1.4)*.16))
    for b,f in tune: o+=mixat(L+3,(b*B,chimes(f)*.34))
    o=verb(o,.45); n=int(L*SR); y=o[:n].copy(); tail=o[n:n+int(3*SR)]; y[:len(tail)]+=tail; return y
tuneA=[(0,659.3),(2,784),(3,659.3),(4,523.3),(6,587.3),(8,523.3),(10,440),(11,523.3),(12,587.3),(16,659.3),(18,784),(19,880),(20,784),(22,659.3),(24,523.3),(26,587.3),(27,523.3),(28,493.9)]
tuneB=[(32,440),(34,523.3),(35,587.3),(36,659.3),(38,523.3),(40,784),(42,659.3),(43,587.3),(44,587.3),(48,440),(50,523.3),(52,698.5),(54,659.3),(56,523.3),(58,587.3),(60,493.9)]
save('ambient/credits',song(C+C+C2+C2,tuneA+tuneB,64*B),.45,0)
save('ambient/end_soft',song(C2+C,[(0,440),(6,523.3),(12,493.9),(16,659.3),(22,523.3),(28,587.3)],32*B),.32,0)
# voices
V=json.load(open(os.path.join(HERE,'../../data/voice_lines.json')))
todo=[i for i,l in V.items() if l.get('voice') and (not WANT or i in WANT or 'voice/'+i in WANT)]
if todo:
    from kokoro_onnx import Kokoro; from scipy.signal import resample_poly
    k=Kokoro(MODELS+'/kokoro-v1.0.int8.onnx',MODELS+'/voices-v1.0.bin')
    for id in todo:
        l=V[id]
        a,sr=k.create(l.get('say',l['text']),voice=l['voice'],speed=l.get('speed',.9),lang=l.get('lang','en-us')); a=resample_poly(a,SR//1000,sr//1000).astype(float)
        if l.get('child'):      # Door 037: the little girl, far off in an empty hall (never E.V.A.'s voice)
            a=np.interp(np.arange(0,len(a)-1,1.3),np.arange(len(a)),a); a=bp(a,280,6000)
            b=np.concatenate([a,np.zeros(int(.7*SR))]); e=b.copy()
            for dl,g in((.19,.38),(.43,.2)): n=int(dl*SR); e[n:]+=g*b[:-n]
            a=verb(e,.55)
        elif l['speaker']=='E.V.A.':
            a=bp(a,180,6500); dl=int(.011*SR); b=a.copy(); b[dl:]+=.45*a[:-dl]; a=verb(b,.14)
        elif l['speaker']=='Administrator':      # Door 060: close, level and a little hollow
            a=bp(a,110,4200); dl=int(.006*SR); b=a.copy(); b[dl:]+=.6*a[:-dl]; a=verb(b,.1)
        elif l.get('near'):      # Door 100: in the room, with no tape between
            a=verb(bp(a,120,9000),.16)
        else:
            a=bp(a,260,3000); a=np.tanh(a*5)/3; n=len(a); w=np.arange(n)+26*np.sin(np.arange(n)/SR*4.4)+9*np.sin(np.arange(n)/SR*19); a=np.interp(w,np.arange(n),a); a+=bp(nz(n/SR+.01)[:n],900,6000)*.012
        save('voice/'+id,a,.8)
