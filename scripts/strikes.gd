extends RefCounted
## Enemy attack choreography. The only clocks are the combat timers. The
## release and its follow-through use the same landmarks at every frame rate.

const BOSS_INK=[
	Color("ff9a50"),Color("c1ed61"),Color("ff682d"),Color("ea75ff"),
	Color("9abaff"),Color("ff547e"),Color("ffce64"),Color("adddff")]
const INK=[
	Color("ff865e"),Color("c096ff"),Color("bbec62"),Color("ffad51"),
	Color("f885d5"),Color("81adff"),Color("d683ff"),Color("ff9060"),
	Color("ffaf4b"),Color("ff573d"),Color("ffc555"),Color("e574ff")]
const WHITE=Color("fff7dc")
const SHADOW=Color("25162d")

static func color(e):
	return BOSS_INK[e.boss] if e.boss>=0 else INK[e.kind]

# A tiny shower of directional sparks. Each is indexed by angle so it follows
# the same path between frames and never consumes the world's random stream.
static func sparks(g,p,dir,t,c,n=8):
	if t<=0. or t>=1.:return
	for i in n:
		var ray=dir.rotated((i*2.4-1.2))
		var v=ray*(12.+float((i*13)%22))*(1.-(1.-t)*(1.-t))
		var q=p+v+Vector2(0,t*t*9.)
		g.line(q-ray*(1.+7.*(1.-t)),q,Color(c,1.-t*t),2.2)
		if i%2==1:g.diamond(q,1,1,Color(WHITE,1.-t))

# Land the flash on the struck target, including the frame that defeats
# it. Its world anchor stays put if the camera moves during recovery.
static func contact(g,mark):
	var p=g.screen_pos(mark[0])-Vector2(0,mark[5])
	var dir=mark[1] if mark[1].length_squared()>.5 else Vector2.RIGHT
	var c=mark[2]
	var t=mark[3]/.21
	var k=mark[4]
	var pulse=1.-smoothstep(.07,.58,t)
	sparks(g,p,dir,t,c,9 if k>1. else 6)
	if pulse<.01:return
	g.Habitat.halo(g,p,37*k,c,pulse*.64)
	for j in 6:
		var ray=dir.rotated(j*PI/3.-.37+t*.35)
		var normal=ray.orthogonal()*pulse*k*2.8
		var peak=p+ray*(26. if j%3==0 else 15.)*(.61+.6*sin(PI*t))*k
		g.surface.draw_colored_polygon([p-normal,peak,p+normal],Color(c,.92*pulse))
		g.line(p,p.lerp(peak,.8),Color(WHITE,pulse),1.35)
	g.diamond(p,4*k*pulse,6*k*pulse,WHITE)

# A hot cutting edge and a wider, dimmer wake. Fractional segment lengths
# keep the tip with the weapon even on the first frame of a quick cut.
static func arc_cut(g,p,a,spin,length,sweep,alpha,c):
	if alpha<.035 or sweep<.02:return
	var v=Vector2.from_angle(a)
	var tip=p+v*length
	var prev=tip
	for i in range(1,15):
		var k=i/14.
		var ray=Vector2.from_angle(a-spin*sweep*k)
		var q=p+ray*(length-6.*k*k)
		var hot=alpha*(1.-.8*k)
		var w=1.-k*k
		g.line(prev,q,Color(c,.29*hot),1.+11.*w)
		g.line(prev,q,Color(c,.94*hot),1.+5.*w)
		g.line(prev+v*1.5,q+ray*1.5,Color(WHITE,hot),1.+w)
		if i%5==0:g.diamond(q+ray*(4.+i*.38),1,2,Color(WHITE,hot))
		prev=q
		v=ray
	g.glint(tip,3.*alpha,c)

static func weapon(g,e,grip,aim,wind,act):
	var side=-1. if e.facing else 1.
	var id=1 if e.boss==0 else 2 if e.boss==6 else 11 if e.kind==3 else 0
	var length=53. if e.boss>=0 else 36.
	var rest=-PI*.5+side*.54
	var a=rest
	var swing=e.swing>0.
	var raise=smoothstep(0.,.53,wind) if not swing else 1.-smoothstep(.53,1.,act)
	if e.wind>0. or swing or e.charge>0.:
		if e.move in g.Beasts.CHARGES:
			# The Bell Knight levels the point like a lance.
			var drive=maxf(raise,smoothstep(0.,.09,e.charge))
			a=lerp_angle(rest,aim.angle(),drive)
			length+=14.*drive if id==2 else 0.
			if e.charge>0.:g.glint(grip+aim*length,6.,color(e))
		elif e.move in g.Beasts.SHOCK:
			var at=g.screen_pos(e.p+g.from_plane(e.aim*.68))
			var t=smoothstep(0.,.18,.18-e.wind) if not swing else 1.
			var drop=t*(1.-smoothstep(.52,1.,act))
			var top=lerp_angle(rest,-PI*.5-side*.54,raise)
			a=lerp_angle(top,(at-grip).angle(),drop)
			var head=.77 if id==11 else .82
			length=lerpf(length,clampf(grip.distance_to(at)/head,24.,78.),drop)
			var flash=sin(t*PI*.5)*(1.-smoothstep(.0,.44,act))
			arc_cut(g,grip,a,side,length*head,1.45*t,flash,color(e))
		elif e.move not in g.Beasts.SHOTS:
			var prep=clampf(1.-e.wind/.14,0.,1.)
			var phase=.5+.5*minf(1.,act/.64) if swing else .5*prep
			var travel=smoothstep(0.,1.,phase)
			var sweep=2.36 if e.boss==0 else 1.95
			var offset=lerpf(-sweep,sweep,travel)
			# Interpolate toward a fixed impact bearing rather than wrapping
			# the whole cut around +/- PI at each frame.
			var point=g.screen_pos(e.p+g.from_plane(e.aim*(1.27 if e.boss>=0 else .92)))-Vector2(0,17)
			var angle_correction=angle_difference(aim.angle(),(point-grip).angle())
			var heading=aim.angle()+clampf(angle_correction,-1.14,1.14)
			if e.wind>0. and prep<.001:
				a=lerp_angle(rest,heading-side*sweep,raise)
			elif act>.64:a=lerp_angle(heading+side*sweep,rest,smoothstep(.64,1.,act))
			else:a=heading+side*offset
			var shine=minf(1.,wind*1.5)*smoothstep(.38,.75,wind)*(1.-prep)
			if shine>.1:g.glint(grip+Vector2.from_angle(a)*length,4.*shine,color(e))
			var alpha=smoothstep(.0,.28,phase)*(1.-smoothstep(.69,1.,phase))
			arc_cut(g,grip,a,side,length*(.81 if id==1 else .96),minf(2.2,2.*sweep*travel),alpha,color(e))
			if swing:sparks(g,point,aim,act,color(e),6)
		else:a=rest-side*.87*raise
	g.weapon(grip,a,length,id,e.facing)
	g.diamond(grip,3,3,SHADOW)
	g.diamond(grip-Vector2.ONE,2,2,g.GOLD if e.boss>=0 else g.SILVER)

static func bow(g,e,p,aim,wind,act):
	var d=aim if e.wind>0. or e.swing>0. else Vector2(-1 if e.facing else 1,0)
	var side=d.orthogonal()
	# Keep the draw for the entire windup, then let the string snap and settle.
	var draw=smoothstep(.0,.78,wind)
	var spring=sin(act*PI*5.)*(1.-act)
	var grip=p+d*(13.+draw*5.-spring*1.9)
	var nock=grip-d*(5.+draw*19.-spring*4.)
	g.limb(p,grip,Color("89a754"),side*4.)
	g.limb(p,nock,g.GOLD,-side*6.)
	for u in [-1,1]:
		var elbow=grip+side*u*8.-d*2.
		var tip=grip+side*u*(16.-draw*2.)-d*(7.+draw*2.)
		g.line(tip,nock,WHITE)
		var curve=PackedVector2Array([grip,elbow,tip,tip+d*3.+side*2.*u])
		g.surface.draw_polyline(curve,SHADOW,5.)
		g.surface.draw_polyline(curve,Color("d68643"),2.)
		g.diamond(tip,2,2,g.GOLD)
	if e.wind>0.:
		var point=nock+d*29.
		g.line(nock,point,SHADOW,3)
		g.line(nock,point,WHITE)
		for u in [-1,1]:g.line(nock+d*4.,nock+side*3.*u,g.FIRE,2.)
		g.surface.draw_colored_polygon([point+d*3.,point-d*4.+side*4.,point-d*4.-side*4.],g.GOLD)
		if draw>.93:g.glint(point,3.+sin(g.age*23.),g.FIRE)
	elif e.swing>0.:sparks(g,grip,d,act,g.GOLD,5)

static func close_attack(g,e,aim,act):
	var big=e.boss>=0
	var c=color(e)
	var radius=1.34 if big else .86
	var t=.5+.5*act if e.swing>0. else .5*clampf(1.-e.wind/.18,0.,1.)
	if t<=0. or t>=1.:return
	var target=g.screen_pos(e.p+g.from_plane(e.aim*(1.12 if big else .86)))-Vector2(0,17)
	var side=-1. if e.facing else 1.
	var alpha=smoothstep(.0,.26,t)*(1.-smoothstep(.61,1.,t))
	if e.move=="bite":
		# Hooking fangs approach from either side and recoil after contact.
		var snap=smoothstep(.08,.51,t)*(1.-smoothstep(.55,1.,t))
		var axis=aim.orthogonal()
		var at=target-aim*(1.-snap)*13.
		for sign_y in [-1.,1.]:
			var jaw=axis*sign_y
			var q=at+jaw*(24.-14.*snap)*radius
			var gum=PackedVector2Array()
			for j in range(-2,3):
				var root=q+(aim*j*7.-jaw*(j*j*.83))*radius
				var tip=root-(jaw*(7. if absi(j)!=1 else 13.)+aim*3.)*radius
				gum.append(root)
				g.surface.draw_colored_polygon([root-aim*3.*radius,root+aim*3.*radius,tip],Color(c,alpha))
				g.line(root+aim*2.*radius,tip,Color(WHITE,alpha),1.5)
			g.surface.draw_polyline(gum,Color(c,alpha*.66),2.)
	else:
		# Stagger three tapered, curved strokes. The middle talon crosses
		# the centre of the strike as the windup timer reaches zero.
		var turn=side*(-1. if e.move=="rend" else 1.)
		for j in [-1,0,1]:
			var size=(35.-abs(j)*4.)*radius
			var center=target-aim*(size-j*7.*radius)
			var phase=smoothstep(.04,.88,t-.042*j)
			var a=aim.angle()+turn*(phase-.57)*2.22
			arc_cut(g,center,a,turn,size,minf(1.4,phase*2.22),alpha,c)
	if e.swing>0.:sparks(g,target,aim,act,c,9 if big else 5)

static func slam(g,e,p,act):
	var c=color(e)
	var t=1.-pow(1.-act,2.)
	var r=62.*e.reach*t
	var alpha=1.-smoothstep(.28,1.,act)
	var center=g.screen_pos(e.p+g.from_plane(e.aim*.68))
	if act<.32:g.glint(center,18.*(1.-act/.32),c)
	if r<=1.:return
	g.ring(p,r,Color(c,alpha*.29),7.)
	g.ring(p,r,Color(c,alpha),2.)
	g.ring(p,r*.88,Color(WHITE,alpha*.58))
	for i in (16 if e.boss>=0 else 10):
		var v=Vector2.from_angle(i*2.4)*Vector2(1.,.5)
		var foot=p+v*r
		var height=(12.+i%5*4.)*sin(PI*act)
		if height<=1.:continue
		var point=foot+v.rotated(.26)*7.-Vector2(0,height)
		if e.boss in [1,3,4]:
			g.surface.draw_colored_polygon([foot-Vector2(5,0),point,foot+Vector2(5,0)],Color(c.darkened(.48),alpha))
			g.line(foot-Vector2(3,0),point,Color(c,alpha),2.)
		else:g.line(foot,point,Color(c,alpha*.64),2.)
		g.diamond(point,1.,2.,Color(WHITE,alpha))

static func rush(g,e,p,aim):
	var c=color(e)
	var near=g.planar(e.p-g.hero).length()<=1.07+8*g.PARRY
	var hot=g.DIAMOND if near else c
	var n=aim.orthogonal()
	var center=p-Vector2(0,32)
	var t=clampf(1.-e.charge/.4,0.,1.)
	for i in 10:
		var f=fposmod(i*.27+t*3.5,1.)
		var trail=center-aim*(12.+f*59.)+n*((i%2*2-1)*(14.+i*2.))
		g.line(trail,trail+aim*(26.-18.*f),Color(c,1.-f),2.+(i%3))
		if e.move=="dive":g.diamond(trail,3.,5.,Color(g.GOLD,1.-f))
	for a in [-1.,1.]:
		g.line(p-aim*42.+n*17.*a,p,hot,3.)
		g.line(p-aim*42.+n*17.*a,p,WHITE,1.)
	if near:g.ring(p,38,g.DIAMOND,2)

static func blast(g,e,wind,act):
	var center=g.screen_pos(e.target)
	var c=color(e)
	var travel=1.-smoothstep(.0,.25,e.wind) if e.wind>0. else 1.
	if e.move=="meteor":
		if e.wind>0.:
			var ball=center+Vector2(37.,-156.)*(1.-travel)
			for i in 5:
				var tail=ball+Vector2(i*4.-8.,0)
				g.line(tail,tail+Vector2(11.,-35.-11.*sin(i+g.age*22.)),Color(c,.45),7.)
			g.surface.draw_circle(ball,14.,c)
			g.surface.draw_circle(ball,9.,g.GOLD)
			g.diamond(ball,6.,10.,WHITE)
		else:
			g.ring(center,58.*act,Color(c,1.-act),4)
			sparks(g,center,Vector2.UP,act,c,14)
	else:
		var rise=maxf(.0,travel)*(1.-smoothstep(.44,1.,act))
		for i in 6:
			var ground=Vector2.from_angle(i*PI/3.)*Vector2(1.,.5)
			var dir=1. if ground.x>0. else -1.
			var foot=center+ground*(56.-(1. if e.swing>0 else wind)*12.-rise*15.)
			var height=4.+rise*(32.+i%3*8.)
			var point=foot+Vector2(-dir*13.*rise,-height)
			var bend=foot+Vector2(9.*dir,-height*.51)
			var vine=PackedVector2Array([foot,bend,point])
			g.surface.draw_polyline(vine,SHADOW,7.)
			g.surface.draw_polyline(vine,Color("8a592f"),5.)
			g.surface.draw_polyline(vine,Color(c,.76),2.)
			g.diamond(bend,4.,2.,c)
			g.diamond(point,2.,4.,g.GOLD)
		if e.swing>0.:sparks(g,center,Vector2.UP,act,c,11)


# Tie the gathering spell and the launched missile together through colour,
# shape and the number of rays. The teal outline stays reserved for parries.
static func focus(g,e,muzzle,aim,wind,act):
	var c=color(e)
	var big=e.boss>=0
	if e.swing>0.:
		sparks(g,muzzle,aim,act,c,12 if big else 7)
		g.surface.draw_arc(muzzle,3.+28.*act,0.,TAU,24,Color(c,1.-act),2.)
		return
	var target=g.screen_pos(e.target)+Vector2(0,4)
	var radius=39.-wind*22.
	for j in 4:
		var theta=j*PI/2+wind*1.1
		var hot=Color("ff7150") if wind<.75 else g.GOLD
		g.surface.draw_arc(target,radius,theta,theta+1.15,12,Color(hot,.9),2.)
		var dir=Vector2.from_angle(theta)
		g.line(target+dir*radius,target+dir*(radius+5),hot,2.)
	if e.move=="arrow":return
	var size=(21. if big else 13.)*(.5+wind*.5)
	if big:
		var spin=g.age*1.8
		for j in 6:
			var angle=j*PI/3.+spin
			g.surface.draw_arc(muzzle,size,angle,angle+.79,7,Color(c,.84),2.)
			var seal=muzzle+Vector2.from_angle(angle)*size
			g.diamond(seal,2,3,WHITE)
		for ray in e.rays:
			var d=g.screen_delta(g.from_plane(ray.dir)).normalized()
			var point=muzzle+d*(size+4.)
			for side in [-1.,1.]:g.line(point-d*4.+side*d.orthogonal()*3.,point,c,2.)
	# Pull particles inwards along a spiral, with the densest pulse just
	# before launch. The seer's orb is parented to its moving hand.
	for j in 7:
		var k=fposmod(j*.14+g.age*1.7,1.)
		var dir=Vector2.from_angle(j*TAU/7.+k*1.8+g.age)
		var q=muzzle+dir*size*(1.5-1.23*k)
		g.diamond(q,1.+k,1.+k*2.,Color(c,k))
	g.surface.draw_circle(muzzle,4.+wind*10.,Color(c,.24))
	g.glint(muzzle,2.+wind*6.,c)

static func missile(g,shot,p,d,parry):
	var c=color(shot.source)
	var n=d.orthogonal()
	var hot=g.DIAMOND if parry else c
	var pulse=sin(g.age*18.+p.x*.03)
	g.surface.draw_circle(p,10.,Color(hot,.17))
	g.surface.draw_arc(p,9.,0.,TAU,16,hot,2.5 if parry else 1.)
	match shot.style:
		"arrow":
			g.line(p-d*16.,p,SHADOW,4.)
			g.line(p-d*16.,p,g.GOLD,2.)
			for k in [-1.,1.]:g.line(p-d*11.,p-d*17.+n*3.*k,c,2.)
			g.surface.draw_colored_polygon([p+d*6.,p+n*4.-d*2.,p-n*4.-d*2.],hot)
			g.line(p,p+d*5.,WHITE,2.)
		"shards","thorns":
			g.surface.draw_colored_polygon([p+d*8.,p+n*5.-d*3.,p-d*11.,p-n*5.-d*3.],hot)
			g.surface.draw_colored_polygon([p+d*8.,p-d*2.,p-n*5.-d*3.],WHITE)
			if shot.style=="thorns":
				for side in [-1.,1.]:g.line(p-d*2.,p+n*7.*side-d*8.,hot,2.)
		"spirits":
			for side in [-1.,1.]:g.line(p+n*3.*side,p-d*14.+n*4.*pulse,Color(hot,.59),3.)
			g.surface.draw_circle(p,6.,WHITE)
			g.box(p.x-3,p.y+2,7,5,hot)
			for side in [-1,1]:g.box(p.x+2*side-1,p.y-1,3,3,SHADOW)
		"howl","chime":
			var a=d.angle()
			for j in 3:
				g.surface.draw_arc(p-d*6.*j,6.+2.*j,a-1.,a+1.,9,Color(hot,1.-j*.22),2.)
			g.diamond(p,3,4,WHITE)
		"spit","spores":
			for j in 4:
				var q=p+Vector2.from_angle(g.age*5.+j*PI/2)*4.5
				g.surface.draw_circle(q,3.,hot)
			g.surface.draw_circle(p,4.,WHITE)
			g.diamond(p-d*10.+n*4.*pulse,1.5,2.,c)
		"bolt":
			var path=PackedVector2Array([p,p-d*5.+n*4.*pulse,p-d*9.-n*4.*pulse,p-d*17.])
			g.surface.draw_polyline(path,hot,4.)
			g.surface.draw_polyline(path,WHITE,1.)
			g.glint(p,5.,hot)
		_:
			for i in range(-1,2):
				g.line(p+n*3.*i,p-d*(15.+6.*pulse-abs(i)*5.)+n*(6.*i+3.*pulse),Color(c,.69),4.)
			g.surface.draw_circle(p,6.,hot)
			g.surface.draw_circle(p,3.,WHITE)
