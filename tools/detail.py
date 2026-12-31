"""Lanternfall's lantern archive, hanging pass, contact shadows and relic icons."""
from pixel import *
import pixel as src

random.seed(839)
def archway(x,y,w,h,c):
    for i,col in [(0,ink),(2,tint(c,.5)),(5,c),(7,tint(c,.4)),(10,ink)]:
        rad=w-i
        oval(x,y-h,rad,rad,col)
        box(x-rad,y-h,rad*2+1,h,col)
    for j in range(11):
        a=j*pi/11
        for t in [0,1]:
            z=a+.02*t
            line((x+round((w-1)*cos(z)),y-h-round((w-1)*sin(z))),
                 (x+round((w-9)*cos(z)),y-h-round((w-9)*sin(z))),ink if t==0 else tint(c,1.4))

def stacks(x,y):
    metal(x-28,y-70,56,71,'67343b','bb7643',ink)
    for n in range(5):
        b=y-4-n*13
        box(x-24,b-10,48,11,'201429')
        for u in range(x-24,x+23,4):
            h=r(5,11)
            c=pick(['526682','9e4540','825164','a75e36','3e797f','51364e'])
            metal(u,b-h,4,h,c,tint(c,1.5),ink)
            if r(3):box(u,b-3,2,1,'d6a169')
        box(x-24,b,48,1,'ad623d')
    for a in [-1,1]:
        u=x+a*26
        metal(u-2,y-74,5,77,rust,gold,ink)
        gem(u,y-73,4,6,gold);gem(u,y-74,2,4,honey)

def gutter(x,y):
    for i in range(12):
        u=x+r(-5,6);v=y+r(-2,4)
        line((u,v),(u+r(-1,2),v+r(2,7)),pick(['764c51','916649','514458']))
        dot(u,v,pick(['cc9055','e3bd70']))

def backdrop(archive):
    canvas(640,360,'080b1b')
    # Jagged silhouette of the shaft beyond the architecture.
    for x in range(0,640,11):
        y=r(40,210)
        poly([(x,0),(x+19,0),(x+16,y),(x+10,y+r(12,110)),(x,y-20)],pick(['10152a','161933','141b36','0d1024']))
    if not archive:
        for a in [-1,1]:
            for i in range(33):
                x=320+(r(119,243))*a
                y=r(-80,36)
                box(x,y,r(1,4),r(120,353),pick(['142443','183551','1b3954','244264']))
            for i in range(40):
                x=320+a*r(95,281);y=r(25,320)
                gem(x,y,1,2,pick([light,sea,'40648d']))
            for i in range(4):
                x=320+a*(108+49*i)
                for y in range(8*i-15,325,10):
                    u=x+round(sin(y*.013)*6)
                    oval(u,y,3,7,ink);oval(u,y,2,5,'43475d');oval(u,y,1,4,ink);dot(u-2,y,light)
        for j in range(3):
            for i in range(-5,5):
                stone(320+20*i,84-j*11,21,11,'3e4b63')
        archway(320,99,48,47,'516082')
        for x in [243,397]:
            pillar(x,114,78)
            flag(x,36,'196372')
        for j in range(18):
            y=95+j*11
            w=57+int(j*.8)
            for i in range(-3,3):
                x=320+round(w*i/3)
                stone(x,y,w//3+2,12,pick(['45465d','3a455e','42526c','525370']))
            for a in [-1,1]:
                stone(320+w*a-7,y-3,15,11,'65718d')
                line((320+a*32,y),(320+a*32,y+10),'b9874c')
                gem(320+a*32,y+4,2,2,'ffce71')
        for y in [113,166,221,276]:
            for a in [-1,1]:
                u=320+a*(59+(y-90)//15)
                pillar(u,y,33);gem(u,y-34,7,10,sea);gem(u,y-34,4,7,mint);gem(u,y-37,2,3,pale)
                vine(u,y,31)
        for y in range(287,329,6):stone(241,y,159,7,'394156')
        for j in range(5):gem(320,123+j*31,9,5,'27283c');gem(320,123+j*31,6,3,'9d8052');gem(320,123+j*31,3,2,'3f677c')
    else:
        # A reliquary at the end of a sunken gallery.
        for j in range(30):
            for k in range(-9,10):
                y=141+j*5
                flagstone(320+22*k+11*(j%2),y,11,5,pick(['483948','453643','523e46','534052']))
        for j in range(14):
            for k in range(-11,11):
                stone(320+20*k+(j%2)*10,j*10-3,21,11,pick(['252236','29253a','342942','392e46']))
        archway(320,136,67,77,'76607a')
        for a in [-1,1]:
            for offset in [96,160,218]:
                u=320+a*offset
                archway(u,134,30,89,'64405b')
                for x in range(-18,19,6):
                    y=48-round(math.sqrt(19*19-x*x))
                    for m in range(7):
                        gem(u+x,y+m*11,3,6,pick(['ab4136','eb7937','9e3644','ffc354','9a4062','dc5356']))
                for x in [-12,0,12]:box(u+x,34,2,84,'3c2637')
                gem(u,56,12,18,'6e2738');gem(u,56,10,15,gold);gem(u,56,8,13,rust);gem(u,56,5,9,pale)
                stacks(u,144)
            for dx in [65,129,192]:
                u=320+a*dx
                pillar(u,147,125)
                metal(u-5,18,11,87,'462e3b','9a6662',ink)
                for n in [33,58,83]:gem(u,n,4,8,gold);gem(u,n,3,5,'7e3945')
            for n in range(5):
                u=320+a*(199-n*5)
                v=166+n*32
                stacks(u,v)
                if n%2==0:plate('candles',u,v-70)
                for j in range(9):gutter(u+r(-20,21),v+r(-4,4))
            for k in range(16):
                x=320+a*58;y=135+k*10
                stone(x-12,y,24,11,'7b5b58')
        for w,c in [(57,ink),(55,gold),(53,'501d38'),(48,'a75c48'),(46,'70243d'),(39,'812e46')]:
            box(320-w,135,2*w,160,c)
        for j in range(7):
            y=149+21*j
            for a in [-1,1]:
                gem(320+43*a,y,4,7,honey);gem(320+43*a,y,2,4,'962e3d')
            gem(320,y,18,9,'a7474d');gem(320,y,14,7,'75243e')
        for w,c in [(52,ink),(49,'df9254'),(47,'462037'),(45,'ab6342'),(42,'6a273f')]:oval(320,210,w,w//2,c)
        gem(320,210,37,16,honey);gem(320,210,29,13,'813746');gem(320,210,12,9,gold)
        for a in [-1,1]:
            for j in range(5):
                x=320+a*(100+j*26)
                stone(x-15,295,32,15,'423444')
                stone(x-15,290,32,8,'76525b')
            pillar(320+85*a,302,55)
        for y in range(294,330,6):stone(243,y,154,7,'422d3d')
    src.im.save('art/'+('archive' if archive else 'ante')+'.png')

backdrop(False)
backdrop(True)

for i,c in enumerate(['f8a954','9eaed6','71ca73','ffd073','b4dffc']):
    canvas(48,48)
    if i==0:
        for k,col in [(0,ink),(2,rust),(3,gold),(5,'ffedb6')]:
            poly([(7+k,7+k),(40-k,9+k),(37-k,26),(16,44-k),(22,26)],col)
        stroke([(10,11),(22,6),(37,13),(29,18),(11,14)],'b67549',5)
        gem(24,13,6,7,honey);gem(24,13,4,5,'b5422d')
    if i==1:
        for k,col in [(0,ink),(2,'475074'),(4,c),(7,silver)]:
            oval(24,22,16-k,16-k,col);box(8+k,22,33-2*k,13,col)
        metal(4,32,41,7,gold,honey,rust);oval(24,40,5,4,gold)
        oval(24,6,5,5,gold);oval(24,6,2,2,ink)
        for x in [18,30]:oval(x,21,4,5,deep)
        for x in [21,26]:box(x,28,2,4,deep)
    if i==2:
        for a in [-1,1]:
            stroke([(24,44),(24+a*16,35),(24+a*19,18),(24+a*11,6)],rust,6)
            for n in [12,19,26,33]:gem(24+a*16,n,6,4,c)
        for w,col in [(13,ink),(11,gold),(9,'287950'),(6,mint),(3,pale)]:gem(24,23,w,w+5,col)
    if i==3:
        for w,col in [(20,ink),(18,rust),(16,gold),(14,pale),(12,'8f2645')]:oval(24,24,w,w,col)
        for x in [15,24,33]:gem(x,21,3,6,c)
        metal(15,25,19,6,gold,honey,rust)
    if i==4:
        for a in [-1,1]:
            poly([(24,8),(24+a*11,4),(24+a*20,37),(24+a*6,44),(24,38)],'416181')
            for n in range(5):gem(24+a*(5+2*n),10+n*3,7,10,c);gem(24+a*(5+2*n),9+n*3,4,7,silver)
        gem(24,17,6,9,gold);gem(24,16,4,7,teal)
    sprite('relic'+str(i))

# Soft three-quarter contact shadows, made at game resolution.
canvas(82,36)
for j in range(39,1,-1):
    oval(41,18,j,max(1,round(j*.38)),(9,7,20,round(176*(1-j/40)**.76)))
sprite('contact')
canvas(12,18)
oval(6,4,4,4,ink);oval(6,4,3,3,gold);oval(6,4,2,2,deep)
metal(0,5,12,11,rust,honey,ink);metal(2,6,8,9,'e7862c',gold,rust);box(4,7,4,7,pale)
for u in [2,9]:box(u,6,1,9,gold)
metal(0,14,12,3,gold,honey,rust)
sprite('lantern')
