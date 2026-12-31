"""Paint the space behind each platform at atlas build time."""
from math import sin, cos, pi
from random import Random
from pixel import box, dot, gem, line, oval, poly, stroke, tint
from terrain import facets, prism


def chain(x, y, length, shade, shine):
    for j in range(y,y+length,8):
        oval(x,j,3,5,'0a0a18')
        oval(x,j,2,4,shade)
        oval(x,j,1,3,'0a0a18')
        box(x-2,j-2,1,3,shine)
        box(x,j+2,1,5,shine)


def arcade(r,x,y,lit):
    # Ribbed, pointed arch with leaded lancet windows in the keep.
    for w,c in [(41,'0e0d1d'),(39,'2e2b41'),(36,'17162a'),(33,'373044'),(31,'131325')]:
        pts=[(x-w,y+192),(x-w,y+w),(x-4*w//5,y+w//2),(x,y+34-w),
             (x+4*w//5,y+w//2),(x+w,y+w),(x+w,y+192)]
        poly(pts,c)
    if lit:
        for u in [-1,1]:
            v=x+u*13
            poly([(v,y+24),(v+10,y+41),(v+10,y+109),
                  (v-10,y+109),(v-10,y+41)],'463456')
            for j in range(5):
                k=y+39+j*15
                gem(v,k,9,12,'20142e')
                gem(v,k,7,10,'81424e' if j%2 else '38467b')
                gem(v,k,4,7,'bd694b' if j%2 else '4978a0')
                gem(v,k,2,3,'e3ab6a' if j%2 else '9bbed2')
            box(v-10,y+49,1,61,'ab774e')
            box(v-12,y+109,24,2,'906246')
    else:
        for j in range(8):
            a=r.randrange(-24,24)
            v=y+20+abs(a)
            for k in range(r.randrange(6,21)):
                a+=r.randint(-1,1)
                gem(x+a,v+k*2,2,3,r.choice(['18323c','24444b','2e5052']))
    for side in [-1,1]:
        v=x+side*40
        for j in range(12):
            t=y+39+j*15
            box(v-9,t,18,14,'252438')
            box(v-9,t,18,2,'443a4b')
            box(v-5,t,4,14,'302c40')
            box(v+5,t,4,14,'19182d')
            box(v+r.randrange(-8,5),t+6,3,1,'433947')
        for i,w in enumerate([15,13,11,10]):
            box(v-w,y+27+i*3,w*2,3,['564459','1b192e','453b54','2b263a'][i])


def woods(r):
    # Pines in three layers of moonlit mist.
    for y in range(360):
        box(0,y,640,1,tint('2a5365',.25+.58*sin(y*pi/347)))
    for x in range(220):
        dot(r.randrange(640),r.randrange(115),r.choice(['609587','325c69']))
    oval(102,40,23,23,'699593')
    oval(109,34,23,23,'132739')
    for i,c in enumerate(['1c3e4e','122a3b','0b1b2a']):
        for x in range(-27,660,14+i*7):
            y=r.randint(3,79)+int(36*sin(x*.024+i*2))
            w=9+i*6
            box(x-3,y+10,7,255,c)
            for j in range(8):
                h=y+j*18
                a=w+j
                poly([(x,h-4),(x+a,h+45),(x,h+36),(x-a,h+45)],c)
        for j in range(120):
            u,v=r.randrange(640),r.randrange(207,361)
            oval(u,v,r.randrange(6,28),r.randrange(5,16),c)
    for side in [-1,1]:
        for i in range(8):
            x=320+side*r.randrange(55,327)
            v=r.randrange(240,360)
            for j in range(5):
                h=v+r.randrange(-10,10)
                gem(x+r.randrange(-24,24),h,12,5,r.choice(['122434','153139','1c3a3d']))
        for i in range(37):
            dot(320+side*r.randrange(200,320),r.randrange(330),'a7ce8f')


def depth(lv):
    r=Random(313+lv)
    if lv==4:
        woods(r)
        return
    if lv==0:
        # Deep columns with crystal needles along the lip of the gorge.
        for k in range(3):
            for x in range(-4,660,10+6*k):
                y=r.randrange(8,123)+k*38
                w=r.randrange(8,24)
                shade=tint('3d3158',.72-k*.13)
                poly([(x-w,-10),(x+w,-10),(x+5,y-21),(x,y)],shade)
                poly([(x-w,-10),(x,-10),(x,y)],tint(shade,.7))
        for x in range(3,647,22):
            prism(x,r.randrange(84,153),r.randrange(35,82),r.randrange(4,10),r.randrange(-15,15),x%3==0)
    else:
        for x in range(0,641,80):
            arcade(r,x,r.randint(-25,11) if lv==1 else -15,lv==3)
        for x in [25,135,516,615]:
            chain(x,-6,129,'554259','946556')
    for j in range(3):
        for x in range(-30,671,21):
            y=217+56*j+r.randrange(-17,20)
            facets(r,x,y,r.randrange(18,40),r.randrange(24,62),
                   tint(['403259','314051','','462d3f'][lv],.73-.14*j))


def bastion(arena=False, corridor=False):
    r=Random(198+int(arena))
    for side in [-1,1]:
        for i in range(5):
            x=320+side*(112+i*48)
            chain(x,-4,r.randint(13,22)+i*13,'433849','71535b')
        for j in range(56):
            x=320+side*r.randint(125,320)
            y=r.randrange(420)-20
            facets(r,x,y,r.randrange(16,32),r.randrange(14,32),
                   r.choice(['19182b','111328','221f35']))
        if arena or corridor:
            for i in range(9):
                x=320+side*r.randint(126,310)
                y=r.randrange(36,355)
                facets(r,x,y+9,20,15,'393454')
                for d in [0,-1,1]:
                    prism(x+6*d,y+5*abs(d),r.randint(19,39)-10*abs(d),4,8*d,i%3==0)
                facets(r,x-3,y+6,10,5,'4a4167')


def inlay(arena):
    # Gold and enamel tesserae follow the perspective of the old compass.
    radius=122 if arena else 80
    for i in range(64):
        a=i*pi/32
        def at(dist, offset=0):
            return round(320+cos(a+offset)*dist),round(191+sin(a+offset)*dist*.5)
        if not arena and abs(cos(a))<.2:continue
        line(at(213),at(219),'17192f')
        if i%4==0:
            for w,h,c in [(13,7,'171728'),(11,5,'967151'),(8,4,'203448'),(4,2,'66c2bd')]:
                gem(*at(216),w,h,c)
        elif i%2==0:gem(*at(216),3,1,'ba8d63')
        if i%8==0:
            stroke([at(radius+2,-.08),at(radius+16),at(radius+2,.08)],'151427',3)
            stroke([at(radius+2,-.08),at(radius+16),at(radius+2,.08)],'b68262')
            gem(*at(radius+8),4,2,'4d9caa')
        if i%2==1:
            stroke([at(radius-27,-.055),at(radius-25),at(radius-27,.055)],'675060')
            line(at(radius-31),at(radius-39),'5c495e')
