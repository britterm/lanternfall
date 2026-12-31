"""The living wood. Draw at the same resolution as the characters.

The roots are sweeps of varying radius along interpolated knots. Bands
following the grain and a few discontinuous high spots model the bark.
The small atlas pieces use the same brushes as the two painted chambers.
"""
import math
from math import cos, sin, pi
from random import Random

import pixel as px
from pixel import (box, canvas, dot, gem, line, oval, plate, poly, sprite,
                   stroke, tint)

rng = Random(47)
bark = [
    ('121324','23192a','391f2e','563035','743f34','9a5038','c97840','f5b264'),
    ('101726','1c1b2c','302434','4a2c38','663b3b','8d5140','bd744c','e9b477'),
    ('0a1423','191c29','2b272d','443337','674736','91623b','b37a41','edb567'),
]
foliage = [
    ('12232b','154239','2d6641','518e40','96be48','d6de72'),
    ('102432','14443e','17705b','2c9170','5ec773','bfe77c'),
    ('141d29','263835','40553c','637737','9ca83e','eddc76')
]
aqua = ('112437','103c50','147079','1aa692','57e5bb','e4ffbc')
flame = ('35112e','632035','ab3341','e85c34','ffaf40','fff699')
lilac = ('281636','532455','953c88','d364bf','f9a0ca','ffecc2')

def curve(points, steps=7):
    pts = [points[0]] + points + [points[-1]]
    path = []
    for i in range(len(pts)-3):
        a,b,c,d = pts[i:i+4]
        for j in range(steps):
            t=j/steps
            path.append(tuple(b[k]+.5*t*((c[k]-a[k])+t*((2*a[k]-5*b[k]+4*c[k]-d[k])
                         +t*(3*(b[k]-c[k])+d[k]-a[k]))) for k in range(len(a))))
    return path+[points[-1]]

def root(points,palette=0,levels=1.):
    path=curve(points)
    # Compute the ribbon's two edges in the local normal direction.
    edge=[]
    for i,(x,y,w) in enumerate(path):
        a=path[max(0,i-1)]
        b=path[min(len(path)-1,i+1)]
        dx,dy=b[0]-a[0],b[1]-a[1]
        length=max(.01,math.hypot(dx,dy))
        edge.append((x,y,dy*w/length,-dx*w/length))
    def pos(i,u):
        x,y,nx,ny=edge[i]
        return round(x+u*nx),round(y+u*ny)
    pal=[tint(c,levels) for c in bark[palette]]
    n=len(edge)
    # Choose the sunlit side once per branch, so bends stay continuous.
    side=1 if sum(p[3]+p[2]*.35 for p in edge)<0 else -1
    bands=[-1.06,-.92,-.65,-.48,-.20,.18,.38,.55,.71,.87,1.05]
    last=[pos(i,bands[0]*side) for i in range(n)]
    seed=rng.random()*6
    for j,color in enumerate([0,1,2,3,4,3,5,6,4,1]):
        k=bands[j+1]
        new=[pos(i,(k+.045*sin(i*.38+j+seed))*side) for i in range(n)]
        poly(last+new[::-1],pal[color])
        last=new
    for j in range(max(4,int(max(p[2] for p in points)*1.75))):
        start=rng.randrange(0,n-3)
        u=rng.uniform(-.86,.87)
        marks=[pos(i,side*(u+sin(i*.58+seed)*.05)) for i in range(start,min(n,start+rng.randrange(3,10)))]
        stroke(marks,pal[(7 if j%2 else 4) if u>.31 else (5 if j%3==0 else 2)])
    if max(p[2] for p in points)>7:
        # Occasional check in the bark.
        for j in range(len(points)//2):
            i=rng.randrange(4,n-2)
            stroke([pos(i,side*.89),pos(i-2,.4*side),pos(i,.21*side),pos(i-1,-.15*side)],pal[2])

def moss(x,y,w,pal=0):
    c=foliage[pal]
    oval(x,y+2,w,max(1,w//3),c[0])
    for j in range(w*2):
        u=rng.randint(-w,w)
        v=rng.randint(-max(1,(w-abs(u))//2),2)
        q=rng.randint(1,3)
        oval(x+u,y+v,q+1,q,c[1])
        oval(x+u,y+v-1,q,q-1,c[2+j%2])
        if j%3!=0:box(x+u-1,y+v-q,2,1,c[4])
        if j%7==1:dot(x+u-1,y+v-q-1,c[5])

def fern(x,y,w,pal=0):
    c=foliage[pal]
    for k in [-.92,.76,-.41,.34,0]:
        a=k+rng.uniform(-.2,.2)
        l=w*rng.uniform(.7,1.13)
        tip=(x+a*l,y-l*(1.-.72*abs(a)))
        blade=curve([(x,y),(x+.32*a*l,y-l*.57),tip],4)
        stroke(blade,c[0],3)
        for i in range(2,8):
            u,v=blade[i]
            for s in [-1,1]:
                t=l*(1-i/10)*.32
                end=(u+t*s,v+t*(s*a-.5))
                line((u,v),end,c[1],3)
                line((u,v-1),end,c[2+(i+k>4)],2)
                dot(*end,c[4])
        stroke(blade,c[4 if a<.2 else 3])
        dot(*tip,c[5])

def cup(x,y,w,c=aqua):
    h=round(w*1.42)
    u=x+(w//3 if x%2 else -w//3)
    v=y-h
    stem=[(x,y),(x-1,y-h*.35),(u,v)]
    for i,l in [(0,5),(2,3),(4,1)]:stroke(stem,c[i],min(l,1+w//2))
    oval(u,v,w,w//2+1,c[0])
    oval(u,v,w-1,w//2,c[2])
    for j in range(-w+1,w,3):line((u,v+1),(u+j,v+1),c[5])
    for sz,j in [(0,1),(1,3),(2,4)]:
        k=max(2,w-sz)
        px.d.pieslice((u-k,v-k+sz//2,u+k,v+k-2),180,360,px.rgb(c[j]))
    line((u-w+1,v-1),(u+w-1,v-1),c[5])
    for j in range(w//2):
        a=rng.randint(-w//2,w//2)
        box(u+a,v-rng.randint(2,max(2,w*2//3)),1+j%2,1,c[5 if j%2 else 3])

def leaf(x,y,side,scale,pal=0):
    c=foliage[pal]
    u=x+side*scale
    v=y+.77*scale
    poly([(x,y),(u,y),(u+side*2,v+1),(x+side*2,v)],c[1])
    poly([(x,y),(u,y),(u,v)],c[3])
    line((x,y),(u,v),c[4])

def vine(x,y,h,phase,pal=0):
    def point(k):
        return round(x+sin(phase+k*.18)*2+sin(k*.08)*3),y+k
    path=[point(k) for k in range(h)]
    stroke(path,foliage[pal][0],3)
    stroke(path,foliage[pal][2])
    for j in range(1,h-3,4):
        a,b=point(j)
        leaf(a,b,1 if j%8==1 else -1,rng.randrange(2,6),pal)

def soil(i):
    rng.seed(6303+i)
    canvas(88,44)
    gem(44,22,44,22,'39302e')
    # Keep the beaten path a little quieter than the thickets.
    for _ in range(230):
        u=rng.randrange(-39,40)
        v=rng.randrange(-20,21)
        if abs(u)+abs(v)*2>39:continue
        c=rng.choice(['473531','513930','302732','433734','423133','384034','4b3e31'])
        gem(44+u,22+v,rng.randint(1,5),rng.randint(1,2),c)
    for j in range(7):
        u=rng.randrange(-26,27)
        v=round((1 if j%2 else -1)*(28-abs(u))/2)
        x,y=44+u,22+v
        for k in range(7):
            a,b=x+rng.randrange(-5,5),y+rng.randrange(-2,3)
            gem(a,b,rng.randrange(2,6),2,'26342d')
            gem(a,b-1,rng.randrange(1,4),1,rng.choice(['395136','474f31','506032']))
    if i in [0,3,4,7]:
        s=1 if i%2 else -1
        def pt(x,y,w):return x,22+s*y,w
        root([pt(9,-1,2),pt(22,3,2.5),pt(30,2,1.9),pt(37,5,1.5),pt(53,1,.1)],2,.68)
        root([pt(22,4,1.4),pt(32,7,1.2),pt(36,12,.1)],1,.75)
    for j in range(35):
        x=rng.randrange(13,75);y=rng.randrange(5,40)
        if abs(x-44)+2*abs(y-22)>37:continue
        if j%4:
            box(x,y,3,1,'251e28');box(x,y-1,2,1,rng.choice(['886342','645337','857245']))
        else:
            c=rng.choice(['967342','a25d32','627033','596939'])
            gem(x,y,3,2,'2a2a2a');gem(x,y-1,3,1,c);dot(x-1,y-2,tint(c,1.38))
    sprite('floor2'+str(i))

def thicket(i):
    rng.seed(42617+i)
    canvas(88,92)
    gem(44,70,44,22,'101720')
    gem(44,65,44,19,'1b2023')
    gem(44,56,40,21,'131b20')
    for u in [16,32,56,72]:
        moss(u,61+round(6*sin(u)),9,1)
    # Each root turns back under the earth at its ends. The over-and-under
    # rhythm is intentionally asymmetric to break up adjacent diamonds.
    def trunk(pts,c,b=1):
        if i%2:pts=[(88-x,y,w) for x,y,w in pts][::-1]
        root(pts,c,b)
    hi=[0,7,11,-3,12,-5,4,3][i]
    trunk([(6,67,2),(18,57,10),(39,40,13),(61,51,15),(72,62,8),(82,69,.5)],1,.85)
    trunk([(10,67,2),(25,62,8),(41,57,13),(61,62,10),(66,72,6),(50,83,1)],2,.91)
    trunk([(1,69,.4),(13,64,5),(23,49,9),(41,43-hi,12),(57,43-hi,10),(66,56,7),(81,67,1)],i%3,1)
    if i in [1,2,5,6]:
        trunk([(17,69,.4),(22,64,5),(26,45,7),(40,29-hi,10),(60,30-hi,7),(62,39-hi,3),(53,38-hi,.1)],1,1.1)
    else:
        trunk([(15,69,.2),(32,57,4),(39,40,6),(37,29,4),(21,34,2),(26,42,.2)],2,1.)
    trunk([(8,72,.5),(19,64,3),(33,60,7),(51,60,7),(60,52,6),(58,43,4),(49,42,.3)],i%3,1.02)
    trunk([(26,74,.1),(45,70,7),(54,68,4),(69,63,7),(82,70,1)],1,.89)
    trunk([(21,76,.1),(34,70,4),(46,75,4),(51,82,2),(43,88,.1)],0,1.)
    for j in range(5):
        u=rng.randint(19,65)
        moss(u,rng.randint(36-hi,53),rng.randint(4,10),j%2)
    for j in [0,1]:
        x=23+44*j+rng.randint(-4,4)
        moss(x,65,8,j)
        fern(x,63,rng.randrange(9,17),j)
    moss(42,77,6,0)
    if i%3!=1:fern(45,37-hi,15,1)
    if i in [0,4,6]:
        for x,w in [(51,9),(41,5),(61,4)]:cup(x,50,w,aqua if i!=6 else lilac)
    elif i in [1,5]:
        for x,w in [(31,7),(36,4),(42,3)]:cup(x,55,w,flame)
    for u in [26,61]:
        vine(u,44-hi,21+hi,rng.random()*6,i%2)
    sprite('wall2'+str(i))

def accents():
    # Canopy clusters, waving fronds, motes, moths, sap lanterns.
    rng.seed(763)
    for i in range(4):
        canvas(42,32)
        moss(20,26,11,i%3)
        fern(20,28,18+i*2,i%2)
        sprite('lush'+str(i))
        canvas(42,32)
        moss(21,26,11,i%2)
        for x,w in [(22,9),(11,6),(29,5)]:
            cup(x,24+(x%2)*3,w,[aqua,lilac,flame,aqua][i])
        sprite('cluster'+str(i))
        canvas(24,12)
        for s in [-1,1]:
            x=12
            v=[10,7,3,6][i]
            y=[2,1,3,6][i]
            poly([(12,6),(12+s*v,y),(12+s*v,6),(12+s*4,8),(12+s*3,10),(12,8)],'267a82')
            poly([(12,6),(12+s*(v-1),y+1),(12+s*(v-1),6),(12+s*2,7)],'71ffe9')
            box(12+s*(v-1),y,1,2,'f1ffcc')
            dot(12+s*2,9,'9debd5')
        box(11,5,2,4,'ffc96e');dot(11,4,'ffffab')
        sprite('moth'+str(i))
    for j in range(3):
        canvas(30,48)
        vine(15,0,39,.5+j,j%2)
        for k in [6,23,27,36]:
            x=round(15+sin(.5+j+k*.18)*2+sin(k*.08)*3)
            if j==1 or k in [6,27]:
                gem(x,k,3,4,flame[2])
                gem(x,k+1,2,3,flame[4])
                dot(x,k,flame[5])
        sprite('liana'+str(j))
    canvas(32,38)
    for s in [-1,1]:
        root([(16,36,2),(16-3*s,25,2),(16+4*s,14,1)],1)
    for s in [1,-1]:
        for j in range(3):
            pts=[(16,22),(16+s*(9+j),15-j*2),(16+s*(12-j*4),5+j*2),(16+s*2,12)]
            poly(pts,aqua[0]);stroke(pts,aqua[2],2)
            line(pts[2],(16,21),aqua[4],2)
    gem(16,15,6,10,'2b8f80');gem(16,15,4,8,'a9f599');gem(16,16,2,5,'fff8ad')
    sprite('bud')
    # Transparent falloff made once for halo sprites, avoiding extra light loops.
    canvas(64,64)
    for y in range(64):
        for x in range(64):
            d=math.hypot(x-31.5,y-31.5)
            if d<31:dot(x,y,(255,255,255,int(253*(1-d/31)**2.7)))
    sprite('aura')

def bloom(x,y,size):
    for ring in [1,.7]:
        for j in range(6):
            t=j*pi/3+ring*2
            def pt(r,side=0):
                return (round(x+size*ring*(cos(t)*r-sin(t)*side)),
                        round(y+size*ring*(sin(t)*r+cos(t)*side)*.83))
            pts=[pt(0),pt(.5,-.32),pt(.86,-.31),pt(1),pt(.86,.31),pt(.5,.32)]
            poly(pts,lilac[1])
            poly([pts[0],pt(.51,-.23),pts[2],pts[3],pt(.71,.17)],lilac[2])
            stroke([pt(.5,-.29),pts[2],pts[3],pts[4]],lilac[3],2)
            stroke([pts[2],pts[3]],lilac[4])
            line(pt(.12),pt(.72),lilac[3])
    oval(x,y,size//4,size//5,flame[0])
    for j in range(11):
        dot(x+rng.randint(-size//6,size//6),y+rng.randint(-size//6,size//6),flame[4+j%2])

def wisteria(x,y,h):
    for j in range(h):
        u=x+round(2*sin(j*.22))
        dot(u,y+j,'24504a')
        if j%2==0:
            a=(-1 if j%4 else 1)*rng.randint(2,5)
            v=1+round(3*(1-j/h))
            gem(u+a,y+j,v,v+1,lilac[rng.randint(1,3)])
            dot(u+a-1,y+j-1,lilac[4])

def chamber(boss):
    rng.seed(5430 if boss else 7186)
    canvas(640,360,'071321')
    # The subterranean canopy recedes from teal to near-black.
    for y in range(200):
        box(0,y,640,1,tint('16515b',.3+.6*sin(pi*y/200)))
    for i in range(52):
        x=rng.randrange(-10,650)
        w=rng.randrange(1,10)
        c=rng.choice(['0c1e2c','0b2430','102538','0c303a'])
        stroke([(x,-5),(x-9,25),(x+8,60),(x+3,170)],c,w)
    for j in range(90):
        x=rng.randrange(640)
        y=rng.randrange(145)
        dot(x,y,rng.choice(['237071','629781','2a645d']))
    for side in [-1,1]:
        for i in range(5):
            x=320+side*(138+40*i)
            root([(x+side*31,-23,17),(x,35,23),(x-side*18,73,19),(x,163,31)],1,.49)
            vine(x+5,rng.randrange(4,31),rng.randrange(30,72),i)
    # Floor outline follows the collision ellipse, with several irregular
    # annual rings and natural splits in the heartwood.
    for j in range(-6,7):
        for k in range(-4,5):
            x=88*k+(j%2)*44
            if x*x+(44*j)**2<272**2:plate('floor2'+str(rng.randrange(8)),320+x,213+j*22)
    def arc(t,r):
        pulse=1.+.022*sin(t*3+.019*r)+.016*sin(9*t+r*.022)+.012*sin(14*t)
        return round(320+r*cos(t)*pulse),round(191+r*sin(t)*pulse*.5)
    if boss:
        for r in range(218,1,-1):
            hue=['31252a','392729','412d30','402c2c','4e3331','4b322e','573a30','483332','412d2b'][r%9]
            if r%47==0:hue='241d28'
            poly([arc(k*pi/90,r) for k in range(180)],hue)
        for i in range(240):
            t=rng.random()*2*pi;r=rng.randrange(14,214)
            stroke([arc(t+j*.024,r+j*.24) for j in range(rng.randrange(2,8))],rng.choice(['734432','32222a','603633']))
        for i in [1,6,9,15,20,24,29]:
            t=i*.21
            for k in range(13):
                r=218-7*k
                nxt=t+rng.uniform(-.05,.05)
                line(arc(t,r),arc(nxt,r-7),'211d29',3 if k<4 else 1)
                t=nxt
    for r in [68,72,158,164,209]:
        stroke([arc(j*pi/96,r) for j in range(193)],'947044' if boss else '30806a')
    for i in range(16):
        t=i*pi/8
        u,v=arc(t,161)
        gem(u,v,7,4,'201f29');gem(u,v,5,3,'a07541');gem(u,v,3,2,'a5e387')
        if i%2==0:
            stroke([arc(t-.32,61),arc(t,15),arc(t+.32,61)],'776042' if boss else '2b715e')
    for i in range(24):
        a=pi+i*pi/23
        x=320+round(249*cos(a))
        y=191+round(118*sin(a))
        plate('wall2'+str(rng.randrange(8)),x,y+10)
    # Hang the platform above a curtain of knotted roots. Floor tiles
    # beyond the play area disappear into the edge of the tree.
    for y in range(192,360):
        x=round(255*math.sqrt(max(0,1-((y-191)/128)**2)))
        for start in [0,320+x]:box(start,y,320-x,1,'071321')
    for i in range(42):
        a=(i+.15)*pi/42
        x,y=arc(a,247)
        s=rng.randint(-12,12)
        root([(x,y,7),(x+s,y+16,9),(x+2*s,y+48,3),(x,y+83,1)],i%3,.48)
        vine(x+s,y+8,rng.randint(19,57),i)
    # Branches curl around a luminous pool of sap above the throne.
    for side in [-1,1]:
        def reach(points,shade,light=1):
            root([(320+x*side,y,w) for x,y,w in points],shade,light)
        reach([(300,250,4),(293,177,20),(255,112,29),(218,89,31),
               (209,21,32),(172,-30,16)],1)
        reach([(297,206,1),(248,159,13),(265,82,20),(198,52,15),
               (139,43,12),(97,63,6),(102,77,2)],0)
        reach([(204,121,1),(247,114,11),(211,65,17),(161,36,13),
               (105,33,10),(69,49,7),(40,37,2)],2)
        reach([(45,-30,15),(61,15,14),(42,43,13),(25,76,6),(5,81,1)],1)
        reach([(4,-30,8),(16,14,9),(30,45,6),(14,58,4),(12,46,.1)],2)
        for off,y in [(284,180),(257,129),(225,89),(201,59),(153,26),(94,46),(40,46)]:
            x=320+side*off
            moss(x,y,18,1)
            fern(x,y,21,0)
            vine(x-side*10,y,rng.randint(14,35),y)
            for k in [0,8,15]:cup(x+side*k,y+8,rng.randint(3,8),aqua if y%2==0 else flame)
    for w,c in [(18,'141b2a'),(13,'15413f'),(10,'307254'),(7,'7fc671'),(4,'fae67b')]:
        gem(320,34,w,w*1.75,c)
    for i in range(25):
        a=i*pi/24
        x,y=arc(a,243)
        if abs(x-320)<38:continue
        root([(x-24,y+1,3),(x-9,y-2,8),(x+12,y+3,6),(x+28,y-4,1)],i%3,.81)
        moss(x,y,13,i%2)
        if i%2==0:fern(x,y+5,rng.randint(12,22),i%2)
        if i%3==0:cup(x+7,y+1,7,aqua if i%2 else flame)
    if not boss:
        for side in [-1,1]:
            for off,y,l in [(297,54,45),(255,120,47),(219,65,41),(177,36,26),(82,32,39)]:
                x=320+off*side
                for i in range(6):
                    wisteria(x+rng.randint(-14,14),y-4,rng.randrange(l//2,l+4))
                bloom(x,y-3,rng.randint(13,23))
                bloom(x+side*17,y+3,9)
            for j in range(5):
                x,y=arc(.22+j*.235 if side==1 else pi-.22-j*.235,245)
                bloom(x,y,9+j%2*5)
                wisteria(x+10,y+3,26)
        bloom(320,32,35)
    px.im.save('art/'+('briar' if boss else 'vault2')+'.png')
