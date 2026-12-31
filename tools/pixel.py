"""Draw Lanternfall's original pixel sprites, floor and masonry from source primitives."""
from PIL import Image, ImageDraw, ImageColor
import random, math
from math import sin,cos,pi
random.seed(83)
r=random.randrange
pick=random.choice
def rgb(c):
    return ImageColor.getrgb('#'+c) if isinstance(c,str) else c
def tint(c,v):
    return tuple(min(255,max(0,int(i*v))) for i in rgb(c))
def canvas(w,h,c=None):
    global im,d
    im=Image.new('RGBA',(w,h),rgb(c) if c else (0,0,0,0))
    d=ImageDraw.Draw(im)
def box(x,y,w,h,c):
    d.rectangle((x,y,x+w-1,y+h-1),rgb(c))
def oval(x,y,w,h,c):
    d.ellipse((x-w,y-h,x+w,y+h),rgb(c))
def line(a,b,c,w=1):d.line((a,b),rgb(c),w)
def poly(ps,c):d.polygon(ps,rgb(c))
def dot(x,y,c):d.point((x,y),rgb(c))
def stroke(ps,c,w=1):d.line(ps,rgb(c),w)
def gem(x,y,w,h,c):poly([(x-w,y),(x,y-h),(x+w,y),(x,y+h)],c)
def pixelgrid(rows,pal,x=0,y=0,scale=1):
    for j,row in enumerate(rows.split()):
        for i,k in enumerate(row):
            if k in pal:box(x+i*scale,y+j*scale,scale,scale,pal[k])
atlas=Image.new('RGBA',(1024,2048))
ax=ay=ah=0
rects={}
def sprite(key):
    global ax,ay,ah
    from terrain import terrain_detail
    terrain_detail(key)
    if ax+im.width>1024:ax=0;ay+=ah+2;ah=0
    atlas.paste(im,(ax,ay))
    rects[key]=(ax,ay,im.width,im.height)
    ax+=im.width+2;ah=max(ah,im.height)
ink='0d0d1b'; coal='181629';deep='272339';slate='444460';light='757997'
gold='db8b39';honey='ffcc66';pale='fff1a6';rust='8c4832';red='da3e35'
teal='26b6b1';mint='83f5dc';sea='24607a'
def metal(x,y,w,h,col,hi,lo):
    box(x,y,w,h,lo);box(x,y,w-1,h-1,col);box(x,y,w-1,1,hi)
    # Short specular edge, recessed lower face, and rivets on broad fittings.
    if w>=5 and h>=4:
        box(x+1,y+1,1,h-2,tint(col,1.22))
        box(x+w-2,y+1,1,h-2,tint(col,.65))
        box(x+1,y+h-2,w-2,1,tint(col,.73))
        dot(x+1,y+1,hi)
        if w>=10:
            box(x+2,y+1,2,1,tint(col,1.16))
            for u in [x+2,x+w-4]:
                dot(u,y+2,lo);dot(u,y+1,hi)
def chip(x,y,col):
    box(x,y,3,2,tint(col,.55));box(x,y,2,1,col)
def vine(x,y,n):
    for j in range(n):
        if not r(5):x+=pick([-1,1])
        dot(x,y+j,'202839')
        if j%3==0:
            a=pick([1,-1]); col=pick(['41755e','285253','40605a','32464b'])
            poly([(x,y+j),(x+4*a,y+j-1),(x+a,y+j+3)],col);dot(x+a,y+j,tint(col,1.4))
def stone(x,y,w,h,c):
    box(x,y,w,h,ink)
    box(x+1,y+1,w-2,h-1,tint(c,.65))
    box(x+1,y+1,w-2,h-2,c)
    box(x+2,y+1,w-4,1,tint(c,1.36))
    box(x+1,y+2,1,h-4,tint(c,1.19))
    for i in range(w*h//22):
        a=x+r(2,w-2);b=y+r(2,h-1)
        box(a,b,r(1,3),1,tint(c,pick([.8,1.12,.92])))
    if r(2):box(x+w-3,y+1,2,1,tint(c,.7))
def pillar(x,y,h):
    for i in range(0,h,9):stone(x-8,y-i-10,17,10,pick([slate,'41415e','393851']))
    for dy,w,hh in [(0,23,6),(-5,19,5),(-h,21,6),(-h-5,25,6)]:
        stone(x-w//2,y+dy-hh,w,hh,'595976')
    for a in [-6,5]:box(x+a,y-h,2,h-10,'2b2b44')
def flag(x,y,col):
    def body(w,h,col):
        poly([(x-w,y),(x+w,y),(x+w,y+h),(x,y+h+8),(x-w,y+h)],col)
    body(13,37,ink);body(12,36,rust);body(11,35,honey);body(10,34,col)
    for a in [-8,7]:
        box(x+a,y+2,2,31,tint(col,.67));box(x+a,y+30,2,4,gold)
    for i in range(5):
        box(x+r(-6,6),y+2,1,r(1,24),tint(col,1.16))
    gem(x,y+21,6,11,gold);gem(x,y+20,5,10,honey);gem(x,y+20,4,7,col)
    gem(x,y+20,2,4,pale)
    for a in [-1,1]:
        line((x+a*6,y+14),(x+a*4,y+16),honey)
        box(x+a*6,y+23,1,2,honey)
    metal(x-16,y,33,3,gold,honey,rust)
    for a in [-16,16]:oval(x+a,y+1,2,2,rust);gem(x+a,y,2,2,honey)
def arch(opened,lock=False,shop=False,boss=False):
    canvas(76,78)
    x=38;y=36
    for w,c in [(35,ink),(33,'292535'),(30,slate),(25,ink),(22,'150f1a')]:
        oval(x,y,w,w,c);box(x-w,y,w*2+1,35,c)
    for a in [-1,1]:
        for i in range(4):stone(x+a*29-6,35+i*9,13,10,pick(['55506b','595775','68657d']))
        stone(x+a*29-8,33,17,6,light)
        stone(x+a*29-8,66,17,7,slate)
    for i in range(13):
        ang=pi/13
        def p(j,r):return (round(x-r*cos(j*ang)),round(y-r*sin(j*ang)))
        c=pick(['514f6a','5c5e76','646580','706d83'])
        if i==6:c='91839a'
        poly([p(i,22),p(i,34),p(i+1,34),p(i+1,22)],ink)
        poly([p(i+.07,24),p(i+.07,33),p(i+.94,33),p(i+.94,24)],c)
        line(p(i+.16,32),p(i+.88,32),tint(c,1.38),2)
        line(p(i+.1,26),p(i+.1,32),tint(c,1.18))
        dot(*p(i+.6,27),tint(c,.8))
    gem(x,8,6,8,ink);gem(x,8,5,7,rust);gem(x,7,4,6,honey);gem(x,7,2,4,red if boss else teal);dot(x,5,pale)
    if opened:
        for i in range(6):
            c=['251a24','492832','773b2d','a5552e','e48634','ffc358'][i] if shop else ['131323','181626','1c1c33','252544','343753','595976'][i]
            box(x-21,41+i*5,43,29-i*5,c)
            box(x-20,40+i*5,41,1,tint(c,1.45))
        if shop:
            for a in [-1,1]:
                for h in range(4):box(x+a*20,33+h*8,2,7,'ae5836')
    else:
        for i in range(10):
            a=i*4-20;top=int(36-math.sqrt(20**2-(a+2)**2))
            col=pick(['743a2e','87452e','66322e','87432e'])
            if boss:col='582238'
            box(x+a,top,4,69-top,'301d28');box(x+a,top+1,3,68-top,col)
            box(x+a,top+2,1,65-top,tint(col,1.4))
            box(x+a+2,top+6,1,r(4,15),tint(col,.7))
        for a in [-1,1]:
            for j in [34,57]:
                u=x-21 if a<0 else x+4
                box(u,j-1,18,7,ink);metal(u,j,18,4,slate,light,coal)
                for b in [2,13]:box(u+b,j+1,2,2,gold);dot(u+b,j+1,honey)
        box(x-1,17,2,52,ink)
        if lock:
            for a in [-1,1]:
                for i in range(6):
                    u=x+a*(20-i*4);v=38+i*2
                    oval(u,v,4,3,ink);oval(u,v,3,2,'aaa6a4');oval(u,v,2,1,deep);dot(u,v-2,'fff3cd')
            for w,c in [(7,ink),(5,honey),(3,ink)]:oval(x,41,w,w,c)
            box(x-9,42,19,17,ink);metal(x-8,43,17,14,gold,pale,rust);box(x-6,44,13,10,honey)
            oval(x,48,2,2,ink);box(x-1,49,3,4,ink)
        else:
            for a in [-1,1]:
                oval(x+5*a,47,4,5,ink);oval(x+5*a,47,3,4,gold);oval(x+5*a,47,2,3,coal)
                box(x+5*a-1,42,3,3,honey)
    for i in range(2):stone(14-i*4,69+i*4,49+i*8,5,'5f5870')
for key,args in [('north',(False,True)),('south',(False,)),('open',(True,)),('lit',(True,False,True)),('gate',(False,False,False,True))]:
    arch(*args);sprite(key)
def plate(key,x,y):
    ax,ay,w,h=rects[key];im.alpha_composite(atlas.crop((ax,ay,ax+w,ay+h)),(x-w//2,y-h))
def flagstone(x,y,w,h,c):
    gem(x,y,w,h,'181727')
    gem(x,y,w-2,h-1,tint(c,.72))
    gem(x,y-1,w-3,h-2,c)
    stroke([(x-w+3,y-1),(x,y-h+1),(x+w-4,y-2)],tint(c,1.24))
    for i in range(w*h//24):
        u=r(-w+2,w-1);v=r(-h+1,h)
        if abs(u/w)+abs(v/h)<.72:box(x+u,y+v,r(1,4),1,tint(c,pick([.85,.94,1.11])))
    # Small seams, chipped corners and veins in the paving.
    for a in [-1,1]:
        line((x+a*(w-5),y+1),(x+a*5,y+h-4),tint(c,.77))
    if (x*7+y)%5<2:
        line((x-w+7,y-1),(x-w+10,y-3),tint(c,1.25))
        dot(x-w+10,y-2,tint(c,.72))
        chip(x+3,y+2,tint(c,1.14))
    if not r(5):stroke([(x+3,y-h+3),(x-1,y-4),(x+2,y-2),(x-1,y)],tint(c,.66))
def disc(x,y,rad,palette):
    for i,col in palette:oval(x,y,rad-i,(rad-i)//2,col)
def dial(cx,cy,rad):
    disc(cx,cy+3,rad,[(0,ink),(2,slate)])
    disc(cx,cy,rad,[(0,ink),(2,'837379'),(4,'45445c'),(8,coal),(10,rust),(11,honey),(12,'173346'),(17,'226072'),(19,gold),(20,coal),(22,'35334e')])
    for i in range(64):
        a=i*pi/32
        def ray(b,s):return round(cx+cos(b)*s),round(cy+sin(b)*s*.5)
        line(ray(a,rad-2),ray(a,rad-9),coal)
        if i%2==0:gem(*ray(a,rad-15),2 if i%4 else 4,1 if i%4 else 2,teal if i%4 else honey)
    for i in range(16):
        a=i*pi/8
        line(ray(a,6),ray(a,rad-23),deep)
        if i%2:continue
        pt=ray(a,rad-(13 if i%4==0 else 26))
        poly([(cx,cy),ray(a-.65,14),pt,ray(a+.65,14)],'936045')
        poly([(cx,cy),ray(a-.65,14),pt],'e1a65d')
    disc(cx,cy,12,[(0,coal),(2,gold),(3,'15485d'),(6,teal)])
def chamber(arena=False):
    canvas(640,360,'080916')
    cx=320;cy=191;rx=236;ry=116
    for i in range(500):
        x=r(640);y=r(360);col=pick(['0d0d1e','0d0d1e','111126'])
        gem(x,y,r(3,30),r(3,24),col)
    for i in range(72):
        x=cx+round(265*cos(i*pi/36));y=cy+round(135*sin(i*pi/36))
        for j in range(r(2,7)):stone(x+r(-30,30),y+r(-60,38),r(10,24),r(7,13),'19192b')
    import backdrop
    backdrop.bastion(arena)
    def ring(back):
        n=40
        def p(t,offset,z):
            a=(t/n+(1 if back else 0))*pi
            return round(cx+(rx+offset)*cos(a)),round(cy+(ry+offset*.5)*sin(a)-z)
        for row in range(6 if back else 3):
            z=row*9 if back else row*9-22
            for i in range(-1,n+1):
                u=max(0,i+row%2*.5);v=min(n,i+1+row%2*.5)
                if u>=v:continue
                k=0 if back else 22
                col=pick(['393854','43415a','393650','3a3851','444562','48455e'])
                col=tint(col,(.75+row*.065) if back else .58)
                poly([p(u,k,z),p(v,k,z),p(v,k,z+9),p(u,k,z+9)],ink)
                poly([p(u+.042,k,z+2),p(v-.035,k,z+2),p(v-.035,k,z+8),p(u+.042,k,z+8)],col)
                line(p(u+.075,k,z+8),p(v-.054,k,z+8),tint(col,1.45))
                for j in range(6):box(*p(random.uniform(u,v),k,z+r(2,7)),r(1,3),1,tint(col,pick([.84,1.14])))
        z=54 if back else 6
        for i in range(n):
            a=i+.04;b=i+.96;col=pick(['5e5c78','575673','64647d','61617c'])
            poly([p(i,0,z),p(i+1,0,z),p(i+1,23,z),p(i,23,z)],ink)
            poly([p(a,1,z),p(b,1,z),p(b,21,z),p(a,21,z)],col)
            line(p(a,1,z),p(b,1,z),tint(col,1.48))
            line(p(a,20,z),p(b,20,z),tint(col,.8))
            for j in range(5):box(*p(random.uniform(a,b),r(3,19),z),2,1,tint(col,pick([.75,1.1])))
    ring(True)
    bg=im
    canvas(640,360,'12111f')
    for j in range(-12,13):
        for i in range(-7,8):
            c=pick(['393853','33344d','3c3e58','424059','39394f','38374c','44405b','383950'])
            flagstone(cx+44*i+(j%2)*22,cy+j*11,22,11,c)
    for i in range(440):
        x=r(640);y=r(360);col=pick([slate,deep,'202038'])
        chip(x,y,col)
    for k,c in [(222,'211e32'),(219,'645569'),(212,'212035'),(208,'453c53')]:d.ellipse((cx-k,cy-k//2,cx+k,cy+k//2),outline=rgb(c),width=1)
    if not arena:
        for s in (-1,1):
            # Worn runners to the gates
            def mat(w,h,c):
                poly([(cx-w,cy),(cx+w,cy),(cx+w+h//7,cy+s*h),(cx-w-h//7,cy+s*h)],c)
            mat(21,119,coal);mat(19,119,'803244');mat(17,119,'d18a54');mat(15,119,'6c293d');mat(12,119,'883142')
            for u in range(47,114,11):
                gem(cx,cy+u*s,9,5,'ae5150');gem(cx,cy+u*s,6,4,'702944')
                for a in [-1,1]:gem(cx+a*(12+u//7),cy+u*s,3,2,'ca7f4d')
            for j in range(120):
                a=r(45,113);box(cx+r(-17,17),cy+s*a,r(1,4),1,pick(['6c293d','9f4245']))
    dial(cx,cy,80 if not arena else 122)
    backdrop.inlay(arena)
    mask=Image.new('L',im.size,0);ImageDraw.Draw(mask).ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=255)
    bg.paste(im,(0,0),mask)
    select(bg)
    for a in [-1,1]:
        for x in [66,148,211]:
            y=cy-round(ry*math.sqrt(1-(x/rx)**2))
            pillar(cx+x*a,y+4,54)
        for x in ([105,181] if arena else [124,195]):
            y=cy-round(ry*math.sqrt(1-(x/rx)**2))
            flag(cx+x*a,y-53,'197081' if not arena else '8d3042')
        for x in [35,48,138,165,194,220]:
            y=cy-round(ry*math.sqrt(1-(x/rx)**2))
            for j in range(4):vine(cx+x*a+r(-5,6),y-57,r(8,29))
        for i in range(26):
            p=random.uniform(-1.15,1.24)
            x=cx+round(a*cos(p)*r(191,232));y=cy+round(sin(p)*r(96,115))
            for j in range(4):chip(x+r(-4,4),y+r(-2,3),pick([slate,deep,light]))
    room=im
    canvas(640,360)
    ring(False)
    for a in [-1,1]:
        for x in [80,167,222]:
            y=cy+round(ry*math.sqrt(1-(x/rx)**2))
            pillar(cx+x*a,y+23,34)
        for i in range(12):
            x=r(45,220);y=cy+round(ry*math.sqrt(1-(x/rx)**2))
            for j in range(3):vine(cx+x*a+r(-5,6),y-4,r(9,36))
    base='art/'+('arena' if arena else 'hall')
    room.save(base+'.png')
    im.save(base+'_front.png')
def select(image):
    global im,d
    im=image;d=ImageDraw.Draw(im)
chamber();chamber(True)
def passage():
    import backdrop
    canvas(640,360,'090915')
    backdrop.bastion(corridor=True)
    scenery=im.copy()
    for j in range(-2,36):
        for i in range(-2,3):
            flagstone(320+i*44+(j%2)*22,j*11,22,11,pick(['373950','42405c','393950','3f3e56']))
    im.paste(scenery.crop((0,0,214,360)),(0,0))
    im.paste(scenery.crop((426,0,640,360)),(426,0))
    for a in [-1,1]:
        for z,c in [(54,'222237'),(60,'1c182c'),(65,'0e0c18')]:
            box(320+z if a>0 else 214,0,106-z,360,c)
        for j in range(-1,33):
            for t in range(3):
                x=320+a*(67+t*15)
                k=pick(['514f6a','5c5e76','646580','706d83'])
                stone(x-8,12*j+t%2*6,16,13,tint(k,[1,.68,.42][t]))
        for y in range(4,390,56):
            x=320+a*70
            pillar(x,y+12,18)
            if y%3==0:
                for j in range(7):vine(x+r(-11,12),y-6,r(7,28))
    im.save('art/passage.png')
passage()
# Characters. The same skeleton carries the sword, cloak and lantern through each step.
steel='93acc3';silver='d8e4e2'
def knight(frame,facing,blade=0,armor=0,body=False):
    canvas(38,40)
    foot=[0,2,0,-2][frame];y=1 if frame%2==0 else 0
    for a in ([] if body else [-1,1]):
        fx=18+a*5;fy=35+a*foot
        box(fx-4,30,8,fy-26,ink);metal(fx-3,31,6,fy-28,'475479',steel,deep)
        box(fx-3,fy,7,4,ink);box(fx-2,fy,5,2,'6c7990');box(fx-2,fy,3,1,silver)
    pal={'x':ink,'o':coal,'n':'44476b','s':'7685a0','p':'abbdd0','w':'eef6f5','t':'1b606f','c':'26b8bb','l':'73f3dd','d':'962f38','r':'ed4a39','h':'ff9650','y':honey,'a':gold,'b':rust}
    if armor==1:pal.update(n='273454',s='4b6588',p='83a2b8',w='cfefff',y='a9fff5')
    if armor==2:pal.update(n='833b2d',s='c17536',p='ffbd67',w='fff2ae',y='fefcdf')
    if armor>=3:
        fabric=['73eac6','ef6848','92deff','86bd51','aa8df3','b6bace','ff9137','e99ae1','62cf9c'][armor-3]
        plate=['429788','984b55','5481be','727e4c','7553bd','687888','a94730','9a5e9c','398367'][armor-3]
        trim=['f4dfb1','ffb04d','b5ffff','fed367','f5d2ff','fac980','ffd063','fff4ce','dbfba4'][armor-3]
        pal.update(n=tint(plate,.5),s=plate,p=tint(plate,1.46),w=trim,y=trim,a=fabric,
                   d=tint(fabric,.44),r=fabric,h=trim,t=tint(fabric,.45),c=fabric,l=trim)
    rows='''
    ..........xxxxxx........
    .......xxxrrrrhrxx......
    ....xxxdrrhhrrrrdrx.....
    ...xdrhrrrddxxxxrdrx....
    ..xrhrrddxxoyyoxxddx....
    .xrrdxxxxnnsyyssnxxx....
    .xrdxxnssppsyypppsnx....
    xddxxnsspwpsyypppssnx...
    xdx.xnspwwpsyypppssnx...
    xx.xnnspwppsyyppppssnx..
    ...xnssppppsyysspsssnx..
    ..xnsppwwwwpyyppppppssx.
    ..xnspppssssaasssssspox.
    ..xnnnnnnnnsyyssnnnnnnx.
    ...xsnnoxxxxbbxxxxoonsx.
    ...xpsnoxxylxxoxylxxnpx.
    ...xpsnoxxylxxxxylxxnpx.
    ...xpsnoxxxxxxsxxxxonpx.
    ...xnssnoooonpsnooonsnx.
    ....xnsppssnpspnssspnx..
    ...xxttnnpsssssssnnttx..
    .xxcllccttttttttttcclx..
    xctttcclllllllllllccctx.
    xtcxxxxttcccccccccttxxx.
    xx.xpppnxxtttttttxxnpppx
    ..xpwpssxsspppppssxspwpx
    ..xnssnoxnsssssssnxnsnsx
    ...xnnnxonssppsssnoxnnx.
    ....xx.xbbbbayabbbbx.x..
    .......xbbbbyyybbbbx....
    ......xtttnnabaonnttx...
    ......xcttxnnonnnxtcx...
    ......xxxx.xxxxx.xxxx...
    '''.split()
    if body:
        for k in range(24,29):rows[k]='.......'+rows[k][7:18]
    if facing:
        # A domed rear shell with a ridge, overlapping neck lames and rivets.
        rows[6:21]=[
            '.xrdxxnsspyysspppsnx....','xddxxnspwwyypppppssnx...',
            'xdx.xnspwwyypppppssnx...','xx.xnnspwpyyppppsssnx...',
            '...xnspwppyyppppsssnx...','..xnspwpppyyppppsspsnx..',
            '..xnssppppyyppppsspsnx..','..xnnsspppoopppsspsnnx..',
            '...xnsnsspyypssssnssnx..','...xnsynssyyssnssyssnx..',
            '...xnnnnssssssssnnnnnx..','...xnsppnnnnnnnnppssnx..',
            '....xnssppppppppssnnx...','....xxnnssssssssnnxx....',
            '.....xttnnnnnnnnttx.....']
    pixelgrid(' '.join(rows),pal,6,y)
    if facing:
        fabric=pal['c']
        trim=pal['y']
        for a in [-1,1]:
            line((18+a*5,y+9),(18+a*7,y+14),pal['s'])
            dot(18+a*7,y+15,trim)
        # Differently lacquered crests and capes identify each set from behind.
        gem(18,y+12,3,4,pal['n']);gem(18,y+12,2,3,trim);gem(18,y+12,1,2,fabric)
        poly([(11,y+22),(25,y+22),(27,y+34),(18,y+36),(10,y+34)],ink)
        poly([(12,y+23),(24,y+23),(25,y+33),(18,y+35),(11,y+33)],tint(fabric,.65))
        for u in [13,16,21,23]:line((u,y+24),(u+(u-18)//4,y+32),fabric)
        gem(18,y+28,3,4,trim);gem(18,y+28,1,2,pal['n'])
    if armor>=3:
        if facing:
            metal(12,y+23,13,10,tint(fabric,.67),fabric,ink)
            gem(18,y+28,4,4,trim);gem(18,y+28,2,3,plate)
        for a in [-1,1]:
            u=19+a*9
            if armor in [4,8,9]:
                poly([(u-3*a,10+y),(u+5*a,y+1),(u+5*a,10+y),(u,14+y)],ink)
                poly([(u-2*a,10+y),(u+4*a,y+4),(u+3*a,10+y),(u,12+y)],trim)
                line((u,11+y),(u+3*a,8+y),gold)
            elif armor in [3,5,7]:
                for j in range(3):
                    line((u,y+13+j*2),(u+a*(6-j),y+6+j*3),ink,4)
                    line((u,y+13+j*2),(u+a*(6-j),y+6+j*3),fabric if j==1 else trim,2)
            else:
                for j in range(3):
                    gem(u-a*j*3,y+9-j,3,5,ink);gem(u-a*j*3,y+9-j,2,4,trim)
            metal(u-3,y+23,8,5,plate,trim,ink)
            if armor in [6,8,11]:gem(u,y+24,3,4,fabric);gem(u,y+24,1,2,trim)
        gem(19,11+y,4,4,ink);gem(19,11+y,3,3,trim);gem(19,11+y,1,2,plate)
    # Visor fasteners and glints follow the armor palette on both views.
    for side in [-1,1]:
        u=18+side*8
        dot(u,y+12,pal['w']);dot(u,y+13,pal['n'])
        dot(u,y+19,pal['p'])
        if not facing:
            line((u,y+21),(u-side*5,y+22),pal['l'])
            dot(u,y+22,pal['t'])
        if armor in [1,2]:
            metal(u-2,y+23,5,5,pal['s'],pal['w'],pal['n'])
            gem(u,y+24,1,2,pal['y'])
    if not facing:
        for u in [15,17,19,21]:
            dot(u,25+y,pal['w']);dot(u+1,26+y,pal['n'])
        gem(18,y+28,2,2,pal['a']);dot(18,y+28,pal['t'])
    elif armor in [1,2,5,7,8,11]:
        for j in range(3):
            box(14+j,17+y+j,9-j*2,1,pal['s'])
            dot(15+j,17+y+j,pal['w'])
    if body:return
    # The lantern
    x=7;y=31+y
    oval(x,y-3,3,4,ink);box(x-4,y-3,9,10,ink)
    metal(x-3,y-3,7,8,gold,honey,rust);box(x-2,y,5,4,'ff9c1d');box(x-1,y,3,4,'fffad2')
    box(x-4,y+5,9,1,honey)
    if blade==-1:return
    # Blade
    poly([(28,y+2),(29,y-5),(37,y-14),(37,y-8),(31,y+2)],ink)
    poly([(29,y),(31,y-5),(36,y-11),(36,y-8),(31,y)],steel)
    line((30,y-2),(36,y-11),silver);line((26,y-3),(33,y+1),ink,4);line((26,y-3),(33,y+1),honey,2)
    box(27,y,4,4,ink);box(28,y,2,2,gold)
    if blade==1:
        line((28,y),(35,y-11),rust,3)
        line((29,y),(36,y-11),gold)
        poly([(28,y-13),(36,y-10),(37,y-13),(37,y-5),(33,y-6),(28,y-4),(26,y-8)],ink)
        poly([(28,y-12),(36,y-9),(36,y-7),(32,y-7),(29,y-5),(27,y-8)],steel)
        stroke([(28,y-11),(27,y-8),(29,y-5)],silver)
        gem(33,y-9,2,2,teal)
    if blade==2:
        line((30,y-2),(36,y-11),gold,3)
        line((30,y-2),(36,y-12),pale)
        gem(30,y-2,2,2,mint)
for a in range(2):
    for frame in range(4):
        knight(frame,a);sprite('hero'+str(a*4+frame))
knight(0,0)
icon=Image.new("RGBA",(48,48));icon.paste(im,(5,4));
def human(i,c,hi,hair,skin):
    canvas(30,34)
    pal={'x':ink,'n':deep,'s':skin,'p':tint(skin,1.19),'b':tint(skin,.65),'y':honey,'a':gold,'t':tint(c,.64),'c':c,'h':hi,'l':hair,'k':tint(hair,.63),'w':'f7e7c1'}
    pixelgrid('''
    .......xxxxxxxx....
    .....xxlllllklkxx..
    ....xllllllklklklx.
    ...xklllllllllllkx.
    ...xllllkklkllklklx
    ..xkllkkppsllkskllx
    ..xllkspppsskssskkx
    ..xlkkppsssspissklx
    ..xkksppssssspssskx
    ..xkksxxssssssxxskx
    ..xllsxxssssssxxblx
    ..xklspssspbsssskkx
    ..xklksssssssssbklx
    ..xkkkbsssssssbbkkx
    ...xxxttbbbbbttxxx.
    ...xhhhhtttttthhhx.
    ..xhcccchhyyhhccchx
    .xhccctcctaatcctccx
    .xhcctxcctyyccctxctx
    .xtcttxcttccttcxxttx
    .xxttxxttttttttxxttx
    .xssbxxnaaayyaanxsbx
    .xsbxxccctnnntccxxsx
    ..xxxhccttnnntcccx..
    ....xhccttnnntcctx..
    ...xhccttnnnnntcctx.
    ...xhhhaaayyaaahhhx.
    ....xxxxxxxxxxxxxx..
    .....xnnnx...xnnnx..
    .....xxxxx...xxxxx..
    '''.replace('i','s'),pal,4,4)
    # Braided edging, brow, cheek and locks of hair at portrait scale.
    for u in [7,9,13,17,20]:
        line((u,8),(u+1,6),tint(hair,1.26))
    for u in [10,18]:
        box(u,12,2,1,tint(hair,.64))
        dot(u,13,'eee1b0')
        box(u,15,2,1,tint(skin,.86))
    dot(14,15,tint(skin,1.22))
    box(14,16,2,1,tint(skin,.66))
    for u in [10,18]:
        line((u,27),(u-1,30),tint(c,1.31))
        dot(u,29,honey)
    for u in [10,13,17,20]:
        dot(u,24,hi);dot(u,25,tint(c,.51))
    if i==0:
        for w,h,col in [(11,10,ink),(10,9,c),(8,8,hi),(7,7,tint(c,.85))]:
            d.pieslice([15-w,13-h,15+w,13+h],180,360,rgb(col))
        gem(15,9,3,4,gold);gem(15,9,2,2,pale)
        poly([(10,16),(14,19),(20,16),(19,21),(15,25),(11,22)],hair)
        line((12,18),(15,22),silver)
        box(6,11,2,10,hair);box(22,11,2,10,hair)
        box(3,12,2,20,rust);gem(4,10,4,6,gold);gem(4,10,3,4,teal);gem(4,9,2,2,mint)
    if i in [1,3,5]:
        for j in range(4):oval(8+j%2,16+3*j,2,2,hair);dot(7,15+3*j,tint(hair,1.5))
        box(7,25,4,2,gold)
    if i==1:
        box(8,9,15,2,rust);box(8,9,15,1,gold)
        gem(17,9,2,3,honey)
        for a in [6,22]:stone(a,20,6,6,'687994')
        poly([(23,24),(29,23),(29,29),(25,32),(22,28)],ink)
        gem(26,27,3,4,gold);gem(26,26,2,3,c)
for i,cs in enumerate([('7356aa','b997e6',silver,'d69768'),('24806e','60c891','d55535','eca36a'),('a44434','eb7050','875346','d69768'),('3a80ad','65def4','f2b953','f6c58e'),('346477','63b5ad','d2b491','9f5e46'),('964052','d57e92','814534','dc9866')]):
    human(i,*cs);sprite('npc'+str(i))
# Creatures
for i,(c,hi,e) in enumerate([('767893','dad5be','ff4845'),('177681','69e6da','ffdd6f'),('536d3b','b2d75b','ffe162'),('935335','f1b763','ff3b1f'),('512d63','986aa3','ff7989')]):
    for a in range(2):
        canvas(32,30)
        pal={'x':ink,'d':tint(c,.54),'c':c,'h':hi,'g':e,'w':pale,'b':'8c3d3f','r':'d54b40'}
        if i==0 or i==3:
            pixelgrid('''
            ......xxxxxxxxx......
            ....xxchhhhccccxx....
            ...xchhhhhhhhcccdx...
            ...xhhhhhchhccccdx...
            ..xchhhhhhhcccccddx..
            ..xchhhhhhhhhcccddx..
            ..xchhhchhhchhhcddx..
            ..xchxxxxhcchxxxxdx..
            ..xchxxggxchxggxxcx..
            ..xchxxggxchxggxxcx..
            ..xchhxxchxchcxxccx..
            ...xxhhhcxxxhccdxx...
            .....xhchhhhcchx.....
            ....xxhxhxhxhxcxx....
            ...xrrxxxxxxxxrrrx...
            ...xbbbrrrrrrbbbbx...
            ..xchccbbbbbbbcchcx..
            .xhhcdxchhhhccxdchhx.
            .xdcdxxdxxxxcdxxdcdx.
            ..xhxxchhchhcccxhx...
            .xcxcxxddddddxxxcx...
            .xhchxdddbbdddxhcx...
            ..xx..xxxxxxxx.xx....
            ''',pal,4,2-a)
            for u,b in [(10,1),(17,-1)]:box(u+a*b,24,5,5,ink);box(u+1+a*b,25,2,3,hi)

            if i==3:gem(15,6,5,6,rust);gem(15,6,3,4,honey)
        elif i==1 or i==4:
            y=a*3
            for s in [-1,1]:
                poly([(15,y+10),(15+s*14,3+a*14),(15+s*15,14+a*6),(15+s*8,y+18),(15,y+20)],ink)
                poly([(15,y+11),(15+s*13,6+a*12),(15+s*13,13+a*6),(15+s*8,y+17),(15,y+18)],c)
                line((15+s*13,6+a*12),(15+s*7,y+10),hi)
            pixelgrid('''
            ..xx.......xx..
            .xhcxxxxxxxchx.
            .xchhhhhhhhhcx.
            .xdccchhhhccdx.
            xdcxxxcccxxxcdx
            xdxwggxcxgggwxx
            xdcxggxdxggxcdx
            .xdcxxcccxxcdx.
            ..xddhxxxhddx..
            ...xddhxhddx...
            ....xxxxxxx....
            ''',pal,8,9+y)
        else:
            for x in [9,21]:oval(x+a,26,4,3,ink);oval(x+a,26,3,2,rust)
            oval(15,19,9,8,ink);oval(15,19,8,7,'c1865b')
            for u in [10,17]:box(u,16,4,5,ink);box(u+1,17,2,2,e)
            for w,h,k in [(15,13,ink),(14,12,c),(12,11,hi)]:
                d.pieslice((15-w,16-h-a,15+w,16+h-a),180,360,rgb(k))
            for u,v in [(9,10),(15,6),(23,12)]:oval(u,v-a,2,2,'f7f2ad')
        sprite('mob%d%d'%(i,a))
for i,(c,h,e) in enumerate([('514366','9180a2','59ffdf'),('2c735c','89c258','85ffbf'),('a3272a','fb5d24','ffdf49')]):
    canvas(86,77)
    for a in [-1,1]:
        x=43+a*13
        oval(x,69,11,7,ink);oval(x,68,9,5,c);box(x-6,65,9,2,h)
        x=43+a*29
        poly([(x-a*12,43),(x+a*8,39),(x+a*12,61),(x,70),(x-a*10,58)],ink)
        for j in range(3):
            oval(x,58-j*6,9,7,c);oval(x,56-j*6,8,5,h);oval(x,57-j*6,8,5,c)
        for j in range(3):gem(x+5*(j-1),63,2,6,gold)
    for w,k in [(23,ink),(21,c),(17,h),(15,deep)]:
        oval(43,46,w,w,k)
    for a in [-1,1]:
        for u,v in [(32,16),(22,8),(15,12)]:
            x=43+a*u
            poly([(x,v),(x-a*14,32),(x+4*a,38)],ink)
            poly([(x,v+4),(x-a*10,32),(x+2*a,34)],gold if i==0 else h)
        x=43+25*a
        for w,k in [(16,ink),(14,gold),(12,c),(9,h)]:
            oval(x,37,w,w-2,k)
        gem(x,37,7,9,c);gem(x,37,3,6,e)
        for j in range(3):line((43+16*a,48+j*5),(43,58+j*4),h,2)
    for w,k in [(18,ink),(16,h),(14,c),(11,deep)]:
        oval(43,29,w,w+1,k)
    for a in [-1,1]:
        stroke([(43,40),(43+a*14,29),(43+a*24,20),(43+a*25,7)],rust,5)
        stroke([(43,36),(43+a*14,26),(43+a*23,19),(43+a*25,7)],honey,3)
        line((43+a*9,29),(43+a*3,32),e,3)
        line((43+a*15,26),(43+a*14,42),gold,3)
    for y in [16,48]:
        gem(43,y,9,12,ink);gem(43,y,8,10,gold);gem(43,y,6,8,c);gem(43,y,4,6,e);gem(42,y-1,2,3,pale)
    if i==1:
        for a in [-1,1]:
            x=43+25*a
            stroke([(x,27),(x+8*a,16),(x+8*a,7),(x+12*a,3)],'634434',4)
            stroke([(x,26),(x+8*a,16),(x+8*a,7),(x+12*a,3)],'c99149',2)
            line((x+a*8,16),(x+a*14,12),gold,2)
            for j in range(11):
                u=x+r(1,13)*a;v=r(12,45)
                gem(u,v,4,3,pick(['417443','31825a','6a942e']))
                line((u-2,v),(u,v-2),'bedc59')
            for j in range(3):vine(x+r(-5,6),34,r(10,18))
    if i==0:
        box(31,21,25,4,'312942')
        box(31,22,24,1,gold)
        for j in [-2,-1,0,1,2]:
            box(42+4*j,34,2,7,'a29db0')
    sprite('boss%d'%i)
for a in range(4):
    canvas(18,26)
    for i in range(7):
        x=r(3,15);y=r(1,11)
        poly([(x,y),(x-3,19),(x+2,21)],pick(['f04717','c3311a','ff8922']))
    oval(9,18,6,6,'ff7021');oval(8,19,4,5,'ffda42')
    gem(r(6,11),15,3,r(5,10),'ffda42');gem(8,20,3,6,'fffcbc')
    sprite('flame'+str(a))
canvas(18,25)
# Diamond iron wall plate, rivets, bracket and a short resin torch.
gem(9,17,8,8,ink);gem(9,16,7,7,steel);gem(9,16,6,6,slate)
gem(9,17,4,5,deep)
for x in [4,13]:box(x,16,2,2,gold);dot(x,16,pale)
metal(6,5,7,15,rust,gold,coal)
metal(4,14,11,4,slate,steel,ink)
metal(1,1,16,5,slate,steel,ink)
metal(3,5,13,4,rust,gold,ink)
box(5,2,8,1,honey)
sprite('sconce')
for i in range(2):
    canvas(34,30)
    if i:metal(3,1,28,16,rust,gold,ink);box(5,4,23,10,coal)
    else:
        oval(17,15,15,10,ink);metal(2,8,31,12,'bb5930',honey,rust)
        for x in [4,26]:metal(x,8,4,12,gold,pale,rust)
    box(1,15,32,14,ink);metal(2,16,30,12,'94402a',honey,rust)
    box(3,19,28,2,'632931');box(3,23,27,1,'b3542b')
    for x in [4,26]:metal(x,16,4,12,gold,honey,rust)
    metal(13,15,8,8,gold,pale,rust);box(16,18,2,4,ink)
    if i:oval(17,16,14,3,'2e2029');box(13,16,8,1,gold)
    for u in [5,27]:
        for v in [11,17,25]:
            box(u,v,2,2,rust);dot(u,v,pale)
    for u in range(9,25,4):
        box(u,23,3,1,'6c3030');dot(u,24,'e18245')
    if not i:
        box(10,10,14,1,'d46d36');box(12,9,7,1,'ef9c49')
        box(12,12,5,1,rust)
    sprite('chest'+str(i))
canvas(27,30)
for x in range(2,25,4):metal(x,4,4,23,'844529','b76836','402134')
for v in [7,20]:metal(1,v,25,4,slate,steel,coal)
oval(13,5,12,5,rust);oval(13,4,12,4,gold);oval(13,4,10,3,'86492e')
for u in [8,15,20]:box(u,2,1,5,'522a29')
for u in [3,8,17,22]:
    box(u,12,1,6,'a85b32')
    for v in [8,21]:dot(u,v,silver);dot(u+1,v+1,coal)
sprite('barrel')
canvas(26,26)
metal(0,0,26,26,'68342b',gold,ink);metal(3,3,20,20,'884631',rust,ink)
for j in range(4):line((3+j,21),(21,3+j),gold if j==0 else 'af6137')
for u in [1,21]:metal(u,1,4,23,'ad6034',gold,rust)
for k in range(4):
    line((5+k*4,4),(5+k*4,18-4*k),'572e2b')
    line((6+k*4,5),(6+k*4,17-4*k),'ac5a37')
    box(20-k*3,10+k*3,1,11-3*k,'6e312c')
for u in [2,22]:
    for v in [2,22]:box(u,v,2,2,rust);dot(u,v,pale)
sprite('crate')
for i in range(2):
    canvas(30,42)
    for j in range(3):stone(1+3*j,36-5*j,28-6*j,6,slate)
    gem(15,15,11,15,ink);gem(15,15,9,13,gold);gem(15,15,7,11,'265474' if i else '483958')
    gem(15,15,5,9,mint if i else '70668c');gem(14,13,2,5,'f0ffda' if i else 'beb0ca')
    sprite('seal'+str(i))
for i,c in enumerate(['42405b','305062','3e514c','695954','234437']):
    for v in range(5):
        canvas(88,44)
        for x,y in [(44,11),(22,22),(66,22),(44,33)]:
            flagstone(x,y,22,11,tint(c,random.uniform(.88,1.14)))
        if i==4:
            # Soil, undergrowth and leaf litter break up the ruins' paving.
            gem(44,22,44,22,'374536')
            for k in range(185):
                x=r(2,86);y=r(1,43)
                if abs((x-44)/44)+abs((y-22)/22)<.96:
                    col=pick(['495037','274537','55533c','454738','374534','2f4838'])
                    box(x,y,r(1,5),r(1,3),col)
            for t in range(12):
                a=pick([-1,1]);x=44+a*r(1,38);y=22+pick([-1,1])*(20-abs(x-44)//2)
                gem(x,y,5,3,'264235')
                line((x+2,y),(x+4,y-4),'64843e')
        if i>0:
            for j in range(r(5,20)):
                x=r(14,72);y=r(10,34)
                if i==1:box(x,y,r(2,8),1,pick(['418184','5183a4','244967']))
                else:
                    u=pick(['266259','658139','799c63','4f6730'] if i!=3 else ['b78146','e8ad4e','8e4e34'])
                    line((x,y),(x-2,y-2),u);line((x,y),(x+1,y-3),tint(u,.7))
        sprite('floor%d%d'%(i,v))
        if i==4:
            canvas(88,98)
            gem(44,76,44,22,'122926')
            for _ in range(40):chip(r(9,78),r(70,86),'344c34')
            for j in [-1,1,0]:
                x=44+j*23;y=68+(15 if not j else 0)
                box(x-4,y-25,9,29,'25162a');box(x-3,y-17,3,21,'533137')
                h=r(40,65)
                for k in range(5):
                    w=22-k*3;u=y-13-k*h//6
                    poly([(x-w,u),(x,u-w-6),(x+w,u),(x+5,u+4),(x-6,u+4)],'0c1825')
                    col=pick(['163932','19453e','193b3d','174136'])
                    poly([(x-w,u),(x,u-w-6),(x+w,u),(x+3,u-3),(x-6,u+1)],col)
                    stroke([(x-w+1,u-2),(x-w//2,u-w//2-4),(x,u-w-5)],'357057',2)
                    for tip in range(-w+2,w,4):
                        slope=round(abs(tip)*.23)
                        twig_y=u-slope+round(sin(tip+k*7)*2)
                        line((x+tip,twig_y-4),(x+tip+2,twig_y),tint(col,.69),2)
                        line((x+tip,twig_y-4),(x+tip+1,twig_y-2),tint(col,1.43))
                    for _ in range(10):
                        t=r(-w+3,w-2);line((x+t,u-5),(x+t+2,u-3),tint(col,1.36))
            sprite('wall%d%d'%(i,v))
            continue
        canvas(88,64)
        for a in [-1,1]:
            def iso(t,h):return round(44+a*t),round(43-t*.5+h)
            for row in range(2):
                for col in range(-1,3):
                    u=max(0,(col+row%2*.5)*16);b=min(44,(col+1+row%2*.5)*16);h=row*10
                    if u>=b:continue
                    k=tint(c,random.uniform(.9,1.1)*(.83 if a>0 else .66))
                    poly([iso(u,h),iso(b,h),iso(b,h+10),iso(u,h+10)],ink)
                    poly([iso(u+.5,h+1),iso(b-1,h+1),iso(b-1,h+8),iso(u+.5,h+8)],k)
                    line(iso(u+1,h+1),iso(b-1,h+1),tint(k,1.6))
                    for j in range(4):dot(*iso(random.uniform(u,b),h+r(2,9)),tint(k,.63))
        for x,y in [(44,11),(22,22),(66,22),(44,33)]:
            flagstone(x,y,22,11,tint(c,random.uniform(1.28,1.55)))
        if i==0 and v==2:
            for a in range(4):
                x=45+r(-8,8);y=20+r(-6,9)
                chip(x,y,'898497')
            oval(42,17,5,4,'302737');oval(42,15,4,4,'ae9d89')
            box(39,15,2,2,coal);box(43,15,2,2,coal);box(40,19,4,1,'b8ae99')
        if i==1 and v==3:
            for a in range(12):
                x=r(19,35);y=43-(44-x)//2
                box(x,y,2,r(9,29),pick(['2c898c','53bcbc','38748f','38738f']))
                box(x,y,1,2,mint)
        if i>=2:
            for j in range(r(4,13)):
                x=r(8,80);vine(x,40-abs(x-44)//2,r(7,24))
        if i==2 and v in [1,2,3]:
            for j in range(4):
                x=r(33,64)
                points=[(x,12),(x-11,25),(x-6,36),(x-10,48),(x-9,57)]
                stroke(points,'362934',5)
                stroke(points,'805236',3)
                stroke(points,'b48756')
                vine(x-6,29,r(20,32))
        if i==3:
            for x in [24,45,66]:
                if r(4)>0:stone(x-7,14+abs(x-45)//3,15,r(7,13),'8b7981')
                else:
                    for _ in range(14):chip(x+r(-7,7),22+r(-4,5),'b49e93')
        if v==0 or i==1 and v==2:
            for j in [-1,0,1]:
                x=44+j*6;y=26+abs(j)*5
                gem(x,y,6,12,deep);gem(x,y-2,5,11,sea);gem(x,y-3,3,9,teal);line((x-2,y-8),(x-2,y+2),mint)
        sprite('wall%d%d'%(i,v))
# Crisp symbols used in the heads-up display
icons={'heart':'''..xxx...xxx..
.xhhhx.xrrrx.
xhwhrhrrrrrdx
xhhrrrrrrrrdx
xhrrrrrrrrrdx
.xrrrrrrrrdx.
..xrrrrrrdx..
...xrrrrdx...
....xrrdx....
.....xdx.....
......x......''','coin':'''....xxxxx....
..xxyyyyaax..
.xypwwyyyaax.
.xywyayyyabx.
xyyyyaayyyabx
xyyyyaayyyabx
xyyyyaayyyabx
.xyayaayyaax.
.xayyayyaabx.
..xxaaaabxx..
....xxxxx....''','potion':'''....xxxxx....
....xyyax....
....xpppx....
...xswwpsx...
..xswssppsx..
.xswrrrrrdxx.
.xwhrhrrrrdx.
.xshrrrrrrdx.
.xsrrrrrrrdx.
..xdddddddx..
...xxxxxxx...''','ore':'''......xx.....
....xxmmxx...
...xmwmmtxx..
..xmwmmtxtx..
..xmmmtxmtx..
.xmtmtxmmttx.
.xmttxmtttx..
.xstxmtttx...
..xstttxx....
...xxxx......''','map':'''....xx....xx.
..xxpyxx.xxpx
xxwppyyyxppyx
xpyypyaayppyx
xpyryyyypypax
xprpryyryypax
xpyyrprypypax
xpyypryypppax
xppppyyyyppax
xyyxppyyypaxx
xxx.xxyaaxx..
......xxx....'''}
for key,grid in icons.items():
    canvas(14,13);pixelgrid(grid,{'m':mint,'t':teal,'x':ink,'p':pale,'a':gold,'b':rust,'w':'ffffff','r':'f4344e','h':'ff8a84','d':'a22b49','s':steel,'y':honey},0,1);sprite(key)
canvas(28,30)
oval(14,8,6,7,ink);oval(14,8,4,5,gold);oval(14,8,2,3,ink)
box(0,12,28,16,ink)
for x in [1,20]:metal(x,13,7,14,rust,gold,ink)
box(4,5,20,25,ink)
metal(5,6,18,23,sea,teal,deep)
metal(4,7,20,10,teal,mint,ink)
for x in [7,18]:metal(x,6,3,18,rust,honey,ink)
gem(14,16,4,5,ink);gem(14,16,3,4,gold);gem(14,15,2,3,mint)
sprite('pack')
for armor in range(3):
    for blade in range(3):
        if armor==blade==0:continue
        for a in range(2):
            for frame in range(4):
                knight(frame,a,blade,armor)
                sprite('hero%d%d%d'%(armor,blade,a*4+frame))
# Dawn seen from the lip of the forest. Layered mountain silhouettes and the road out.
def morning():
    canvas(640,360)
    sky=['292343','3d3760','554577','85517b','b1607b','d77476','e8886c','f49f68','ffb875','ffcd7c','ffda86','ffe29b']
    for y in range(360):box(0,y,640,1,sky[min(11,y//14)])
    for _ in range(150):
        x=r(640);y=r(104)
        dot(x,y,pick(['ffd587','ffe69e','eb8c74']))
    for rr,c in [(76,'ffaa64'),(65,'ffb467'),(55,'ffc67a'),(46,'ffde93'),(42,'fff1b0')]:oval(383,128,rr,rr,c)
    for j in range(36):
        x=r(0,640);y=r(49,145);k=sky[min(10,y//14+2)]
        for a in range(6):box(x+r(-35,35),y+r(5),r(5,62),r(1,3),k)
    for i,(k,h,b) in enumerate([('b16071',137,33),('864563',163,34),('553356',180,28),('39294d',195,28),('29243c',222,35),('1b1b32',240,31)]):
        noise=0
        for x in range(640):
            noise=noise*.94+r(-2,3)
            y=int(h+sin(x/68+i*3)*b*.35+sin(x/28+i)*7-abs(x-345)*.15+noise)
            box(x,y,1,350-y,k)
            if i>1 and r(3)==0:
                sz=r(1,4*i)
                poly([(x-sz//5,y+4),(x,y-sz),(x+sz//5,y+4)],k)
            if i==1 and 125<x<195 and x%9==0:
                box(x-3,y-r(8,25),7,26,k)
                poly([(x-3,y-10),(x,y-28),(x+4,y-10)],k)
    for i in range(4):
        x=144+i*12;y=112+r(10,24)
        box(x,y,11,39,'864563')
        poly([(x-2,y),(x+4,y-18),(x+12,y)],'864563')
        box(x+6,y+3,2,5,honey)
    for y in range(201,259):
        x=368+round(20*sin(y*.153))
        box(x,y,5+(y-201)//2,1,pick(['bb706c','ce7758','d0866b']))
    for a in [-1,1]:
        for j in range(28):
            x=320+r(178,327)*a;y=r(222,276)
            tall=int((abs(x-320)-140)*.95*r(6,15)/10)
            k='15162d'
            box(x-2,y-tall,5,tall,k)
            for n in range(7):
                w=round((n+3)*tall/49)
                u=y-tall+n*tall//8
                poly([(x-w,u),(x,u-tall//4),(x+w,u),(x,u-4)],k)
    for x in range(640):
        y=243-int(abs(x-330)*.042)+r(-1,2)
        box(x,y,1,360-y,'101222')
        box(x,y,1,4,'433258')
        if r(4)==0:
            line((x,y),(x+r(-5,5),y-r(3,16)),pick(['181932','342745','673b58']))
            if r(8)==0:gem(x,y-8,2,2,'f98b6a')
    for j in range(400):
        x=r(640);y=r(246,360);box(x,y,r(1,8),1,pick(['252039','211d31','131529']))
    im.save('art/dawn.png')
morning()
