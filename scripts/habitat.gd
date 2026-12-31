extends RefCounted
## Local accents use simulation time and world positions so swaying plants
## stay rooted when the camera pans, and pause with the rest of the room.
const SAP=Color("ffe381")
const SPORE=Color("79ffd2")
const LILAC=Color("e5a0ff")
const WATER=Color("82d5ef")
const BRIAR=preload("res://art/briar.png")

static func halo(g,p,r,c,alpha):
	g.spr("aura",p+Vector2(0,r),r/32.,Color(c,alpha))

# Project the wind along the length of a frond. Its base stays pinned.
static func sway(g,id,p,lean,scale=1.,hanging=false,tint=Color.WHITE):
	var extent=g.S[id].size
	var axis=Vector2(lean,1.)*scale
	g.surface.draw_set_transform_matrix(Transform2D(Vector2(scale,0.),axis,g.shake+p.round()))
	g.spr(id,Vector2(0,extent.y if hanging else 0),1.,tint)
	g.surface.draw_set_transform(g.shake)

static func pollen(g,p,phase,c):
	for j in 4:
		var u=fposmod(phase*.22+j*.268,1.)
		var at=p+Vector2(sin(phase+j*3.7+u)*12.+6.*cos(u*4.),-u*38)
		var a=sin(PI*u)
		g.diamond(at,1.25,1.7,Color(c,a*.94))
		if j==1:halo(g,at,9.,c,.43*a)

static func moth(g,p,phase,scale=1.):
	var n=Vector2(sin(phase*1.19)*24+cos(phase*2.32)*11,sin(phase*2.8)*7+cos(phase*.84)*9)
	var from=(p+n-g.screen_pos(g.hero)+Vector2(0,20))
	var scatter=1.-smoothstep(0.,57.,from.length())
	var wing=int(phase*16+scatter*7)%4
	var fly=p+n+from.normalized()*scatter*27+Vector2(0,-21*scatter)
	halo(g,fly,19*scale,SPORE,.41)
	g.spr("moth"+str(wing),fly+Vector2(0,6)*scale,scale)

static func wall_life(g,p,n,i,shade):
	var phase=(absi(hash(n))%1487)*.023
	var angle=g.age+phase
	var near=p-g.screen_pos(g.hero)
	var wake=clampf(1.-near.length()/90.,0.,1.)
	var breeze=sin(angle*1.72)*.11+cos(angle*2.8)*.046
	# A second, quicker motion near the player makes the leaves brush aside.
	var bend=breeze+signf(near.x)*wake*.29
	var rise=[0,7,11,-3,12,-5,4,3][i]
	var a=1. if i%2 else -1.
	var anchor=p+Vector2(12*a,-40-rise)
	if i in [0,4,6]:
		var cap=p+Vector2(8,-39)
		var c=LILAC if i==6 else SPORE
		halo(g,cap,31,c,(.43+.21*sin(angle*2.))*shade.a)
		if shade.a>.6:pollen(g,cap,angle,c)
	if i in [1,2,3,5,7]:
		sway(g,"liana"+str(i%3),anchor,bend,.77+.16*sin(phase),true,shade)
		if i in [1,3]:
			var d=fposmod(phase+.31*g.age,1.)
			var drop=anchor+Vector2(bend*26,26+18*pow(d,7.))
			g.diamond(drop,1.6,2.5,Color(SAP,shade.a*(1.-smoothstep(.8,1.,d))))
	if i in [2,3,7]:
		var spot=p+Vector2(-a*10,-16-rise)
		var pulse=1.+.06*sin(phase+g.age*2.3)
		sway(g,"bud",spot,-bend,pulse*.9,false,shade)
		halo(g,spot-Vector2(bend,1)*21,32,SPORE,(.35+.21*cos(angle*2.3))*shade.a)
	if shade.a>.6 and (i==2 or i==4):
		moth(g,p+Vector2(0,-46-rise),angle,.76)
	if i%3==0:
		sway(g,"lush"+str(i%4),p+Vector2(12*a,7),-bend,.85,false,shade)

static func roots_underfoot(g,p,n,i):
	var v=absi(hash(n))
	var phase=g.age+(v%573)*.11
	var delta=p-g.screen_pos(g.hero)
	var near=1.-smoothstep(0.,69.,delta.length())
	if v%5==0:
		var spot=p+Vector2(11 if i%2 else -11,4)
		var bend=.13*sin(phase*2.35)+near*.38*signf(delta.x)
		sway(g,"lush"+str(i%4),spot,bend,.58,false,Color("b4ce8d"))
	if v%9==0 or near>.2:
		var veil=p+Vector2(11*sin(phase*1.41),-5)
		var f=(.55+.45*sin(phase*2.7))*(.57+.43*near)
		halo(g,veil,22,SPORE,.29*f)
		for j in 3:
			var spark=veil+Vector2(9*cos(j*1.3+phase),4*sin(j*2.12+phase*1.5))
			g.diamond(spark,1.2,1.5,Color(SPORE,f))
	if v%13==1:
		moth(g,p+Vector2(11,-20),phase,.65)

static func water(g,p,n,river):
	var k=absi(hash(n))
	var phase=k%871*.036+g.age*(.45+.06*(k%6))
	if river:
		for i in 3:
			var v=p+Vector2(16*cos(phase+i*5),9*sin(phase+i*4.42))
			g.line(v,v+Vector2(5+i*2,-1),Color(WATER,.4+.33*cos(phase*4+i)))
		if k%4==0:
			var t=fposmod(phase,1.)
			g.ring(p,2+11*t,Color(WATER,.62*(1.-t)))
	elif k%3==0:
		var t=fposmod(phase*.36,1.)
		var spot=p+Vector2(8*sin(2*phase),9-23*t)
		g.diamond(spot,1,2,Color(LILAC,.84*sin(t*PI)))

static func floor_detail(g,p,n,i):
	var k=absi(hash(n))
	var phase=g.age*.93+(k%533)*.21
	match g.depth:
		0:
			if k%7==1:
				var u=fposmod(phase*.41,1.)
				var c=Color("b09bf1")
				if u<.38:
					var q=p-Vector2(0,81.-81*pow(u/.38,2.))
					g.line(q-Vector2(0,4),q,Color(c,.72),1.3)
				else:g.ring(p,2.+(u-.38)*18,Color(c,(1.-u)*.76))
		1:
			if i in [1,2,4]:
				var wave=Vector2(sin(phase*2)*5,sin(phase)*3)
				g.line(p+wave,p+wave+Vector2(9,0),Color(WATER,.65))
				if i==2:
					var u=fposmod(phase*.48,1.)
					g.ring(p,2+13*u,Color(WATER,(1.-u)*.48))
		2:roots_underfoot(g,p,n,i)
		3:
			if k%9==1:
				# Dust in the angled light from the castle windows.
				var top=p+Vector2(59+sin(phase)*4,-121)
				for band in [0,1]:
					var step=Vector2(12*band,0)
					g.surface.draw_colored_polygon([p+step-Vector2(9,0),top+step,top+step+Vector2(6,0),p+step+Vector2(2,0)],Color(SAP,.065+.016*sin(phase*2)))
				for j in 5:
					var v=p.lerp(top,fposmod(j*.211+phase*.12,1.))+Vector2(8*sin(phase+j),0)
					g.diamond(v,1,1,Color(SAP,.69))
		4:
			if k%9==1 and g.burn<0:
				var pos=p+Vector2(17*cos(phase*1.4),-13+8*sin(phase*3.))
				halo(g,pos,16,SAP,.62+.33*cos(phase*4))
				g.diamond(pos,1.5,1.5,SAP)

static func candle(g,tip,phase):
	var wave=sin(phase*10.)+sin(phase*16.5)*.55
	halo(g,tip,16,SAP,.48+.13*wave)
	var point=tip+Vector2(1.5*wave,-3.-absf(wave))
	g.line(tip+Vector2(0,2),point,g.FIRE,2)
	g.line(tip+Vector2(0,2),point.lerp(tip,.48),g.WHITE,1)

static func canopy(g):
	var t=g.age
	var bloom=g.area=="vault"
	for side in [-1,1]:
		if bloom:
			# Shed petals near the edge of the arena, clear of the windup cues.
			for j in 15:
				var phase=t*(.15+.021*(j%4))+j*3.71
				var v=fposmod(phase,1.)
				var x=side*(210+69*sin(j*2.14)+27*cos(phase*8.))
				var petal=Vector2(320+x,20+244*v-17*sin(phase*7.))
				g.diamond(petal,1.2+1.7*absf(sin(phase*17)),2,Color(LILAC,.82*sin(v*PI)))
		for j in 4:
			var base=Vector2(320+side*[68,126,180,235][j],[20,28,32,12][j])
			var a=t+side*1.8+j*7.
			sway(g,"liana"+str(j%3),base,.19*sin(a*1.66)+.04*sin(a*4.2),1.+.24*sin(j+2),true)
			if j%2==1:moth(g,base+Vector2(0,43),a+5,.8)
			pollen(g,base+Vector2(10,61),a+6,LILAC if bloom else SPORE)
		for j in range(7):
			var a=j*.24
			var base=Vector2(320+side*cos(a)*241,191+sin(a)*118)
			halo(g,base,32,LILAC if bloom else (SPORE if j%2 else SAP),.29+.17*sin(t*2+j))
	for j in 16:
		var a=j*PI/8
		var u=Vector2(cos(a),.5*sin(a))
		halo(g,Vector2(320,191)+u*161,14,SPORE,.43+.36*sin(a*3-t*2))
	halo(g,Vector2(320,34),79,LILAC if bloom else SPORE,.42+.19*sin(t*3))

static func spores(g):
	# Parallax spores drift independently of the attached plants. A few
	# newborn sparks spiral away from the lantern instead of obscuring it.
	var t=g.age
	var drift=g.screen_delta(g.hero)*.62 if g.area=="maze" else Vector2.ZERO
	for i in 36:
		var rate=3.+float(i%11)
		var x=fposmod(31+i*109.57+11*sin(t*.79+i)+t*.55*rate-drift.x,668)-14.
		var y=374.-fposmod(21+i*48.26+rate*t+4*sin(t*2+i)+drift.y,388)
		var p=Vector2(x,y)
		var c=SAP if i%3==0 else SPORE
		var f=.52+.48*sin(t*1.93+i*2.57)
		if i%4==0:halo(g,p,9,c,.57*f)
		g.diamond(p,1+i%2*.36,1.6,Color(c,.8*f))
