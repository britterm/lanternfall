"""Small landscape studies painted into the sprite atlas at build time.

Each study owns a private brush seed. Art changes never re-roll the rest
of the atlas or increase draw calls in the game.
"""
from random import Random
from math import cos, sin, pi
import pixel as src
from pixel import box, dot, gem, line, oval, poly, stroke, tint, ink, coal


def point(r, radius=33):
    # Uniform placement within a projected square.
    a, b = r.randint(-radius, radius), r.randint(-radius, radius)
    return 44+(a-b)//2, 22+(a+b)//4


def facets(r, x, y, w, h, col):
    """Split basalt. Separate planes catch reflected light near the top."""
    top = (x-w//3, y-h)
    back = (x+w//3, y-h+1)
    near = (x+r.randint(-w//4, w//4), y-h//2)
    shoulder = (x-w+2, y-h//2)
    foot = (near[0]-2, y+2)
    left, right = (x-w, y), (x+w, y)
    rim = (x+w-2, y-h//2+1)
    poly([left, shoulder, top, back, rim, right, foot], tint(col, .48))
    poly([left, shoulder, near, foot, (x-w+3, y+1)], tint(col, .71))
    poly([shoulder, top, back, near], col)
    poly([near, back, rim], tint(col, .86))
    stroke([shoulder,top,back], tint(col, 1.35))
    line(near, back, tint(col, 1.16))
    if w > 8:
        for n in range(3):
            u, v = x-w+3+n*2, y-h//2+n*2
            line((u,v), (u+w//3,v+1), tint(col, .53))
        for _ in range(w//3):
            box(x+r.randint(-w//3,w//4), y-h+2+r.randrange(max(1,h//3)),
                r.randrange(1,4), 1, tint(col,r.choice([.73,1.12])))
        if r.randrange(2):
            u = x+w//2
            stroke([(u,y-h+3),(u-2,y-h//2),(u+1,y-h//2+1),(u,y)], tint(col,.37))


def prism(x, y, height, width, lean, turquoise=False):
    """Quartz needles, with a translucent core and a secondary reflection."""
    if turquoise:
        shade, dark, mid, light, tip = '172545','194774','27889e','62dbcd','c7ffff'
    else:
        shade, dark, mid, light, tip = '261d4e','533283','8858cf','c98dff','fff3ff'
    tx, ty = x+lean, y-height
    h = min(height//2, width+3)
    apex = (tx,ty)
    ridge = (tx-lean//4,ty+h+2)
    l, r = (tx-width, ty+h), (tx+width,ty+h-1)
    poly([apex,l,(x-width,y-1),(x+1,y+2),(x+width,y-2),r],shade)
    poly([l,ridge,(x,y+1),(x-width+1,y-2)],mid)
    poly([r,ridge,(x,y),(x+width-1,y-2)],dark)
    poly([l,apex,ridge],light)
    poly([ridge,apex,r],mid)
    line((l[0]+1,l[1]), (x-width+2,y-4), light)
    line(apex,l,tip)
    line((x,y-3),ridge,mid)
    line(l,ridge,tip)
    if height>17:
        dot(r[0]-1,r[1],tip)
        stroke([(x-width+2,y-5),(tx+1,ty+h+5),(tx+2,ty+h+3)],light)
        box(tx-2,ty+h-1,1,4,tip)


def cavern_cliff(r,v):
    # Place strata across the existing rock, leaving the original silhouette.
    for x,y in [(21,40),(45,28),(65,40),(31,53),(56,55),(45,64)]:
        facets(r,x+r.randint(-4,4),y,r.randint(7,14),r.randint(8,18),
               r.choice(['474361','615581','534982','624f71','494b72']))
    if v in [3,6]:
        # Narrow calcite columns growing through the talus.
        x=27 if v==3 else 53
        for dx,h in [(-8,12),(6,18),(-2,29),(1,13)]:
            u=x+dx
            y=37+abs(dx)//2
            poly([(u-6,y),(u,y-h),(u+5,y+1)],'2b2544')
            poly([(u-5,y),(u,y-h+2),(u+2,y)],'604f7d')
            line((u-4,y-4),(u,y-h+2),'9782ae')
            line((u,y-h+7),(u+1,y-3),'79709d')
        for k in range(5):
            facets(r,x+r.randrange(-10,10),42+r.randrange(-2,3),r.randint(4,8),r.randint(3,8),'645888')
    if v in [1,4,7]:
        x,y = [(45,34),(43,34),(60,43)][[1,4,7].index(v)]
        cyan = v==7
        for dx,h,lean in [(-11,13,-4),(9,20,5),(-5,23,-4),(2,30,2),(5,13,3)]:
            prism(x+dx,y+abs(dx)//2+(4 if h==13 else 0),h,3 if h<20 else 5,lean,cyan)
            if v==4 and h>20:
                prism(x+dx+6,y+4,h-7,3,lean+3,True)
        for i in range(11):
            u=r.randint(-15,15)
            facets(r,x+u,y+5+abs(u)//3,r.randint(2,5),r.randint(3,7),
                   r.choice(['3e5774','478096'] if cyan else ['70538e','9b68bc','554373']))
    elif v in [0,5]:
        # A vein of copper in a shattered ledge.
        x = 22 if v==0 else 51
        for k in range(16):
            u=x+k+r.randrange(-3,3)
            y=36+k+r.randrange(-4,4)
            gem(u,y,3,2,'493041')
            gem(u,y-1,2,1,r.choice(['b55e46','a75040','8d5150']))
            dot(u-1,y-1,'e29c67')
    elif v==2:
        # Spiral fossil embedded in the exposed stone.
        prev=(43,36)
        for i in range(41):
            a=i*.29
            rad=1+i*.24
            p=round(43+cos(a)*rad),round(36+sin(a)*rad*.8)
            line(prev,p,'382e50',4)
            line(prev,p,'b08c91' if i%3 else '826777',2)
            prev=p
    for _ in range(10):
        x=r.randint(14,74)
        y=68-abs(x-44)//2-r.randrange(1,5)
        facets(r,x,y,r.randint(2,5),r.randint(2,5),r.choice(['443858','5b5279','685d7b']))


def cavern_path(r,v):
    # Sediment shelves and the occasional piece of fallen quartz.
    for _ in range(3):
        x,y=point(r,26)
        c=r.choice(['403954','564967','514763'])
        gem(x,y,11,5,c)
        for _ in range(8):
            u=x+r.randint(-7,7)
            t=y+r.randint(-4,4)
            box(u,t,r.randint(1,6),1,tint(c,r.choice([.88,1.13])))
    if v in [0,3,5]:
        x,y=point(r,18)
        # Shallow mineral pools reflecting the walls.
        for i in range(-4,6):
            w=17-abs(i)*2+r.randint(-4,2)
            u=x-w+r.randint(-2,2)
            box(u,y+i,w*2,1,'39354c' if i<0 else '65557d')
            box(u+2,y+i,2*w-4,1,'353453' if i<3 else '494469')
            if i in [-2,-1,2]:
                box(x+r.randint(-7,5),y+i,5+i,1,'7d7caa' if i==2 else '626292')
    else:
        x,y=point(r,24)
        for sign in [-1,1]:
            start=(x,y)
            for j in range(4):
                end=(start[0]+sign*r.randint(2,4), start[1]+r.randint(-2,2))
                line((start[0],start[1]+1),(end[0],end[1]+1),'746581')
                line(start,end,'2b263f')
                start=end
    if v==6:
        # A ripple of malachite bands in the worn path.
        x,y=point(r,16)
        for w,col in [(13,'3f3654'),(11,'514d65'),(9,'46586a'),(7,'486478'),(5,'32344d')]:
            oval(x,y,w,w//2,col)
        box(x-7,y-2,5,1,'74859b')
        box(x-1,y+3,6,1,'5c7d8f')
    if v==7:
        # Glimmer of a quartz seam along a fracture.
        x,y=point(r,12)
        for j in range(23):
            u=x+j-11
            t=y+round(sin(j*.4)*2+j*.26)-4
            gem(u,t,3,2,'392f4d')
            if j%4:
                box(u-1,t-1,2,1,r.choice(['8865a2','a183bc','574562']))
    x,y=point(r,32)
    for i in range(10):
        u=x+r.randint(-7,7)
        t=y+r.randint(-3,3)
        if abs(u-44)+2*abs(t-22)<36:
            facets(r,u,t,r.randint(2,5),r.randint(2,4),
                   '8258a5' if v==4 and i%3==0 else r.choice(['514661','76678a','60597a']))


def moss(r,x,y,size,autumn=False):
    leaf = r.choice(['945340','94603a','92574c'] if autumn else ['3d6e58','36595b','4e7959'])
    for i in range(size):
        px=x+r.randint(-6,6)
        py=y+r.randint(-2,3)
        gem(px,py,3,2,tint(leaf,.47))
        gem(px,py-1,2,1,tint(leaf,r.uniform(.72,1.2)))
        dot(px-1,py-2,tint(leaf,1.42))


def roundel(x,y,w,colors):
    dark, mid, light = colors
    for rad,c in [(w,dark),(w-1,mid),(w-3,dark)]:
        oval(x,y,rad,rad//2,c)
    for i in range(8):
        t=i*pi/4
        u=round(cos(t)*(w-2))
        v=round(sin(t)*(w-2)/2)
        line((x,y),(x+u,y+v),mid)
        box(x+u-1,y+v,2,1,light if i%2==0 else dark)
    gem(x,y,7,4,mid)
    gem(x,y,4,2,dark)
    dot(x,y-1,light)


def paving(r,v,castle):
    colors=('493d44','83644e','b99158') if castle else ('22334a','488381','78b9a8')
    # Worn stone grain and shallow chips lead into the relief.
    for xx,yy in [(44,11),(22,22),(66,22),(44,33)]:
        for i in range(12):
            u=xx+r.randint(-13,13)
            t=yy+r.randint(-3,3)
            c=src.im.getpixel((u,t))[:3]
            box(u,t,r.randint(2,4),1,tint(c,r.choice([.82,1.14])))
    if v==0:
        x,y=(44,11) if castle else (22,22)
        roundel(x,y,14,colors)
    elif v==1:
        for x,y in ([(44,33),(66,22)] if not castle else [(66,22)]):
            for k,c in [(15,colors[1]),(12,colors[0]),(10,colors[1]),(7,colors[0])]:
                gem(x,y,k,k//2,c)
            gem(x,y,4,2,colors[2])
    elif v==2:
        x,y=point(r,18)
        for i in range(-3,5):
            w=11-abs(i)+r.randint(-1,3)
            box(x-w,y+i,2*w,1,colors[0])
            box(x-w+r.randint(2,5),y+i,w,1,tint(colors[1],.72))
            if i%3==0:box(x+3,y+i,6,1,colors[1])
    elif v==3 or not castle:
        x,y=(22,22) if v==3 else (44,33)
        # Broken tesserae and submerged relief.
        for j in range(-3,4):
            for k in range(-2,3):
                if r.randrange(5)==0:continue
                gem(x+(j-k)*3,y+round((j+k)*1.5),3,2,colors[0])
                gem(x+(j-k)*3,y+round((j+k)*1.5)-1,2,1,tint(colors[1],r.uniform(.8,1.19)))
    if castle and v==4:
        # Faint marble seams and remnants of gold leaf in the limestone.
        for x,y in [(23,22),(43,11),(45,33),(65,22)]:
            stroke([(x-10,y+2),(x-2,y+1),(x+1,y-1),(x+7,y-1),(x+10,y-4)],'89756b')
            line((x,y-2),(x+6,y-2),'9b8069')
    if v!=0:
        x,y=point(r,23)
        current=(x,y)
        for j in range(5):
            next_point=(x+3*j,y+r.randint(-3,3))
            line((current[0],current[1]+1),(next_point[0],next_point[1]+1),colors[1])
            line(current,next_point,colors[0])
            current=next_point
    x,y=point(r,28)
    if castle:
        for _ in range(5):
            u=x+r.randint(-7,7)
            t=y+r.randint(-3,3)
            gem(u,t,2,1,'4d3a33')
            line((u,t-1),(u+3,t-2),r.choice(['aa663f','c6934e','81403b']))
    else:
        moss(r,x,y,10)
        for _ in range(7):
            x,y=point(r)
            box(x,y,r.randint(2,6),1,r.choice(['438c95','37616a','1d374d']))


def limestone(r,x,y,w,h,c):
    """Chipped corner stones on top of a wall, seen on three faces."""
    for side,k in [(-1,.58),(1,.78)]:
        pts=[(x,y),(x+side*w,y-w//2),(x+side*w,y-w//2-h),(x,y-h)]
        poly(pts,'1b1c2a')
        poly([(x+side,y-1),(x+side*(w-1),y-w//2-1),
              (x+side*(w-1),y-w//2-h),(x+side,y-h)],tint(c,k))
        for i in range(w):
            off=r.randrange(2,w-1)
            box(x+side*off,y-off//2-r.randint(2,h-1),2,1,tint(c,k*r.uniform(.7,1.27)))
    gem(x,y-h-w//2,w,w//2,'2b2132')
    gem(x,y-h-w//2,w-1,w//2-1,c)
    stroke([(x-w+1,y-h-w//2),(x,y-h-w+1),(x+w-2,y-h-w//2-1)],tint(c,1.32))
    line((x-w+3,y-h-w//2+1),(x,y-h-1),tint(c,1.18))
    for j in range(w//3):
        box(x+r.randint(-w//2,w//2),y-h-w//2+r.randint(-1,1),
            2,1,tint(c,r.uniform(.72,1.19)))
    if r.randrange(3)==0:
        stroke([(x+2,y-h-w//2),(x-1,y-h-2),(x+3,y-h-2),(x+1,y-2)],tint(c,.41))


def ruin_guardian(x,y):
    """The blind oracle carved in the keystone."""
    for w, shade in [(11,'152339'),(10,'44676f'),(8,'355265')]:
        poly([(x-w,y-10),(x+w,y-10),(x+w-2,y+4),(x,y+10),(x-w+2,y+4)],shade)
    for a in [-1,1]:
        stroke([(x,y-5),(x+a*6,y-8),(x+a*9,y-8)],'90aba3',2)
        stroke([(x+a*2,y-1),(x+a*7,y-4),(x+a*8,y-3)],'172941',3)
        line((x+a*3,y-2),(x+a*6,y-3),'75ebcd')
        line((x+a*6,y+1),(x+a*2,y+5),'57797a',2)
        box(x+a*11-1,y-6,3,10,'234353')
        line((x+a*11,y-6),(x+a*11,y),'6f928a')
    gem(x,y,2,4,'9bad98')
    line((x-3,y+5),(x+3,y+5),'1c2e41')
    gem(x,y-9,4,5,'18324a')
    gem(x,y-10,3,4,'8c805d')
    gem(x,y-10,1,2,'88dbba')


def palace(r,v):
    # Coping stones, elevated merlons and the remnants of the royal standard.
    for x,y in [(15,24),(32,15),(52,14),(72,23),(44,35)]:
        if y<20 and v!=3:continue
        if y>30 and v not in [1,2,3]:continue
        limestone(r,x,y,11,min(y-10,r.randint(7,12)),r.choice(['8d7881','807485','997976']))
    if v in [0,2]:
        x,y=(40,14) if v==2 else (45,23)
        limestone(r,x,35,14,11,'816766')
        for sign in [-1,1]:
            box(x+11*sign-1,y-10,3,17,'37222d')
            box(x+11*sign-1,y-10,1,15,'976146')
        # Embroidered pennants hung from the battlements.
        for k,c in [(11,coal),(10,'c69555'),(8,'721e3c')]:
            poly([(x-k,y-k),(x+k,y-k),(x+k-2,y+5),(x,y+k+3),(x-k+2,y+5)],c)
        box(x-13,y-11,27,2,'743b36')
        box(x-13,y-12,27,1,'e8bc70')
        gem(x,y,6,8,'b37b40')
        gem(x,y,4,6,'593448')
        for a in [-1,1]:line((x,y+3),(x+4*a,y-4),'e4ad63',2)
        box(x-1,y-6,2,10,'ffcc7d')
    else:
        for x,y in [(29,24),(58,21)]:
            for _ in range(5):
                facets(r,x+r.randint(-8,8),y+r.randint(-2,5),r.randint(3,6),r.randint(3,6),'8f7771')
        if v==4:moss(r,49,27,14,True)


def sanctuary(r,v):
    for x,y in [(24,24),(62,26)]:
        if v==3 and x<40:continue
        limestone(r,x,y,r.randint(9,14),r.randint(5,9),r.choice(['558488','5b8a83','447280']))
    if v==1:
        roundel(44,19,17,('1b3147','477073','8dbe9f'))
        for i in range(3):
            px=37+i*5
            box(px,18,2,3,'234055')
            dot(px,18,'94cdad')
    elif v==4:
        ruin_guardian(44,21)
    elif v==2:
        # A toppled capstone split along an old drainage seam.
        for j in range(3):
            limestone(r,44,33-j*5,10-j,6,'55797d')
        gem(44,14,6,3,'365765')
        gem(44,14,4,2,'2b454e')
        for j in range(7):
            facets(r,38+r.randint(-6,12),34+r.randrange(-3,2),r.randint(3,5),r.randint(2,5),'617277')
    elif v==3:
        # Inlaid water channel descending from a split stone spout.
        for w,c in [(8,'284354'),(6,'277685'),(4,'419da2')]:
            stroke([(46,12),(29,21),(41,26),(25,34)],c,w)
        for i in range(9):
            u=21+i
            t=32+i//2
            box(u,t,1,r.randrange(8,19),r.choice(['286571','70d0b9','3b9d96']))
            dot(u,t,'94e9d1')
    else:
        for x,y,h in [(38,32,19),(49,32,17),(44,30,24)]:
            prism(x,y,h,4,(x-44)//2,True)
        for _ in range(6):
            facets(r,44+r.randint(-11,11),34+r.randrange(-3,2),r.randint(3,5),r.randint(2,5),'4c7e84')


def rampart(r,v,castle):
    # Inlaid band following both planes of the block.
    for side in [-1,1]:
        def iso(dist,dy):
            return 44+side*dist, 43-dist//2+dy
        for height, color in enumerate(['302639','9a794f','695043','332338'] if castle
                                      else ['1f223d','608082','345062','1a2339']):
            line(iso(0,height),iso(43,height),color)
        for j in range(5,43,9):
            x,y=iso(j,1)
            box(x,y,2,3,'54313a' if castle else '1b3040')
            dot(x,y,'cf9a56' if castle else '80b89c')
        # Recessed panels and carved quatrefoils.
        for dist in [10,31]:
            x,y=iso(dist,10)
            if castle:
                color = 'f4b95b' if v in [0,3] and side==1 else '685365'
                for off,h in [(5,9),(4,6),(3,4)]:
                    poly([(x-off,y+off*side//2+5),(x-off,y-2+off*side//2),(x,y-h),
                          (x+off,y-2-off*side//2),(x+off,y-off*side//2+5)],
                         ['45313e','95705b','271b31'][5-off])
                box(x-1,y-3,2,7,color)
                line((x-3,y+side),(x+2,y-side),color)
                dot(x-1,y-2,tint(color,1.39))
            else:
                for k,c in [(6,'1b243e'),(5,'46656e'),(4,'263a52'),(2,'58a09b' if v%2 else '38546c')]:
                    gem(x,y,k,k,c)
                dot(x,y-2,'9cb9ae')
    if castle:palace(r,v)
    else:sanctuary(r,v)
    for _ in range(3):
        x=r.randint(12,76)
        y=42-abs(44-x)//2-r.randint(0,7)
        moss(r,x,y,8)
        if castle and r.randrange(3):continue
        for i in range(r.randint(5,18)):
            if r.randrange(5)==0:x+=r.choice([-1,1])
            dot(x,y+i,'142436')
            if i%3==0:
                side=r.choice([-1,1])
                line((x,y+i),(x+side*3,y+i+2),'497c58',2)
                dot(x+side,y+i,'6e9f63')


def tuft(r,x,y,h):
    """Thin curved blades in clustered clumps."""
    for a in [-1,1,0]:
        u=x+r.randint(-2,2)
        end=u+a*r.randint(2,4)
        top=y-h+r.randint(-2,2)
        line((u,y+1),(end,top),'183431',2)
        line((u,y),(end,top),r.choice(['356647','4a7a40','33583c']))
        dot(end,top,r.choice(['78934d','6d9f60','9eba60']))


def woodland_path(r,v):
    # Shadow patches under the canopy. Sprays of tiny grass overlap their rims.
    for _ in range(4):
        x,y=point(r,26)
        c=r.choice(['263731','454636','264737','413d32','475336'])
        for _ in range(16):
            u=x+r.randint(-8,8)
            t=y+r.randint(-4,4)
            gem(u,t,r.randint(2,6),r.randint(1,3),tint(c,r.uniform(.84,1.11)))
    if v in [2,4]:
        x,y=point(r,13)
        # A fallen branch and golden needles.
        path=[(x-16,y-4),(x-5,y+2),(x,y+2),(x+13,y+6)]
        stroke(path,'1e3028',4)
        stroke(path,'745837',2)
        line((x-2,y+1),(x+5,y-6),'51352d',2)
        line((x-15,y-5),(x-7,y-1),'967144')
    for k in range(8):
        x,y=point(r,31)
        if k<4:
            tuft(r,x,y,r.randint(3,6))
        else:
            for _ in range(3):
                u=x+r.randint(-5,5)
                t=y+r.randint(-2,2)
                c=r.choice(['966437','a88942','698143','5c6144','274331'])
                gem(u,t,3,2,tint(c,.45))
                line((u-2,t),(u+1,t-1),c,2)
                dot(u,t-2,tint(c,1.34))
    if v==1:
        x,y=point(r,23)
        for _ in range(4):
            u,t=x+r.randint(-6,6),y+r.randint(-4,3)
            box(u,t-2,1,3,'587837')
            gem(u,t-3,2,2,'795390')
            gem(u,t-4,2,1,'c18cb1')
            dot(u,t-4,'f2db87')


def fir(r,x,y,h,span,palette):
    # Needle fans descend in alternating layers. The shaded side always
    # recedes under the bough above, with scattered moonlight on the left.
    deep, blue, green, mint, rim=palette
    oval(x,y+1,span-1,5,'12202b')
    for side in [1,-1]:
        root=[(x+side*2,y-13),(x+side*6,y-1),(x+side*13,y+1)]
        stroke(root,'11202b',5)
        stroke(root,'523333',3)
        line(root[0],root[1],'785139')
    box(x-5,y-h+8,11,h-5,'131624')
    box(x-3,y-h+8,6,h-6,'53312f')
    for n in range(12):
        u=x+r.randint(-3,3)
        b=y-r.randrange(18)
        line((u,b),(u-1,b-r.randrange(4,11)),r.choice(['271d28','865339','442935']))
    for tier in range(6):
        yy=y-int(h*(.23+.116*tier))
        width=max(6,int(span*(1-tier*.136)))
        tip=yy-round(h*.185)
        poly([(x-width,yy),(x,tip),(x+width,yy),(x+3,yy+7),(x-7,yy+5)],deep)
        for side in [1,-1]:
            w=width-r.randrange(3)
            branch=[(x,tip+4),(x+side*(w//3),tip+8),(x+side*w,yy+2)]
            stroke(branch,deep,5)
            stroke(branch,blue,3)
            # Long hanging clumps break the triangular pine silhouette.
            for i in range(w,0,-3):
                u=x+i*side
                t=round(tip+(yy-tip)*i/w)+r.randint(1,4)
                length=r.randint(4,9)
                p=[(u-side*4,t-4),(u+side,t-1),(u+side*4,t+length-2),
                   (u+side,t+length-3),(u+side,t+length),(u-side*3,t+length-2)]
                poly(p,deep)
                c=blue if side==1 else green
                poly([(u-side*4,t-4),(u,t-2),(u+side*3,t+length-4),
                      (u-side*2,t+length-5)],c)
                stroke([(u-side*4,t-3),(u,t-1),(u+side*3,t+3)],green if side==1 else mint,2)
                line((u-side*3,t-3),(u,t+1),green if side==1 else mint)
                if i%3:
                    line((u,t),(u+side*2,t+4),green)
                    box(u,t+2,2,1,mint if side==-1 else green)
                if side==-1 and r.randrange(3)==0:
                    box(u,t-2,2,1,rim)
                if i%2==0:dot(u+2*side,t+length-2,green)
        for i in range(5):
            u,t=x+r.randint(-4,3),tip+3+i*2
            line((u,t),(u-3,t+3),r.choice([blue,green,mint]),2)
            dot(u-1,t-1,mint)
    line((x,y-h+1),(x,y-h+9),blue,3)
    # Scattered moonlit needles on the shaded lower limbs.
    for _ in range(36):
        dy=r.randint(int(h*.2),int(h*.75))
        span_at_y=max(3,round(span*(1.-dy/h)))
        dx=r.randint(-span_at_y,span_at_y)
        u,t=x+dx,y-dy
        direction=1 if dx>0 else -1
        line((u,t),(u+direction*2,t+2),blue,2)
        line((u,t-1),(u+direction,t),green)
        if dx<0 and r.randrange(3)==0:dot(u,t-1,mint)
    for n in range(4):
        u=x+(1 if n%2 else -1)*(n+1)
        line((x,y-h+1+n*2),(u,y-h+4+n*2),green,2)
        dot(u,y-h+3+n*2,rim)


def forest(r,v):
    src.im.paste((0,0,0,0),(0,0,*src.im.size))
    gem(44,76,44,22,'172b29')
    for _ in range(24):
        x,y=point(r,38)
        gem(x,54+y,4,2,r.choice(['16342e','273d30','354632']))
    pine=['0b1929','143b37','21604a','43855b','7fa36e']
    cedar=['0b1929','153240','245165','31737c','64aab1']
    if v==3:
        # A broken, ivy-bound trunk surrounded by new saplings.
        fir(r,21,65,61,18,pine)
        fir(r,65,65,53,20,cedar)
        poly([(30,83),(35,63),(39,44),(34,20),(42,26),(47,13),(50,26),
              (55,22),(52,39),(53,63),(60,83)],'191e29')
        for j in range(7):
            u=38+j*2
            stroke([(u+r.randrange(3),r.randrange(25,36)),(u+3,46),(u,69),(u+j-4,80)],
                   r.choice(['463038','624735','503437','6f5341']),2)
        for i in range(4):
            moss(r,r.choice([40,50]),36+13*i,8)
        for u,t in [(37,45),(34,51),(57,60)]:
            oval(u,t,5,3,'422737')
            oval(u,t-1,5,2,'b76538')
            box(u-3,t-2,4,1,'ed9954')
        fir(r,27,81,42,14,pine)
    else:
        fir(r,21,65,r.randint(48,62),18,r.choice([cedar,pine]))
        fir(r,67,68,r.randint(51,65),18,r.choice([cedar,pine]))
        fir(r,44+r.randint(-6,6),82,r.randint(66,80),23,cedar if v==2 else pine)
    for _ in range(12):
        x=r.randint(12,76)
        y=91-abs(x-44)//2-r.randrange(6)
        tuft(r,x,y,r.randint(4,8))
    if v in [1,3]:
        for x,y in [(51,86),(45,84),(38,85)]:
            box(x-1,y-6,3,7,'5a5945')
            box(x-1,y-6,1,5,'ddaa6d')
            oval(x,y-6,4,2,'592937')
            oval(x,y-7,4,2,'bd4d3c')
            dot(x-1,y-8,'ffbb76')
            dot(x+1,y-7,'f89d75')


def water(r,v):
    for n in range(10):
        x,y=point(r,33)
        w=r.randint(4,8)
        shade=r.choice(['123953','255771','144359'])
        for j in range(-3,4):
            box(x-w+abs(j),y+j,w*2-abs(j)*2,1,shade)
        box(x-w+2,y+3,w,1,'247185')
        box(x+2,y-3,w,1,'449398')
    for _ in range(6):
        x,y=point(r,29)
        stroke([(x-6,y+2),(x-1,y+2),(x+2,y),(x+7,y)],r.choice(['328698','47a1ad','246176']))
        box(x+2,y,3,1,'6bbdb9')
    if v in [1,3,6]:
        x,y=point(r,19)
        for w,col in [(15,'2a819a'),(10,'3d9baa')]:
            for j in [0,1]:
                coords=[]
                for t in range(20):
                    a=j*pi+(.5 if not j else .3)+t*.116
                    coords.append((x+round(w*cos(a)),y+round(.31*w*sin(a))))
                stroke(coords,col)
        box(x-3,y,6,1,'a9e5d5')


def chasm(r):
    for _ in range(18):
        x,y=point(r,31)
        facets(r,x,y,r.randint(4,11),r.randint(3,7),
               r.choice(['1c162e','171328','130e24','22192e']))
    x,y=point(r,28)
    for i in range(3):
        u=x+r.randint(-5,5)
        t=y+r.randint(-4,4)
        dot(u,t,'694052')
        dot(u,t+1,'36243c')


def decking():
    def pt(i,k):
        return (44+round((i-k)*5.5),round((i+k)*2.75))
    for i in range(8):
        for off in [.35,.59,.7]:
            start=(i*3+int(off*11))%6
            line(pt(i+off,start),pt(i+off,start+2),'995136' if off==.59 else '512e31')
    for k in [1,7]:
        for offset,c in [(-.17,'592f2c'),(-.1,'cb8e51'),(.2,'492329')]:
            line(pt(0,k+offset),pt(8,k+offset),c)
        for i in range(8):
            x,y=pt(i+.5,k)
            gem(x,y,2,2,'3c2531')
            box(x-1,y-1,2,2,'8a6750')
            dot(x-1,y-1,'ebbd78')


def tapestry():
    # The pattern repeats edge to edge along the castle's main aisle.
    for i in [0,1]:
        for j in range(8):
            x=7+5*j+i*39
            y=24-round(j*2.5)-i*3
            gem(x,y,3,2,'3a1b31')
            gem(x,y,2,1,'ce7744')
    roundel(44,22,17,('532338','bb6444','f4c16e'))
    for a in [-1,1]:
        x,y=44+a*18,22-a*9
        gem(x,y,6,3,'a85043')
        gem(x,y,4,2,'661c34')
        gem(x,y,2,1,'d0915f')


def terrain_detail(key):
    if key.startswith(('wall','floor')):
        if not key[-2:].isdigit() or key[-2]=='2':return
    elif key not in ('bridge','runner') and not (key.startswith(('river','chasm')) and key[-1].isdigit()):
        return
    r=Random('Lanternfall terrain '+key)
    if key.startswith('wall'):
        level,v=int(key[-2]),int(key[-1])
        if level==0 and src.im.height==72:cavern_cliff(r,v)
        elif level in [1,3]:rampart(r,v,level==3)
        elif level==4:forest(r,v)
        return
    # Never spill outside a walkable cell, regardless of tile draw order.
    alpha=src.im.getchannel('A')
    if key.startswith('floor'):
        # Crop old stray leaf tips that reached over neighbouring paths.
        for x in range(88):
            for y in range(44):
                if abs(x-44)+2*abs(y-22)>45:
                    alpha.putpixel((x,y),0)
        level,v=int(key[-2]),int(key[-1])
        if level==0:cavern_path(r,v)
        elif level in [1,3]:paving(r,v,level==3)
        elif level==4:woodland_path(r,v)
    elif key.startswith('river'):water(r,int(key[-1]))
    elif key.startswith('chasm'):chasm(r)
    elif key=='bridge':decking()
    elif key=='runner':tapestry()
    src.im.putalpha(alpha)
