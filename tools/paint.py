"""Rebuild Lanternfall's original game artwork and Godot atlas coordinates."""
from pixel import *
import pixel as src
import rootbound
import backdrop

random.seed(917)

def rock(x,y,w,h,c):
    hull=[(x-w,y+1),(x-w*2//3,y-h*2//3),(x-w//4,y-h),(x+w//2,y-h+2),(x+w,y-2),(x+w-2,y+3),(x+1,y+6),(x-w+2,y+4)]
    poly(hull,ink)
    poly([(x-w+1,y),(x-w*2//3,y-h*2//3),(x-w//4,y-h+1),(x+w//2,y-h+3),(x+w-1,y-1),(x+1,y+5),(x-w+3,y+3)],tint(c,.6))
    poly([(x+1,y+4),(x+2,y-h//2),(x+w//2,y-h+3),(x+w-1,y-2)],tint(c,.82))
    poly(hull[1:4]+[(x+2,y-h//2),(x-w*2//3,y-3)],c)
    for n in range(w//4):
        u=x-w//3+n*2
        v=y-h+3+n%4
        box(u,v,2,1,tint(c,1.19 if n%2 else .78))
    if h>12:stroke([(x-3,y-h+2),(x-6,y-h//2),(x-4,y-h//2),(x-6,y-3)],tint(c,.55))
    stroke(hull[1:4],tint(c,1.38))
    line((x+1,y-h//2),(x+w//2,y-h+4),tint(c,1.16))

def crystal(x,y,h,c,hi):
    poly([(x-5,y-1),(x-4,y-h+5),(x,y-h),(x+4,y-h+6),(x+4,y-1),(x,y+2)],tint(c,.54))
    poly([(x-4,y-2),(x-3,y-h+5),(x,y-h),(x,y+1)],c)
    poly([(x-3,y-h+5),(x,y-h),(x+3,y-h+6),(x,y-h+8)],hi)
    line((x-3,y-h+6),(x-3,y-4),hi)
    dot(x+2,y-h+6,pale);dot(x+2,y-6,tint(c,1.2))

def branch(points,width,c):
    for off,k,w in [(1,ink,width+2),(0,tint(c,.56),width),(-2,c,width-4),(-4,tint(c,1.36),2)]:
        pts=[(x,y+off) for x,y in points]
        stroke(pts,k,w)
        for x,y in pts[1:-1]:oval(x,y,w//2,w//2,k)
    stroke([(x,y-1) for x,y in points],'4a302d')

def plant(x,y,kind):
    if kind=='shrooms':
        for dx,dy,w,c in [(-8,1,5,'fc6345'),(3,-6,8,'c43b4c'),(10,2,4,'f99240')]:
            box(x+dx-1,y+dy-6,3,8,'f6ca8a')
            oval(x+dx,y+dy-6,w,w//2+1,'672441')
            oval(x+dx,y+dy-8,w,w//2,c)
            box(x+dx-2,y+dy-10,3,2,pale);dot(x+dx+2,y+dy-8,pale)
    else:
        for _ in range(11):
            u=x+r(-11,12);v=y-r(3,17)
            poly([(x,y),(u,v),(u+3,v+6)],pick(['3e9263','346f5a','589947','8da94c']))
            line((u,v),(u+1,v+4),'aaca63')
            line((u+2,v+5),(x,y),'376047')
            if kind=='flowers' and r(2):
                gem(u,v,3,2,pick(['f5c955','f794be','fff2b6']));dot(u,v,rust)

def ground(c):
    gem(44,22,44,22,c)
    for _ in range(240):
        x=r(1,86);y=r(1,43)
        if abs(x-44)+2*abs(y-22)>39:continue
        box(x,y,r(1,5),r(1,3),tint(c,random.uniform(.76,1.23)))

for v in range(8):
    canvas(88,44)
    ground('514965')
    for _ in range(13):
        x=r(24,66);y=r(13,32)
        chip(x,y,pick(['77708a','393548','655874']))
    if v%2:stroke([(21,16),(39,21),(36,24),(46,24),(54,32)],'383345')
    sprite('floor0'+str(v))
    canvas(88,72)
    gem(44,50,44,22,'151626');gem(44,30,44,22,'28263e')
    for x,y in [(44,19),(23,30),(62,31),(15,46),(74,46),(42,40),(29,54),(59,55),(44,61)]:
        rock(x,y,r(13,20),r(11,21),pick(['5e5682','544b73','49425f','484966']))
    if v in [1,4]:
        for a in range(-1,2):crystal(45+a*7,31+abs(a)*4,25-abs(a)*9,'9369ff','eda4fa')
        for a in [-1,1,0]:rock(44+a*9,33+abs(a)*3,7,4,'675680')
    sprite('wall0'+str(v))
    rootbound.soil(v)
    rootbound.thicket(v)
    canvas(88,44)
    gem(44,22,44,22,'185061')
    for _ in range(51):
        x=r(12,74);y=r(3,41)
        if abs(x-44)+2*abs(y-22)<34:box(x,y,r(2,11),1,pick(['246d82','298a92','174254','419caa']))
    sprite('river'+str(v))
    canvas(88,44)
    gem(44,22,44,22,'100c20')
    for i in range(10):dot(r(23,67),r(11,33),pick(['282039','362750']))
    sprite('chasm'+str(v))

canvas(88,44)
for j in range(8):
    def pt(i,k):return (44+round((i-k)*5.5),round((i+k)*2.75))
    poly([pt(j,0),pt(j+1,0),pt(j+1,8),pt(j,8)],pick(['975638','794534','88523b']))
    line(pt(j,0),pt(j,8),coal)
    line(pt(j,1),pt(j,7),'cf8e4e')
for a in [1,7]:
    line(pt(0,a),pt(7,a),'472636',3)
    line(pt(0,a),pt(7,a),'d99f58')
sprite("bridge")
canvas(88,44)
gem(44,22,44,22,'67243c')
gem(44,22,17,9,gold);gem(44,22,14,8,'88374c');gem(44,22,7,4,honey)
for i in [3,7]:
    line((i,22+i//2),(44+i,i//2),'e8ae67')
    line((44-i,44-i//2),(88-i,22-i//2),'e8ae67')
sprite("runner")

for kind in ['shards','stalagmite','geode','bones','shrooms','fern','flowers','boulder','stump','rubble','pillar','urn','throne','books','banner','rack','bed','candles','bench','table','feast']:
    canvas(48,54)
    x=24;y=47
    if kind in ['fern','flowers','shrooms']:plant(x,y,kind)
    elif kind in ['shards','geode','stalagmite']:
        if kind!='stalagmite':
            oval(24,48,16,5,ink)
            rock(24,47,15,6,'564961')
        for a in [-1,1,0]:
            if kind=='stalagmite':rock(x+a*7,y,7,29-abs(a)*14,slate)
            else:crystal(x+a*7,y,26-abs(a)*11,'bd78fa' if kind=='geode' else teal,'9ffdfb')
        if kind!='stalagmite':
            for a in [-1,1,0]:rock(24+a*9,47,6,3+abs(a)*2,'59516e')
    elif kind=='bones':
        for i in range(5):
            u=x+r(-15,11);v=y+r(-7,3)
            line((u,v),(u+8,v-4),'ccc5a2',2)
            for j in [0,8]:oval(u+j,v-j//2,1,2,'fff2c4')
        oval(x,y-8,7,6,'bcac89');oval(x-1,y-10,6,5,'f9e2af')
        for a in [-1,1]:oval(x+3*a,y-8,2,2,coal)
        box(x-3,y-4,6,3,'f1d19e');box(x,y-6,1,4,ink)
    elif kind=='boulder':rock(x,y,20,22,'6a7368');plant(x-10,y,'fern')
    elif kind=='stump':
        for a in [-1,1]:
            for i in range(3):
                u=x+a*(i*4+2)
                poly([(u-3,y-8),(u+3,y-9),(u+8*a,y+4-i),(u+a,y+2)],'362533')
                line((u,y-7),(u+7*a,y+3-i),'925436',2)
        for i,c in enumerate(['372835','694132','965c36','64372c','784935','593237','392734']):
            u=x+i*3-10
            stroke([(u,y-14),(u+1,y-6),(u,y+2-abs(i-3))],c,4)
        for w,h,c in [(12,6,'432737'),(10,5,'965932'),(9,4,'e4a55e'),(7,3,'ab643b'),(5,2,'d8954e'),(2,1,'67332c')]:
            oval(x,y-14,w,h,c)
        line((x,y-13),(x+9,y-11),'63302d')
        vine(x-6,y-14,14)
        for u,v in [(7,0),(11,-3),(4,2),(-9,-10)]:
            for k,c in enumerate(['152d28','38733b','78a13d','abca68']):
                gem(x+u,y+v-k,5-k,2,c)
    elif kind=='rubble':
        for _ in range(7):rock(x+r(-13,14),y-r(4),r(4,8),r(5,10),light)
    elif kind=='pillar':pillar(x,y+2,35)
    elif kind=='urn':
        # Oxidized metal handles and a cracked glaze on a footed amphora.
        for a in [-1,1]:
            for w,h,c in [(6,8,ink),(5,7,'bf7242'),(4,6,'67332d'),(3,5,'201e2d')]:
                oval(x+a*10,y-20,w,h,c)
            box(x+12*a,y-25,2,3,honey)
        for j,w in enumerate([7,7,5,5,7,8,9,10,11,11,11,11,11,10,10,9,8,7,6,5,4,5,6,6]):
            v=y+j-22
            clr=['291e31','6e3232','b25539','d67845','91412e','602931']
            if j in [0,4,10,14,21]:clr=[ink,'8f512c','dc9750','f6e799','cf8744','8b4827']
            if j in [11,12,13]:clr=[ink,'174049','226467','379788','185860','142f43']
            box(x-w,v,w*2+1,1,clr[0])
            for a,b,c in zip([-.9,-.68,-.53,-.35,.35],[-.68,-.53,-.35,.35,.85],clr[1:]):
                box(x+round(w*a),v,max(1,round(w*b)-round(w*a)),1,c)
        for u in [-6,0,6]:gem(x+u,y-10,2,1,honey)
        oval(x,y-23,8,3,'d7914e');oval(x,y-23,6,2,ink)
        stroke([(27,26),(25,29),(28,31),(26,33)],'5b2827')
        line((18,31),(17,33),'fdbd6d',2)
    elif kind=='banner':flag(x,4,'7e263c')
    elif kind=='throne':
        metal(11,8,27,37,gold,pale,rust);metal(14,11,21,31,'97233b',red,coal)
        gem(x,12,8,11,gold);gem(x,12,5,8,honey);gem(x,12,3,6,teal)
        for u in [7,35]:
            metal(u,27,7,22,gold,honey,rust);gem(u+3,28,5,6,honey)
        metal(14,37,21,11,'ac3342','ed6f56',rust)
        stone(5,48,39,6,light)
        for side in [-1,1]:
            for j in range(3):
                u=x+side*(7+j*3)
                v=4+j*3
                gem(u,v+4,3,6,'804138')
                gem(u,v+3,2,5,'eda947')
                dot(u,v,honey)
            u=x+14*side
            gem(u,28,4,5,'8e5029');gem(u,28,3,4,teal);gem(u-1,27,1,2,mint)
            box(u-2,34,2,10,'af5428');box(u+1,37,1,8,pale)
        box(x-9,39,19,1,'f48461')
        box(x-9,44,19,1,'641936')
        gem(x,50,4,2,rust);gem(x,50,3,1,honey)
    elif kind=='books':
        metal(3,11,42,39,'522833','ce8753',ink)
        for j in range(3):
            for u in range(6,42,4):
                v=r(6,11);metal(u,23+11*j-v,4,v,pick([sea,red,gold,'638a56','945270']),honey,coal)
            box(5,23+j*11,37,2,rust)
            box(6,23+j*11,35,1,'b87746')
            box(4,24+j*11,39,1,'492636')
        metal(1,8,46,5,'6a3631','d89856',ink)
        for u in [6,42]:
            for v in [10,46]:
                gem(u,v,3,3,'844720');gem(u,v,2,2,gold);dot(u-1,v-1,honey)
        for v,c in [(7,'9e3544'),(5,'42618c'),(3,'514222')]:
            box(25,v,11,2,c);box(27,v,7,1,'dbaa6d')
    elif kind=='rack':
        for a in [-1,0,1]:
            u=24+10*a
            box(u-2,17,4,32,steel);gem(u,17,3,6,silver)
            metal(u-5,34,11,3,gold,honey,rust)
        for y in [26,45]:metal(5,y,39,5,rust,gold,ink)
    elif kind=='candles':
        for a in [-1,0,1]:
            h=30-abs(a)*8;u=x+a*8
            metal(u-2,y-h,6,h,'d49749',pale,rust)
            gem(u,y-h-5,4,7,'ff802e');gem(u,y-h-4,2,5,pale)
    else:
        for u in [6,36]:metal(u,36,5,14,rust,gold,ink)
        metal(2,31,44,10,'884333',honey,coal)
        box(3,32,42,4,'c0763e')
        if kind=='bed':
            metal(4,23,40,14,'82414c',red,rust);metal(6,23,12,10,'efe0cd',pale,light)
        elif kind=='table' or kind=='feast':
            box(11,29,25,12,'993341');box(12,29,1,12,honey)
            oval(24,29,10,4,steel);oval(24,28,8,3,'ecdcad')
            if kind=='feast':oval(25,26,6,4,'af4622');box(28,23,7,2,pale)
            else:box(35,17,5,13,'275749');box(36,13,3,8,'4c9663');box(35,21,5,5,honey)
    if kind=='pillar':
        for u in [19,22,26]:
            line((u,11),(u,37),'373751')
            line((u+1,12),(u+1,36),'70728a')
        for v in [10,38]:
            metal(15,v,19,4,slate,steel,ink)
            gem(24,v+1,2,2,gold)
        stroke([(24,10),(22,16),(23,18),(19,21)],coal)
        for a in [-1,1]:
            for i in range(3):
                u=24+a*(7+i*2)
                box(u,13+i*2,1,15-i*3,'3e5f4e')
                for j in range(4-i):
                    gem(u+(-1)**j,13+i*2+j*4,2,2,'346456')
                    dot(u+(-1)**j,12+i*2+j*4,'8ca952')
        stroke([(30,28),(27,32),(28,34),(25,36)],ink)
        for v in [16,19,22]:dot(25,v,steel)
    if kind=='throne':
        for v in [23,28,33]:
            for u in [19,24,29]:gem(u,v,2,2,'6a1e36');dot(u-1,v,gold)
    if kind=='books':
        for v in [19,30,41]:
            for u in range(6,42,4):box(u,v-u%3,2,1,gold)
    sprite(kind)

# New travelers wear local colors, with five different silhouettes.
for i in range(25):
    lv,role=divmod(i,5)
    c=['376589','bc6a31','467c44','a83952','525296'][lv]
    human(2 if role%2==0 else 3,c,tint(c,1.44),['b2673c','d9c3af','52405a','d49756','532a24'][role],pick(['eda776','cb875f','96573c']))
    if role==0:
        poly([(2,11),(8,2),(20,1),(28,12)],'214754');metal(2,10,26,3,c,honey,ink)
        gem(18,5,2,5,honey);box(2,15,2,18,rust)
    if role==1:box(7,21,14,10,'72442e');metal(8,20,12,9,rust,honey,ink);gem(14,24,3,3,pale)
    if role==2:
        box(7,9,17,2,'6a3a46');box(8,9,12,1,red)
        gem(18,9,2,2,gold);dot(18,9,pale)
    if role in [0,2,4]:
        for u in [9,19]:
            line((u,20),(u-1,23),honey)
            dot(u,24,gold)
        gem(14,21,3,3,rust);gem(14,20,2,2,honey);dot(14,20,mint)
    if role==3:
        for u in [8,12,16,20]:oval(u,25,2,2,steel);oval(u,25,1,1,coal)
    if role==4:gem(13,7,14,5,'693d39');metal(9,1,11,6,'874b36',gold,rust)
    sprite('npc'+str(6+i))
for i in range(3):
    for j in range(2):knight(1,j,-1,i);sprite('unarmed%d%d'%(i,j))

# Body plans shared by the small bestiary and their larger relatives.
def eye(x,y,c,w=2):
    oval(x,y,w+2,w+1,ink);gem(x,y,w,w,c);dot(x-1,y-1,pale)

def skull(x,y,w):
    oval(x,y,w,w,coal);oval(x,y-2,w-1,w-2,'bf9c7c')
    oval(x-1,y-4,w-3,w-5,'f8e4ba')
    for a in [-1,1]:
        eye(x+a*(w//2),y,red,w//3)
    gem(x,y+3,2,3,coal)
    for j in range(-2,3):box(x+3*j-1,y+w-4,2,4,'e3cf9e')

def beetle(x,y,k):
    for a in [-1,1]:
        for i in [-1,0,1]:
            points=[(x+a*k,y+i*k),(x+a*(k*2+3),y+i*k-3),(x+a*(k*3-2),y+i*k+6)]
            stroke(points,ink,5);stroke(points,gold,2)
        oval(x+a*k//2,y,k,k+2,ink);oval(x+a*k//2,y-2,k-1,k,'51418d')
        gem(x+a*k//2,y-5,k-2,k,'9971db')
    oval(x,y+k,k,k-1,coal)
    for a in [-1,1]:
        eye(x+a*k//2,y+k-2,mint,k//3)
        poly([(x+a*k,y+k),(x+a*(k+3),y+2*k),(x+a*2,y+2*k+2)],honey)

def wolf(x,y,size,c):
    for a in [-1,1]:
        poly([(x+a*size,y-3),(x+a*size,y-size*2),(x,y-size//2)],ink)
        poly([(x+a*(size-2),y-4),(x+a*(size-2),y-size*2+5),(x,y-size//2)],'c57472')
    oval(x,y,size,size,ink);oval(x,y-2,size-1,size-2,c)
    for a in [-1,1]:
        for j in [0,1,2]:
            poly([(x+a*size,y-5+j*4),(x+a*(size+6),y-2+j*5),(x,y+size)],c)
        eye(x+a*size//2,y-2,honey,size//4)
    gem(x,y+size//2,size//2,size//2,'d3ced1')
    oval(x,y+size//2-2,3,2,ink)
    for a in [-1,1]:gem(x+a*4,y+size-1,1,3,pale)

for i in range(5,12):
    for frame in range(2):
        canvas(42,40)
        x=21;y=22+frame
        if i==5:beetle(x,21-frame*2,7)
        elif i==7:
            for a in [-1,1]:
                oval(x+a*7,35,5,3,slate)
                box(x+a*7-3,28,6,7,'474059')
            wolf(x,y,10,'756889')
        elif i==10:
            for a in [-1,1]:
                rock(x+6*a,33,6,10,slate);rock(x+13*a,y,7,13,'846650')
            rock(x,y+4,10,18,'a88b70');rock(x,y-10,8,10,'98765a')
            box(16,y-12,10,3,ink);box(18,y-11,7,1,red);gem(x,y,4,6,honey)
        else:
            c={6:'753ca0',8:'355a63',9:'be433b',11:'452471'}[i]
            hi=tint(c,1.68)
            poly([(10,37),(14,y-4),(26,y-4),(33,37)],ink)
            poly([(12,35),(16,y),(25,y),(30,35)],c)
            oval(x,y-5,11,12,c);oval(x,y-8,9,9,hi);oval(x,y-4,8,7,ink)
            for a in [-1,1]:
                gem(x+a*4,y-4,2,2,mint if i==6 else honey)
                if i in [9,11]:
                    poly([(x+a*5,y-14),(x+a*15,1),(x+a*10,y-6)],gold if i==9 else 'bb8ff8')
                    for j in [-1,0,1]:gem(x+a*(15+j*2),y+8,1,5,silver)
            if i==6:
                gem(x,y-13,4,6,mint);box(6,10,2,28,rust);gem(7,10,5,7,'8e7add');gem(7,8,3,4,pale)
            if i==8:
                for j in range(3):line((8+3*j,2),(15+3*j,14),rust,2);gem(8+3*j,3,1,3,honey)
        sprite('mob%d%d'%(i,frame))

# Hand-designed silhouettes: iron jailer, walking oak, firebird, jewel scarab,
# ossuary specter, carnivorous flower, living rose window, winter wolf.
for i in range(8):
    canvas(104,92)
    if i==0:
        for a in [-1,1]:
            x=52+a*16
            for y in [79,70,62]:metal(x-11,y,22,10,slate,steel,ink)
            metal(x-12,81,25,8,deep,light,ink)
        metal(29,28,46,43,'373550',light,ink)
        for a in [-1,1]:
            x=52+a*30
            for y in [49,55,61]:metal(x-9,y,18,10,slate,steel,ink)
            metal(x-13,25,26,25,deep,gold,ink)
            for j in [-1,0,1]:gem(x+j*8,25,3,8,steel)
            metal(x-12,33,24,11,slate,steel,ink)
            for j in [-7,0,7]:gem(x+j,38,2,2,gold)
            for j in range(3):line((52+17*a,44+j*7),(52,52+j*6),light,3)
        for w,c in [(18,ink),(16,light),(13,slate)]:oval(52,26,w,w+4,c)
        metal(35,19,35,9,'151329',silver,ink)
        for a in [-1,1]:line((52+12*a,22),(52+3*a,24),mint,2)
        for u in range(-3,4):metal(51+u*4,30,3,10,steel,silver,deep)
        gem(52,13,5,12,gold);gem(52,14,2,6,honey)
        for j in range(10):
            x=26+j*6;y=47+int(8*sin(j*pi/9))
            oval(x,y,5,4,ink);oval(x,y,4,3,steel);oval(x,y,3,2,slate)
        metal(43,54,19,16,gold,pale,rust);oval(52,60,3,3,ink);box(51,60,3,6,ink)
    elif i==1:
        for a in [-1,1]:
            for j in range(3):
                branch([(52,53),(52+a*(7+6*j),69),(52+a*(12+9*j),80),(52+a*(18+11*j),85)],11,'815338')
            branch([(52,57),(52+a*25,40),(52+a*34,54),(52+a*42,68)],16,'664439')
            branch([(52,42),(52+a*19,30),(52+a*31,17),(52+a*28,4)],12,'92582f')
            stroke([(52+a*21,26),(52+a*41,17),(52+a*46,6)],honey,4)
            stroke([(52+a*18,26),(52+a*15,8)],gold,4)
            for _ in range(42):
                x=52+a*r(13,45);y=r(28,51)
                gem(x,y,7,5,pick(['285441','3c7e46','78a635']))
                if r(9)==0:vine(x,y,22)
            for j in range(3):gem(52+a*(37+4*j),70,2,8,'bdd68c')
        for x in [43,54,63]:branch([(x-3,70),(x,49),(x-4,30)],13,'7c502f')
        poly([(35,24),(52,31),(69,24),(63,46),(52,62),(41,46)],'442435')
        for a in [-1,1]:
            line((52+a*14,27),(52,52),gold,3)
            line((52+a*10,34),(52+a*4,39),mint,4)
        gem(52,24,6,11,honey);gem(52,23,4,7,teal)
    elif i==2:
        for a in [-1,1]:
            for j in range(7):
                x=52+a*(49-3*j);y=3+j*9
                poly([(52,53),(x,y),(x-a*4,y+24),(52,68)],'a62432')
                poly([(52,55),(x,y),(x-a*7,y+18)],'ff6732')
                line((x,y),(x-a*8,y+21),honey,2)
        for j in range(-2,3):
            gem(52+j*7,69-abs(j)*4,8,22,'cf352c');gem(52+j*7,68-abs(j)*4,5,18,'ff8921')
        oval(52,46,16,23,'8d1b38');gem(52,52,11,19,'ff7635');gem(52,51,6,13,pale)
        for a in [-1,1]:
            poly([(52,34),(52+a*8,3),(52+a*13,20),(52+a*23,13),(52+a*13,37)],'fc5030')
            eye(52+a*7,30,pale,4)
            gem(52+a*14,63,3,10,honey)
        gem(52,34,6,12,honey);gem(52,19,4,12,pale)
    elif i==3:
        beetle(52,48,17)
        for a in range(-2,3):crystal(52+a*10,38+abs(a)*4,36-abs(a)*6,'9f72ed',mint)
    elif i==4:
        for j in range(12):
            a=j*pi/6;x=int(52+34*cos(a));y=int(42+32*sin(a))
            line((52,45),(x,y),'96507b',5)
            skull(x,y,8)
        for a in [-1,1]:
            for y in [58,64,70,76]:stroke([(52,y),(52+a*15,y-3),(52+a*20,y-8)],'deb88c',3)
        skull(52,38,20)
        gem(52,19,5,10,gold);gem(52,19,3,6,red)
    elif i==5:
        for a in [-1,1]:branch([(52,86),(52+a*37,64),(52+a*41,53),(52+a*29,32)],10,'417340')
        for j in range(11):
            a=j*2*pi/11
            x=int(52+28*cos(a));y=int(42+27*sin(a))
            oval(x,y,13,14,'8e2344');oval(x,y-4,11,10,'e84e6d')
            gem(x,y-6,6,7,'fc8873')
        oval(52,42,25,23,'411e39');oval(52,42,20,19,ink)
        for a in [-1,1]:
            for j in range(-2,3):gem(52+j*7,42+a*(15-abs(j)*3),3,7,pale)
        eye(52,41,mint,5)
    elif i==6:
        for a in [-1,1]:
            poly([(52,39),(52+40*a,83),(52,72)],'862944')
            for x in range(3):
                gem(52+a*(34+x*4),51+x*6,6,18,steel)
                gem(52+a*(34+x*4),51+x*6,4,13,slate)
        for w,c in [(36,ink),(34,gold),(32,deep)]:oval(52,39,w,w,c)
        for j in range(16):
            a=j*pi/8
            def at(l,t):return int(52+cos(t)*l),int(39+sin(t)*l)
            poly([at(8,a),at(22,a-.16),at(31,a),at(22,a+.16)],['4aaabc','d54c53','b689d6','f49643'][j%4])
            gem(*at(24,a),2,3,pale)
        oval(52,39,13,15,ink);metal(42,29,20,21,slate,steel,deep)
        box(43,35,18,4,ink);box(45,36,14,2,honey);box(51,39,3,12,gold)
        gem(52,24,4,9,gold)
    elif i==7:
        for a in [-1,1]:
            for j in range(4):
                x=52+a*(20+j*5)
                poly([(52,34),(x,18+j*5),(x+6*a,69+j*4),(52,77)],['315370','54869b','86b3b7','c3e3de'][j])
            oval(52+a*23,80,15,9,'48718b')
            for j in [-1,0,1]:gem(52+a*23+j*8,84,3,6,silver)
        wolf(52,49,24,'c9d9df')
        gem(52,36,5,10,sea);gem(52,35,3,7,mint)
    sprite('keeper'+str(i))
# Map pictograms
for key,grid in {
    "cache":"""
...xxxxxxx...
.xxpppppppxx.
.xyaaaabaabx.
.xyayyybyabx.
.xyayyybyabx.
xxxxxxxxxxxxx
xayybpppbyyax
xayybpxpbyyax
xayabpppbayax
xayaaaaaaayax
.xxxxxxxxxxx.
""",
    "crystal":"""
.....xxx.....
....xwpax....
...xwwpaax...
..xwwwpaaax..
..xwwpaaaax..
..xwpaaaabx..
..xwpaabbbx..
..xwpabbbbx..
..xpabbbbbx..
...xabbbbx...
....xabbx....
.....xxx.....
""",
    "doorpin":"""
....xxxxx....
..xxyyyyyxx..
.xyyaaaaayyx.
.xyaxxxxxayx.
xyaxxxxxxxayx
xyaxxpppxxayx
xyaxxpppxxayx
xyaxxxxxxxayx
xyaxxxxxxxayx
xayyyyyyyyyax
xxxxxxxxxxxxx
"""}.items():
    for j in range(2):
        canvas(13,13)
        pal={'x':ink,'w':'ffffff','p':pale,'y':honey,'a':gold,'b':rust}
        if key=='crystal':pal.update(p='cfaaff',a='a166db',b='6c338d')
        if j:pal.update(p='defff2',y=mint,a=teal,b=sea)
        pixelgrid(grid,pal,0,0);sprite(key+str(j))

def lantern(x,y):
    for w,c in [(10,ink),(8,honey),(6,rust),(5,ink)]:oval(x,y-19,w,w,c)
    gem(x,y-10,21,14,ink);gem(x,y-10,17,12,gold);gem(x,y-11,12,8,honey)
    metal(x-16,y-12,33,32,'a64d26',honey,ink)
    metal(x-12,y-11,25,27,'f27c24',pale,rust)
    gem(x,y+2,10,15,'ffd751');gem(x,y+4,6,10,'fffddd')
    for a in [-1,1]:
        metal(x+a*15-2,y-12,5,30,gold,pale,rust)
        line((x+a*12,y-11),(x+a*6,y+16),rust,2)
    for h in [-14,16]:metal(x-20,y+h,41,5,gold,pale,rust)
    metal(x-14,y+21,29,4,rust,honey,ink)
    gem(x,y+21,4,6,teal);gem(x,y+21,2,4,mint)
canvas(72,72,'100f21')
for rr in range(34,4,-1):oval(36,36,rr,rr,tint('803833',1-rr/44))
lantern(36,36)
src.im.resize((216,216),Image.Resampling.NEAREST).save("art/icon.png")
canvas(368,116)
for j in range(110):
    x=r(19,348);y=r(7,105)
    if (x-184)**2+(y-43)**2>14000:dot(x,y,pick([rust,gold,sea]))
for a in [-1,1]:
    for b in range(3):
        line((184+28*a,36+b*6),(184+(112-b*24)*a,36+b*6),[rust,gold,rust][b],1)
        gem(184+(112-b*24)*a,36+b*6,5,2,honey)
lantern(184,34)
glyphs={'L':[64,64,64,64,64,64,64,65,127],'A':[8,20,20,34,34,62,65,65,65],'N':[65,97,81,81,73,69,69,67,65],'T':[127,73,8,8,8,8,8,8,8],'E':[127,65,64,66,126,66,64,65,127],'R':[124,66,65,66,124,72,68,66,65],'F':[127,65,64,66,126,66,64,64,64]}
for j,k in enumerate('LANTERNFALL'):
    for v,row in enumerate(glyphs[k]):
        for u in range(7):
            if row&(64>>u):
                x=44+j*26+u*3;y=71+3*v
                box(x-1,y-1,5,7,ink)
for j,k in enumerate('LANTERNFALL'):
    for v,row in enumerate(glyphs[k]):
        for u in range(7):
            if row&(64>>u):
                x=44+j*26+u*3;y=71+3*v
                box(x,y,4,5,rust);box(x,y,4,3,[pale,pale,pale,honey,honey,honey,gold,gold,gold][v])
                if v==8 or v==0:box(x-1,y,6,2,honey if v else pale)
for x in [26,342]:gem(x,84,9,12,rust);gem(x,84,6,9,gold);gem(x,84,4,6,teal);gem(x,84,2,4,mint)
src.im.save('art/logo.png')
canvas(640,360,'0b0d1a')
plate_x=136
src.im.alpha_composite(Image.open('art/logo.png'),(plate_x,112))
src.im.save('art/loading.png')

# Each table section meets its neighbor along the isometric axis.
for food in [False,True]:
    canvas(72,68)
    for x,y in [(3,30),(45,51),(64,39)]:
        metal(x,y,5,16,'70302a','bc7a47',ink)
        box(x,y+12,4,2,gold)
    for dy,c in [(6,ink),(5,'63332a'),(2,'995336'),(1,honey),(0,'b77446')]:
        poly([(0,29+dy),(24,17+dy),(70,40+dy),(46,52+dy)],c)
    for k in range(1,4):line((6*k,29-3*k),(46+6*k,52-3*k),'663430')
    poly([(5,27),(17,21),(63,44),(51,50)],'9e2745')
    for k in [7,15]: line((k,29-k//2),(46+k,52-k//2),gold)
    for x,y in [(20,31),(46,42)]:
        oval(x,y,9,4,coal);oval(x,y-1,8,4,'e3d9b7');oval(x,y-1,6,2,'a29a99')
        if food:
            oval(x,y-3,6,4,'8a3922');oval(x-1,y-5,5,3,'d2702d');box(x-3,y-7,4,2,honey)
            line((x+3,y-4),(x+8,y-8),pale,2)
        else:
            for j in range(7):oval(x+r(-4,5),y-r(1,5),2,2,pick([red,honey,'964274','728b42']))
    if food:
        for a in [0,6]:
            metal(34+a,15+a,4,16-a//2,'dbac74',pale,'883741')
            gem(36+a,12+a,2,5,'ff932f');gem(36+a,14+a,1,3,pale)
    else:
        metal(31,17,7,13,'337151','67bf76',ink);metal(33,11,3,7,'216049','73c37a',coal)
        metal(31,20,7,6,'f2d082',honey,rust)
    oval(52,35,3,1,rust);box(51,28,2,7,gold);oval(52,29,3,3,gold);oval(52,27,3,1,honey)
    for u,h in [(31,39),(55,51)]:
        line((u-1,h-3),(u+5,h-6),'572431',2)
        line((u-1,h-4),(u+5,h-7),silver)
    for u,v in [(9,27),(32,39),(55,49)]:
        gem(u,v,3,2,'742136');gem(u,v,2,1,'f7af65')
    box(50,27,5,1,'8b2244')
    if food:
        for u,v in [(15,26),(40,39),(45,40)]:
            gem(u,v,3,2,'55803b');line((u-1,v),(u+2,v-1),'abc946')
    else:
        box(32,18,1,7,'95d782');box(33,13,3,1,honey)
    sprite('feast' if food else 'table')
canvas(52,42)
for j in range(60):
    x=r(7,45);y=r(31,38)-round((1-abs(x-26)/21)*r(2,13))
    oval(x,y,4,2,'703030');oval(x,y-1,3,1,pick([gold,honey,'f4912a']));box(x-1,y-2,2,1,pale)
metal(22,16,5,11,gold,honey,rust);oval(24,13,8,7,gold);oval(24,10,8,3,honey);oval(24,10,6,2,rust)
gem(24,16,3,4,'cc3441');dot(23,15,pale)
sprite('treasure')

# Five hidden arenas. The clear space follows the ellipse used for movement.
def circle_pt(a,rad):
    return (320+round(rad*cos(a)),191+round(.5*rad*sin(a)))
# Hollow Heart has its own living border in rootbound.chamber.
for lv in [0,1,3,4]:
    canvas(640,360,ink)
    backdrop.depth(lv)
    c=['b58ce9','88bdcb','9db750','f8bc6a','95d7c9'][lv]
    for j in range(-5,6):
        for k in range(-3,4):
            x=k*88+(j%2)*44
            if x*x+(44*j)**2 < 274**2:plate('floor%d%d'%(lv,r(5)),320+x,213+j*22)
    for rad in [44,52,149,155,215,223]:
        src.d.ellipse((320-rad,191-rad//2,320+rad,191+rad//2),outline=rgb(tint(c,.55)))
    for j in range(24):
        a=pi*j/12
        line(circle_pt(a,155),circle_pt(a,166),tint(c,.62),2)
        if j%3==0:
            gem(*circle_pt(a,152),9,5,coal);gem(*circle_pt(a,152),6,3,c)
            line(circle_pt(a,44),circle_pt(a+pi*(.5 if lv%2 else .75),44),tint(c,.64))
    for j in sorted(range(40),key=lambda t:sin(t*pi/20)):
        a=j*pi/20
        x,y=circle_pt(a,258)
        if y>191 and abs(x-320)<45:continue
        if y<=191:
            plate('wall%d%d'%(lv,r(5)),x,y+21)
        else:
            plate('floor%d%d'%(lv,r(5)),x,y+22)
            rock(x,y+9,r(16,24),r(5,12),tint(c,.45))
        if lv==0:
            for b in [-1,0,1]:
                crystal(x+b*8,y+10,r(23,50) if y<191 else r(10,23),'9665cb','e2baff')
        elif lv==1:
            plate(['urn','bones','rubble','bones'][j%4],x,y+12)
            if y<191 and j%3==0:plate('pillar',x,y+4)
        elif lv==3:
            if y<191:plate(['banner','pillar','candles'][j%3],x,y+8)
            if j%3==0 and y>191:plate('treasure',x,y+8)
        else:
            plant(x,y+7,'flowers' if j%3 else 'fern')
            if j%2:plate('boulder' if y<191 else 'bones',x,y+10)
    if lv==3:
        for rad,col in [(43,ink),(40,gold),(38,'43254e'),(35,'7e3764')]:oval(320,39,rad,rad,col)
        for j in range(12):
            a=j*pi/6
            x=320+round(29*cos(a));y=39+round(29*sin(a))
            line((320,39),(x,y),gold,2);gem(x,y,5,6,ink);gem(x,y,3,4,mint if j%2 else honey)
        gem(320,39,12,17,honey);gem(320,39,10,14,red)
    src.im.save('art/vault%d.png'%lv)

# The markings match the five stories, including the gold tooth and torn banner.
for lv in range(5):
    canvas(24,24)
    gem(12,12,11,12,ink);gem(12,12,9,10,'452939')
    if lv==0:
        for a in [-1,1]:
            gem(12+5*a,14,4,6,gold);gem(12+5*a,13,2,4,honey)
        crystal(12,18,16,'e7a243',pale)
    elif lv==1:
        oval(12,10,8,7,ink);oval(12,10,7,6,'cfb390');oval(12,9,6,5,'f4dda4')
        for a in [-1,1]:oval(12+3*a,11,2,2,ink)
        gem(12,14,1,2,ink)
        for x in [8,11,14]:metal(x,16,3,4,'ffe12a' if x==8 else 'd6be96',pale,ink)
    elif lv==2:
        for radius,c in [(9,gold),(7,rust),(6,honey),(4,rust),(2,pale)]:oval(12,12,radius-2,radius,c)
        stroke([(9,12),(10,7),(14,6),(15,9)],pale)
        gem(17,4,3,3,'9bcd46')
    elif lv==3:
        poly([(4,5),(12,2),(20,5),(18,16),(12,21),(6,16)],honey)
        poly([(6,6),(12,4),(18,6),(16,15),(12,18),(8,15)],'a22e43')
        gem(12,11,4,5,gold)
        stroke([(14,3),(10,10),(14,11),(10,19)],ink,2)
    else:
        for j in [-1,0,1]:
            x=12+j*5
            poly([(x-4,4+abs(j)*2),(x+1,9),(x+4,20-abs(j)),(x-1,15)],gold)
            line((x-3,6),(x+2,16),pale)
    sprite('rune'+str(lv))

# The hand is free for the live weapon pivot and dodge frames.
for armor in range(12):
    for f in range(8):
        knight(f%4,f//4,-1,armor)
        sprite('suit%d_%d'%(armor,f))

# All weapons share the same grip origin (20, 57). The forge and combat
# use the same silhouettes so a dropped item is recognizable in either view.
for i,edge in enumerate(['cce6ff','e9b878','fff5a0','85e6ff','ff783d','a3f76d','eeb3ff','ffe3a0','68c9ff','ffac37','7ee39c','cb95ff','ff6446','ceadff']):
    canvas(41,72)
    dark=tint(edge,.36);mid=tint(edge,.7);lite=tint(edge,1.45)
    handle='844432' if i in [0,1,4,7,12] else '493857'
    long=i in [3,6,7,12]
    short=i in [5,13]
    metal(17,15,7,53,ink,ink,ink)
    metal(18,15,5,53,handle,gold,ink)
    box(19,17,1,48,tint(handle,1.8))
    for y in [29,32,39,42,45,62,66]:
        metal(17,y,7,3,gold,pale,rust)
    gem(20,67,5,5,ink);gem(20,67,4,4,gold);gem(20,67,2,3,edge)
    for y in range(51,62,3):line((18,y+1),(22,y),tint(handle,1.6))
    if i in [3,7]:
        # A narrow leaf point set straight into a long haft.
        canvas(41,72)
        metal(17,14,7,57,ink,ink,ink)
        metal(18,14,5,56,handle,tint(handle,1.75),dark)
        box(19,20,1,47,tint(handle,1.94))
        for y in [19,22,47,62,67]:metal(17,y,7,3,gold,pale,rust)
        for y in range(49,62,3):line((18,y+2),(22,y),tint(handle,1.8))
        for width,top,c in [(6,0,ink),(4,3,edge)]:
            poly([(20,top),(20+width,13),(21,20),(19,20),(20-width,13)],c)
        poly([(20,4),(20,17),(17,13)],lite)
        poly([(21,7),(23,13),(21,17)],mid)
        gem(20,20,3,3,dark);gem(20,20,2,2,lite)
        if i==7:
            poly([(22,22),(32,25),(34,32),(27,29),(22,27)],'bf3f38')
            line((22,25),(31,28),honey)
    elif i in [1,4]:
        for a in [-1,1] if i==4 else [1]:
            def blade(points,c):poly([(20+x*a,y) for x,y in points],c)
            blade([(0,10),(10,7),(15,1),(20,12),(20,23),(15,34),(11,27),(0,23)],ink)
            blade([(0,12),(12,8),(15,5),(18,12),(18,22),(15,30),(10,25),(0,22)],edge)
            blade([(0,12),(12,8),(14,13),(14,22),(11,25),(0,22)],dark)
            blade([(0,13),(11,10),(14,14),(10,20),(0,18)],mid)
            stroke([(20+a*15,6),(20+a*18,14),(20+a*18,21),(20+a*15,28)],lite,2)
            for y in [14,18]:gem(20+8*a,y,2,2,edge)
        if i==1:metal(10,11,10,12,'4b5272',silver,deep)
        gem(20,17,7,15,ink);gem(20,17,6,13,gold);gem(20,17,4,10,rust);gem(20,17,3,6,edge)
        gem(19,15,1,2,lite)
    elif i==11:
        for x in [4,11,25,32]:
            metal(x-2,4,9,25,ink,ink,ink)
            metal(x-1,6,7,21,mid,edge,dark)
            for y in [8,20]:metal(x-1,y,7,3,gold,honey,rust)
        gem(20,16,11,16,ink);gem(20,16,9,14,gold);gem(20,16,7,11,deep)
        stroke([(23,8),(17,16),(22,16),(18,23)],edge,3)
    elif i==10:
        stroke([(20,28),(12,23),(11,11),(20,5),(30,7),(36,13),(33,24)],ink,10)
        stroke([(20,28),(12,23),(11,11),(20,5),(30,7),(36,13),(33,24)],mid,6)
        stroke([(18,28),(9,23),(8,10),(20,2),(30,4),(38,13),(33,24)],lite,2)
        for y in [19,24,29]:gem(16,y,7,2,edge)
        poly([(31,21),(36,22),(30,29)],edge)
    else:
        offset=10 if short else 0
        height=22 if long else 48
        curve=8 if i in [2,9,12] else 0
        wide=4 if short or i in [3,6,7] else 7 if i in [8,12] else 5
        def blade(points,c):poly([(20+x,y+offset if y<25 and short else y) for x,y in points],c)
        blade([(0,height+2),(-wide-1,height),(-wide-1,14),(-curve,1),(wide+1,14),(wide+1,height)],ink)
        blade([(-wide,height),(-wide,14),(-curve,4),(wide,14),(wide,height)],dark)
        blade([(-wide,height),(-wide,14),(-curve,4),(0,14),(0,height)],edge)
        blade([(-wide,14),(-curve,4),(wide,14),(0,11)],lite)
        line((20-wide,14+offset),(20-wide,height-2),lite,2)
        for j in range(17+offset,height-4,6):gem(22,j,1,2,edge)
        if i in [6,8,9,12,13]:
            for a in [-1,1]:
                x=20+a*wide
                spike=2 if i in [6,12] else 16+offset
                poly([(x,height),(x+a*9,height-12),(x+a*8,spike),(x+a*4,height-15),(x,height-10)],ink)
                poly([(x,height-4),(x+a*7,height-12),(x+a*8,spike+4),(x+a*4,height-13),(x,height-9)],edge)
                line((x,height-4),(x+a*6,height-13),lite)
        for a in [-1,1]:
            x=20+a*(8 if long else 14)
            stroke([(20,height),(x,height-3),(x+a*2,height-7)],ink,6)
            stroke([(20,height),(x,height-3),(x+a*2,height-7)],gold,4)
            line((20,height-2),(x,height-5),honey,2)
            gem(x,height-5,2,3,edge)
        gem(20,height,7,7,ink);gem(20,height,6,6,honey);gem(20,height,4,5,dark);gem(20,height,3,3,edge);gem(19,height-1,1,1,lite)
    sprite('arm'+str(i))

# Woven, stepped pattern and gilt lantern motif in the hidden archive.
canvas(96,110)
metal(1,4,94,5,gold,honey,rust)
for x in [4,91]:gem(x,6,4,6,honey);gem(x,6,2,3,teal)
for x in range(10,86):
    y=104-abs(48-x)//2
    box(x,8,1,y-8,['322249','402854','442c5c','3b2752'][(x//3)%4])
    box(x,y-4,1,3,gold)
    if x%3==0:box(x,y,1,5,honey)
for x in [12,77]:
    metal(x,5,7,81,'ad5140',honey,rust)
    for y in range(11,86,8):gem(x+3,y,2,3,honey)
for x in range(20,77,4):box(x,12,2,2,gold)
for i in range(16):
    a=i*pi/8
    line((48+21*cos(a),48+22*sin(a)),(48+27*cos(a),48+29*sin(a)),gold,2 if i%2==0 else 1)
for w,c in [(22,honey),(20,rust),(19,sea),(16,deep)]:gem(48,47,w,w+8,c)
lantern(48,49)
for i in [-1,1]:
    for j in range(5):gem(48+i*(5+j*5),83-j*3,2,3,honey if j%2 else teal)
sprite('tapestry')

for i in range(12):
    for rear in range(2):
        knight(0,rear,-1,i,True)
        sprite('body%d_%d'%(i,rear))
import detail
rootbound.accents()
rootbound.chamber(False)
rootbound.chamber(True)
assert src.ay+src.ah<atlas.height
atlas.save('art/sprites.png')
with open("scripts/sprites.gd","w") as f:
    print('# Generated by tools/paint.py\nextends RefCounted\nconst RECTS = {',file=f)
    for k,v in rects.items():print('\t"'+k+'": Rect2'+str(v)+',',file=f)
    print("}",file=f)
print('Atlas height',src.ay+src.ah)
