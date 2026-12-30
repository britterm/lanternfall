extends "res://scripts/core.gd"
const ATLAS=preload("res://art/sprites.png")
const GLYPHS=preload("res://art/letters.png")
const S=preload("res://scripts/sprites.gd").RECTS
const WIDTH=preload("res://scripts/type.gd").WIDTH
const BESTIARY=preload("res://art/bestiary.png")
const KEEPERS=preload("res://art/keepers.png")
# Inner gutters exclude stray pixels at the edge of adjacent sprites.
const CUTS=[
	Rect2(1,4,346,355),Rect2(353,54,378,242),Rect2(735,0,350,354),Rect2(1090,0,357,357),
	Rect2(1,376,357,310),Rect2(363,367,347,330),Rect2(717,360,362,346),Rect2(1090,379,357,317),
	Rect2(0,710,333,374),Rect2(361,712,340,371),Rect2(704,713,383,371),Rect2(1092,709,355,375)]
const FOE_SIZE=[49,51,48,56,52,52,50,52,49,44,59,54]
const HALL=preload("res://art/hall.png")
const ARENA=preload("res://art/arena.png")
const WHITE=Color("fff4da")
const PAPER=Color("e5d8bd")
const GOLD=Color("ffc269")
const FIRE=Color("ff8349")
const DIAMOND=Color("6cf2db")
const SILVER=Color("b2b6cc")
const SHADOW=Color("0a0b19")
const PANEL=Color("16172a")
const DUSK=Color("33354b")
const HIGHLIGHT=Color("b7764a")
var surface: Node2D
var overlay=Node2D.new()
var lighting=ShaderMaterial.new()
var lamps=PackedVector4Array()
var light_count=0
var shake=Vector2.ZERO
var layers=[]

# Sort every solid, actor and prop at its footprint in the same isometric space.
# The image height, animation frame and the torch flame never affect its depth.
func layer(p,kind,value=null):
	layers.append([p,kind,value])

func draw_layers():
	layers.sort_custom(func(a,b):return a[0].y<b[0].y)
	for item in layers:
		var p=item[0]
		var data=item[2]
		match item[1]:
			"wall":draw_wall(p,data)
			"hero":draw_hero()
			"enemy":draw_enemy(data,p)
			"person":person(p,data)
			"small":spr(data,p,.68)
			"prop":
				shadow(p,17 if data in ["table","feast","throne","bed"] else 10)
				var alpha=.46 if area=="maze" and p.y>184+camera_shift.y and p.y<248+camera_shift.y and absf(p.x-320-camera_shift.x)<24 else 1.
				spr(data,p,1.,Color(1,1,1,alpha))
			"chest":
				shadow(p)
				spr("chest1" if data in st().chests else "chest0",p)
				if data not in st().chests and sin(data+time*4)>.48:
					text("*",p.x+7,p.y-29,GOLD)
			"ward":
				shadow(p)
				spr("seal1" if data in st().wards else "seal0",p)
				if data not in st().wards:lamp(p-Vector2(0,26),47,-.86)
			"pack":
				spr("pack",p)
				text("PACK",p.x,p.y-41,DIAMOND,1,1)
				lamp(p,79,-1)
			"gate":
				var close=p.y>184+camera_shift.y and p.y<255+camera_shift.y and absf(p.x-320-camera_shift.x)<49
				spr(data,p,1,Color(1,1,1,.31) if close else Color.WHITE)
			"fire":
				flame(p,1.72,int(p.x))
				if int(p.x)%3==0:lamp(p-Vector2(0,17),76,1.0)


func setup_art(ui):
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var screen=ColorRect.new()
	screen.size=Vector2(640,360)
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lighting.shader=preload("res://scripts/light.gdshader")
	screen.material=lighting
	add_child(screen)
	add_child(overlay)
	overlay.draw.connect(ui)
	lamps.resize(32)

func lamp(p,radius,strength=1.0):
	if light_count>=32:return
	lamps[light_count]=Vector4(p.x,p.y,radius,strength)
	light_count+=1

func spr(key,p,scale=1.0,col=Color.WHITE,flip=false):
	if key.begins_with("keeper") or key.begins_with("mob"):
		var big=key.begins_with("keeper")
		var i=int(key.substr(6) if big else key.substr(3).left(-1))
		var tex=KEEPERS if big else BESTIARY
		var region=Rect2(i%4*443.5+3,i/4*443.5+5,437,433) if big else CUTS[i]
		var ratio=tex.get_width()/(1774. if big else 1448.)
		var size=region.size*((106. if big else FOE_SIZE[i])*scale/maxf(region.size.x,region.size.y))
		var pos=(p-Vector2(size.x/2,size.y)).round()
		if flip:size.x=-size.x
		surface.draw_texture_rect_region(tex,Rect2(pos,size.round()),Rect2(region.position*ratio,region.size*ratio),col)
		return
	var region=S[key]
	var sz=region.size*scale
	var pos=(p-Vector2(sz.x*.5,sz.y)).round()
	if flip:sz.x*=-1
	surface.draw_texture_rect_region(ATLAS,Rect2(pos,sz),region,col)

func box(x,y,w,h,c):
	surface.draw_rect(Rect2(round(x),round(y),round(w),round(h)),c)

func line(a,b,c,w=1.0):
	surface.draw_line(a.round(),b.round(),c,w)

func diamond(p,w,h,c):
	surface.draw_colored_polygon(PackedVector2Array([p+Vector2(-w,0),p+Vector2(0,-h),p+Vector2(w,0),p+Vector2(0,h)]),c)

func shadow(p,w=12):
	for y in range(-3,4):
		var rw=w-abs(y)*2
		box(p.x-rw,p.y+y,rw*2,1,Color("090819a6"))

func measure(t,sz=1):
	var w=0
	for i in t.length():
		w+=WIDTH[t.unicode_at(i)]+1
	return (w-1)*sz

func text(t,x,y,c=WHITE,sz=1,align=0,shade=true):
	var px=round(x-measure(t,sz)*align*.5)
	var py=round(y)
	for i in t.length():
		var a=t.unicode_at(i)
		var w=WIDTH[a]
		if a!=32:
			var uv=Rect2((a%16)*8,(a/16-2)*10,w,9)
			if shade:surface.draw_texture_rect_region(GLYPHS,Rect2(px,py+sz,w*sz,9*sz),uv,SHADOW)
			surface.draw_texture_rect_region(GLYPHS,Rect2(px,py,w*sz,9*sz),uv,c)
		px+=(w+1)*sz

func flame(p,size=1.0,seed_offset=0):
	spr("flame"+str(posmod(int(time*9)+seed_offset,4)),p,size)
	for j in 3:
		var a=fposmod(time*1.23+j*.37+seed_offset*.2,1)
		var x=p.x+sin(a*6+j*4+seed_offset)*size*6
		box(x,p.y-(13+a*22)*size,1+int(a<.35),1+int(a<.25),GOLD if a<.65 else FIRE)

func sconce(p,reach=72,scale=1.0):
	# p is the center of the riveted backplate on the supporting surface.
	var phase=int(p.x*13+p.y)
	spr("sconce",p+Vector2(0,8)*scale,scale)
	flame(p-Vector2(0,13)*scale,.83*scale,phase)
	lamp(p-Vector2(0,22)*scale,reach+sin(time*5+phase)*4,.94)

func signboard(x,y,title):
	var w=measure(title)+18
	var left=x-w/2
	for a in [-1,1]:
		box(x+a*9-2,y+8,5,21,SHADOW)
		box(x+a*9-1,y+8,3,20,Color("905135"))
		box(x+a*9-1,y+8,1,20,Color("c48146"))
	box(left-2,y-2,w+4,21,SHADOW)
	box(left,y,w,17,HIGHLIGHT)
	box(left+1,y+1,w-2,15,Color("642f25"))
	box(left+2,y+2,w-4,12,Color("4b2627"))
	box(left+1,y,w-2,1,GOLD)
	for a in [left+3,left+w-5]:
		box(a,y+7,2,2,GOLD)
	text(title,x,y+5,Color("ffda86"),1,1)

func person(p,id):
	shadow(p,12)
	spr("npc"+str(id),p-Vector2(0,round(sin(time*2+id)*.7)))
	if stats.quests[id]!=2:
		var y=p.y-49+round(sin(time*3+id)*1.8)
		var c=GOLD if not stats.quests[id] else DIAMOND
		if area=="maze" and id==maze().guide:c=Color("99ccff")
		box(p.x-2,y-1,5,10,SHADOW)
		box(p.x-2,y+8,5,5,SHADOW)
		box(p.x-1,y,3,7,c)
		box(p.x-1,y+9,3,3,c)
		box(p.x-1,y,1,4,WHITE)

const VAULT_ART=[preload("res://art/vault0.png"),preload("res://art/vault1.png"),preload("res://art/vault2.png"),preload("res://art/vault3.png"),preload("res://art/vault4.png")]
func draw_link(p):
	var c=Color("76ffee")
	lamp(p,97,-1.)
	for j in 3:ring(p,24+4*j+sin(time*4)*2,Color(c,1.-.32*j),2)
	for j in 12:
		var a=time*1.5+j*TAU/12
		var v=Vector2(cos(a)*29,sin(a)*14)
		var k=fposmod(j*.29+time*.58,1.)
		diamond(p+v-Vector2(0,38*k),2,3,Color(c,1.-k))
		if j%3==0:diamond(p+v,4,4,WHITE)

func key_art(p):
	shadow(p,14)
	lamp(p,56,1)
	var a=p-Vector2(8,11)
	for i in [7,5,3]:surface.draw_circle(a,i,[SHADOW,GOLD,PANEL][(7-i)/2])
	line(a+Vector2(5,2),a+Vector2(20,6),SHADOW,6)
	line(a+Vector2(5,2),a+Vector2(20,6),WHITE,3)
	for i in [14,19]:box(a.x+i-2,a.y+6,3,5,GOLD)
	diamond(a+Vector2(5,-4+2*sin(time*6)),2,4,WHITE)

func archive_room():
	surface.draw_texture(ARENA,Vector2.ZERO,Color("9db2d2"))
	for side in [-1,1]:
		for x in [72,156]:
			var p=Vector2(320+x*side,102 if x==72 else 130)
			spr("pillar",p,1.3)
			sconce(p-Vector2(0,19),94,1.1)
			spr("candles",p+Vector2(0,18))
		for y in [189,227]:
			layer(Vector2(320+side*149,y),"prop","books" if area=="memorial" else "urn")
		spr("banner",Vector2(320+110*side,100))
	if area=="ante":
		spr("lit" if stats.archive else "north",NORTH)
		if not stats.archive:key_art(NORTH+Vector2(0,4))
	else:
		spr("tapestry",Vector2(320,144),1.22)
		lamp(Vector2(320,70),115,.76)
		for x in [-63,63]:spr("candles",Vector2(320+x,151),1.5)

func hall():
	if area=="vault":
		surface.draw_texture(VAULT_ART[depth],Vector2.ZERO)
		if depth==1 and 1 in stats.relics and not stats.bone_key:key_art(CENTER)
		for a in [-1,1]:
			for y in [102,271]:
				lamp(Vector2(320+a*162,y),105,-.7 if depth in [0,2,4] else .95)
		return
	surface.draw_texture(HALL if area=="hall" else ARENA,Vector2.ZERO,Color.WHITE if area=="hall" else [Color("c1b4fc"),Color("b1e7ff"),Color("afffb3"),Color("ffccab"),Color("acccff")][depth])
	if area=="arena":
		for a in [-1,1]:
			for b in [-1,1]:
				var pos=CENTER+Vector2(a*144,b*52)
				var ornament=["geode","bones","shrooms","banner","stump"][depth]
				layer(pos,"prop",ornament)
				lamp(pos-Vector2(0,14),55,-.6)
	if area=="hall":
		spr("lit" if stats.north else ("south" if stats.key else "north"),Vector2(320,86))
		for a in [-1,1]:
			var p=Vector2(320+a*227,197)
			spr("lit",p)
			lamp(p-Vector2(0,15),72,.81)
			spr("barrel",Vector2(320+a*188,154))
			spr("crate",Vector2(320+a*163,145))
			spr("barrel",Vector2(320+a*168,156))
			shadow(Vector2(320+a*172,249))
			spr("crate",Vector2(320+a*172,249))
			spr("barrel",Vector2(320+a*149,257))
			lamp(Vector2(320+a*110,71),56,-.52)
		for i in 5:
			if not stages[i].visited:continue
			var pt=SHORTCUTS[i]
			spr("lit",pt,.69,Color("acffed"))
			box(pt.x-11,pt.y-31,23,12,SHADOW)
			text(DEPTH[i],pt.x,pt.y-29,WHITE,1,1)
			lamp(pt-Vector2(0,17),52,-.75)
		if not stats.portal.is_empty():draw_link(CENTER)
		for i in 2:layer(HALL_PEOPLE[i],"person",i)
	elif st().boss and not st().reward:
		shadow(CENTER,18)
		spr("chest0",CENTER,1.35)
		lamp(CENTER-Vector2(0,19),69,1.0)
	for a in [-1,1]:
		for p in [Vector2(66,73),Vector2(211,127)]:
			sconce(Vector2(320+a*p.x,p.y),76,.94)

func foreground():
	if area=="vault":spr("open",Vector2(320,326),.82)
	if area in ["hall","arena","ante","memorial"]:
		var rim=preload("res://art/hall_front.png") if area=="hall" else preload("res://art/arena_front.png")
		surface.draw_texture(rim,Vector2.ZERO)
		for a in [-1,1]:
			if area=="hall":signboard(320+a*211,206,"Shop" if a<0 else "Armory")
			for p in [Vector2(167,277),Vector2(80,305)]:
				sconce(Vector2(320+a*p.x,p.y),76,.94)
		spr("south" if area=="hall" else "open",Vector2(320,326),.82)
	if area=="passage":spr("south",Vector2(320,329),.8)

func passage():
	box(0,0,640,360,Color("090915"))
	surface.draw_texture(preload("res://art/passage.png"),Vector2.ZERO)
	for y in [111,225,299]:
		for x in [251,389]:sconce(Vector2(x,y))
	spr("open",Vector2(320,89))
	layer(Vector2(282,184),"prop","barrel")
	layer(Vector2(281,162),"prop","crate")
	layer(BROTHER,"person",2)

func ring(p,rad,c,width=1.0):
	var path=PackedVector2Array()
	for j in 49:path.append((p+Vector2(cos(j*TAU/48),sin(j*TAU/48)*.5)*rad).round())
	surface.draw_polyline(path,c,width)

func weapon(p,angle,length,id):
	var region=S["arm"+str(id)]
	var scale=length/(44. if Gear.STYLE[id]=="knife" else 54.)
	var offset=shake if surface==self else Vector2.ZERO
	surface.draw_set_transform(p.round()+offset,angle+PI*.5,Vector2.ONE*scale)
	surface.draw_texture_rect_region(ATLAS,Rect2(Vector2(-20,-57),region.size),region)
	surface.draw_set_transform(offset)

func sweep(p,angle,t,big,id,edge,flip):
	var style=Gear.STYLE[id]
	var spin=-1.0 if flip else 1.0
	var wind=.35 if big else .06
	var span=2.25 if big else 1.7
	if style in ["spear","fork","glaive"]:
		var hit=.56 if big else .27
		var amount=smoothstep(hit-.22,hit,t)*(1.-smoothstep(hit+.02,1.,t))
		var a=angle+(.54*(t-hit) if style=="glaive" else 0.)
		var dir=Vector2.from_angle(a)
		var palm=p+dir*(2+amount*(52 if big else 41))
		if amount>.2:
			for j in [-1,1]:
				var offset=dir.orthogonal()*j*6
				line(p+dir*20+offset,palm+dir*48+offset,Color(edge,amount*.8),2)
		weapon(palm,a,55,id)
		return
	if style=="knife":span*=.73
	if style in ["sabre","hook"]:span*=1.24
	if style=="maul":span=1.2
	var phase=clampf((t-wind)/.43,0,1)
	var a=angle+spin*lerpf(-span,span,smoothstep(0.,1.,phase))
	if t<wind:a+=spin*.7*(1-t/wind)
	if t>wind+.43:a-=spin*(t-wind-.43)*2
	var reach=46 if big else 35
	if style=="knife":reach-=11
	if style=="maul" and phase>.48:ring(p+Vector2.from_angle(angle)*44,37*(phase-.48)*2,edge,2)
	var grip=p+Vector2.from_angle(a)*(10+sin(phase*PI)*7)
	if phase>.04 and phase<1.:
		for i in 13:
			var tail=a-i*.119*spin
			var head=tail-.126*spin
			var outer=reach+17+i*.36
			var inner=outer-(13-i)*(.99 if big else .55)
			var v=Vector2.from_angle(tail)
			var u=Vector2.from_angle(head)
			surface.draw_colored_polygon([p+v*inner,p+v*outer,p+u*outer,p+u*inner],Color(edge,1-i/13.0))
			line(p+v*outer,p+u*outer,Color(WHITE,1-i/13.0))
	weapon(grip,a,reach,id)

func jaws_or_claws(p,angle,progress,bite):
	var d=Vector2.from_angle(angle)
	var n=d.orthogonal()
	var t=smoothstep(0.,1.,progress)
	var snap=sin(PI*t)
	var mid=p+d*30
	if bite:
		for a in [-1,1]:
			var jaw=mid+n*a*(17-snap*14)
			for j in range(-2,3):
				var root=jaw+d*j*6-n*a*abs(j)*2
				var tip=root-n*a*(10-abs(j)*2)-d*1.5
				surface.draw_colored_polygon([root-d*4,root+d*4,tip],Color("c05b57",snap))
				surface.draw_colored_polygon([root-d*3,root+d*2,tip],Color(WHITE,snap))
	else:
		# Taper three parallel talon trails along one smooth curved stroke.
		for j in [-1,0,1]:
			var prev=mid
			for i in 13:
				var u=clampf(t*1.6-.05*i,0.,1.)
				var a=mid+d*(j*7+sin(PI*u)*13-7)+n*((u-.5)*57+j*3)
				if i>0 and a.distance_squared_to(prev)>.1:
					var opacity=snap*(1.-i/14.)
					line(prev,a,Color("ff5343",opacity),5.-i*.28)
					line(prev+d,a+d,Color(WHITE,opacity),2.-i*.1)
				prev=a

func aim_lane(from,to,wind):
	var v=to-from
	var n=v.normalized().orthogonal()
	var dir=v.normalized()
	if v.length()<3:return
	var hot=Color("ff6660") if wind<.72 else GOLD
	line(from,to,Color("300e28ac"),10)
	for side in [-1,1]:
		line(from+n*side*5,to+n*side*5,Color(hot,.84),1)
	line(from,from+v*wind,Color(hot,.56),3)
	for i in range(0,int(v.length()),26):
		var k=from+dir*minf(i+fmod(time*45,26),v.length())
		for side in [-1,1]:line(k,k-dir*5+n*3*side,hot,2)
	diamond(to,5,5,hot)
	diamond(to,2,2,SHADOW)

func draw_enemy(e,p):
	var big=e.boss>=0
	if p.x< -110 or p.x>750 or p.y< -60 or p.y>480:return
	var col=Color(3.2,2.2,2.2) if e.flash>.11 else Color.WHITE
	var aim=screen_delta(from_plane(e.aim)).normalized()
	var wind=1.0-e.wind/maxf(.01,e.wind_time) if e.wind>0 else 0.
	var act=1.-e.swing/.26 if e.swing>0 else 0.
	# At wind == 0 the edge passes through its target. Leave room for
	# both the draw-back and follow-through even on quick attacks.
	var contact=clampf(1.-e.wind/.14,0.,1.) if e.wind>0 else 0.
	var progress=.5*contact if e.wind>0 else (.5+.5*act if e.swing>0 else 0.)
	var impact=sin(progress*PI)
	var bob=round(sin(time*(4 if big else 6)+e.id)*1.6)
	if e.slow>0:col=Color(.55,1.23,1.6)
	elif e.dot>0:col=Color(.8,1.42,.67) if e.venom else Color(1.6,.76,.5)
	if not big and e.kind in [1,4]:bob=sin(time*10+e.id)*4-8
	var body=p+aim*(impact*13-wind*6)+Vector2(0,bob-3*impact)
	if e.flash>0:body+=e.hit_dir*sin(e.flash/.22*PI)*7
	shadow(p,32 if big else 14)
	if e.wind>0:
		var cue=DIAMOND if e.wind<=PARRY and e.move not in Beasts.SHOTS and e.move not in Beasts.CHARGES else GOLD
		if e.move in Beasts.SHOTS or e.move in Beasts.CHARGES:
			if e.move in Beasts.SHOTS:
				for ray in e.rays:
					var to=screen_pos(e.p+from_plane(ray.dir*ray.distance))
					aim_lane(p-Vector2(0,17),to-Vector2(0,17),wind)
			else:
				var distance=maze().ray_length(e.p,e.p+e.aim*3.25) if area=="maze" else 3.25
				aim_lane(p,screen_pos(e.p+from_plane(e.aim*distance)),wind)
		else:
			var center=screen_pos(e.target) if e.move in Beasts.BLASTS else p
			ring(center,e.reach*62,Color("fc583986"),2)
			ring(center,e.reach*62*(1.-.85*wind),cue,2)
		col=Color(1.53,.83,.73)
	if e.swing>0 and e.move in Beasts.SHOCK:ring(p,62*e.reach*act,Color("ffc086"),3)
	if e.charge>0:
		var near=planar(e.p-hero).length()<=1.07+8*PARRY
		for a in [-1,1]:line(body-aim*42+aim.orthogonal()*12*a,body,DIAMOND if near else Color("ff9933"),3)
		if near:ring(p,38,DIAMOND,2)
	var overlaps=p.y>screen_pos(hero).y and p.y-screen_pos(hero).y<(94 if big else 46) and absf(p.x-screen_pos(hero).x)<(52 if big else 21)
	if overlaps:col.a=.55
	if big:
		if e.boss==2:
			for x in [-19,-8,7,21]:flame(body+Vector2(x,-36+abs(x)*.55),1.38,x)
			lamp(body-Vector2(0,38),133,1.1)
		if e.boss==1:body.y+=round(sin(time*3)*2)
		if e.boss in [2,4,6]:body.y-=abs(sin(time*3))*7
		spr("keeper"+str(e.boss),body,1.0 if e.boss<3 else .88,col,e.facing)
	else:
		spr("mob"+str(e.kind)+str(int(time*5+e.id)%2),body,1.0,col,e.facing)
	if e.dot>0:
		for i in 4:
			var k=fposmod(time*1.8+i*.25,1.)
			diamond(body+Vector2(18*sin(i*5+time),-4-k*38),2,4,Color("97ff61") if e.venom else FIRE)
	if e.slow>0:ring(p,22,Color("9edaff"),2)
	var hand=body-Vector2(0,40 if big else 20)
	var armed=e.boss in [0,6] or (not big and e.kind in [0,3])
	if armed:
		var id=1 if e.boss==0 or e.kind==3 else 2 if e.boss==6 else 0
		if (wind>.01 or act>0) and e.move not in Beasts.SHOTS:
			sweep(hand,aim.angle(),(.33*wind+.235*contact) if e.wind>0 else .565+act*.435,true,id,FIRE,e.facing)
		else:
			var a=-2.15 if e.facing else -.99
			weapon(hand+Vector2(-1 if e.facing else 1,0)*(37 if big else 16),a,46 if big else 25,id)
	elif not big and e.kind==8:
		var dir=aim if wind>0 or e.swing>0 else Vector2(-1 if e.facing else 1,0)
		var mid=hand+dir*14
		var nock=mid-dir*(5+wind*11)
		for a in [-1,1]:
			var tip=mid+dir.orthogonal()*a*12-dir*5
			line(tip,nock,SILVER)
			line(tip,mid,SHADOW,5)
			line(tip,mid,GOLD,2)
		if e.wind>0:
			line(nock,nock+dir*26,WHITE,2)
			diamond(nock+dir*26,3,3,FIRE)
	elif progress>0 and e.move not in Beasts.SHOTS and e.move not in Beasts.BLASTS and e.move not in Beasts.CHARGES:
		jaws_or_claws(hand+aim*(10 if big else 3),aim.angle(),progress,e.move=="bite" or e.boss==7)
	var y=body.y-(108 if big else FOE_SIZE[e.kind]+5)
	if not big and e.id in [0,1] and area=="maze" and stats.quests[maze().guide+3]==1:
		text("Guard",p.x,y-24,FIRE,1,1)
	if not big and (e.hp<e.max or e.wind>0 or e.stun>0):
		box(p.x-13,y-1,26,5,SHADOW)
		box(p.x-12,y,24*e.hp/e.max,3,FIRE)
	if big:return
	if e.stun>0:text("* * *",p.x,y-11,DIAMOND,1,1)
	elif e.wind>0:
		text("!",p.x,y-14,DIAMOND if e.wind<=PARRY and e.move not in Beasts.SHOTS else GOLD,1,1)
		box(p.x-13,y-5,26,4,SHADOW)
		box(p.x-12,y-4,24*wind,2,GOLD)
		if e.move not in Beasts.SHOTS and e.move not in Beasts.CHARGES:box(p.x+12-24*PARRY/e.wind_time,y-4,24*PARRY/e.wind_time,2,DIAMOND)

func hero_frame(frame):
	return "suit%d_%d"%[stats.armor,frame]

func draw_hero():
	var p=screen_pos(hero).round()
	var aim=screen_delta(face).normalized()
	var flipped=aim.x<0
	var frame=(4 if aim.y<-.05 else 0)+(int(walk_clock)%4 if walking else 0)
	var col=Color.WHITE
	var body=p
	if red_flash>.03:
		if int(red_flash*16)%2==0:col=Color(1.8,.55,.57,.86)
		body+=hit_dir*maxf(0.,sin((.47-red_flash)*14))*8
	shadow(p,15)
	var style=Gear.STYLE[stats.weapon]
	var edge=Color(Gear.EDGES[stats.weapon])
	if roll>0:
		var t=1.-roll/ROLL_DURATION
		var center=body-Vector2(0,16+sin(PI*t)*7)
		for a in [0,1,2]:
			var v=center-aim*(15+a*9)
			line(v,v-aim*9,Color(DIAMOND,.6-a*.16),2)
		surface.draw_set_transform(center+shake,(1 if not flipped else -1)*t*TAU,Vector2(.96,.82))
		spr(hero_frame(frame),Vector2(0,19),1.,col,flipped)
		surface.draw_set_transform(shake)
		return
	if sprint and walking:
		for i in 3:
			var k=fposmod(walk_clock*.15+.33*i,1.)
			var a=p-aim*(12+15*k)+Vector2(0,-3-i*5)
			line(a,a-aim*6,Color(PAPER,(1.-k)*.6))
	if swing>0:
		var progress=1.-swing/(.5 if heavy else .28)
		var contact=.57 if heavy else .30
		var thrust=sin(clampf(progress/contact,0,1)*PI/2) if progress<contact else (1.-progress)/(1.-contact)
		body+=aim*(thrust*(12 if heavy else 8)-3)
		body.y+=round(3*cos(progress*TAU))
		spr(hero_frame(frame),body,1,col,flipped)
		sweep(body-Vector2(0,15),aim.angle(),progress,heavy,stats.weapon,edge,flipped)
	else:
		spr(hero_frame(frame),body,1.,col,flipped)
		var length=42 if style in ["spear","fork","glaive"] else 14 if style=="knife" else 21
		weapon(body+Vector2(-12 if flipped else 12,-10+frame%2),-2.1 if flipped else -1.04,length,stats.weapon)
	if shield>0 or parry_flash>0:
		var center=body-Vector2(0,17)
		var k=1.-shield/PARRY
		ring(p,35-k*10,DIAMOND,2)
		for i in 4:
			var a=TAU*i/4+k*.65
			surface.draw_arc(center,23,a,a+1.3,10,DIAMOND,2.)
			diamond(center+Vector2.from_angle(a)*23,2,3,WHITE)
		if parry_flash>0:
			var t=1.-parry_flash/.38
			for i in 12:
				var ray=Vector2.from_angle(i*TAU/12+.3)
				line(center+ray*(13+46*t),center+ray*(34+31*t),Color(WHITE,1.-t),3)
			surface.draw_arc(center,20+29*t,0,TAU,32,Color(DIAMOND,1.-t),3.)

var incoming=INF

func impact_time(origin,dir,distance,speed):
	var rel=planar(hero-origin)
	var across=absf(rel.cross(dir))
	var ahead=rel.dot(dir)
	if across>=.34 or ahead<0 or ahead>distance+.34:return INF
	if area=="maze" and not maze().clear_path(origin,hero):return INF
	return maxf(0.,(ahead-sqrt(.34*.34-across*across))/speed)

func draw_shots():
	for arc in bolts:
		var a=screen_pos(arc[0])-Vector2(0,21)
		var b=screen_pos(arc[1])-Vector2(0,21)
		var prev=a
		for i in range(1,9):
			var tip=a.lerp(b,i/8.)+Vector2(0,6*sin(i*4+time*38) if i<8 else 0)
			line(prev,tip,Color("ac6bff"),5)
			line(prev,tip,WHITE,2)
			prev=tip
	incoming=INF
	for foe in enemies:
		if foe.wind<=0 or foe.move not in Beasts.SHOTS:continue
		for ray in foe.rays:
			incoming=minf(incoming,foe.wind+impact_time(foe.p,ray.dir,ray.distance,ray.speed))
	for shot in shots:
		var p=screen_pos(shot.p)-Vector2(0,17)
		var a=screen_delta(from_plane(shot.dir)).normalized()
		var c=FIRE if shot.style in ["inferno","salvo"] else Color("d695ff")
		var eta=impact_time(shot.p,shot.dir,shot.speed*shot.life,shot.speed)
		incoming=minf(incoming,eta)
		if eta<=PARRY:c=DIAMOND
		surface.draw_arc(p,9,0,TAU,12,c,1.5)
		line(p-a*17,p,Color(c,.6),4)
		if shot.style=="arrow":
			line(p-a*13,p,GOLD,2)
			surface.draw_colored_polygon([p+a*6,p+a.orthogonal()*4,p-a.orthogonal()*4],c)
		else:
			surface.draw_circle(p,6,c)
			surface.draw_circle(p,3,WHITE)

func draw_wall(p,wall):
	var m=maze()
	var c=Color(.84,.88,.98) if depth<4 else Color.WHITE
	if wall in m.terrain:
		spr(m.terrain[wall]+m.variant(wall),p+Vector2(0,22))
		if m.terrain[wall]=="river":
			var wave=Vector2(sin(time*2+wall.x)*4,sin(time+wall.y)*2)
			line(p+wave,p+wave+Vector2(9,0),Color("90e6e1bd"))
		return
	var edge=false
	for d in Maze.DIRS:
		if wall+d in m.tiles:edge=true
	if not edge:c*=Color(.45,.46,.55)
	if depth==4 and p.y>=184+camera_shift.y and p.y<270+camera_shift.y and abs(p.x-320-camera_shift.x)<66:c.a=.32
	var variant=str(absi(hash(wall))%8) if depth in [0,2] else m.variant(wall)
	spr("wall"+str(depth)+variant,p+Vector2(0,22),1.0,c)
	if depth==1 and wall==Maze.VEIL and stats.bone_key:
		var k=p+Vector2(16,-4)
		line(k-Vector2(3,13),k,SHADOW,2)
		line(k,k+Vector2(-5,8),SHADOW,2)
		if sin(time*4)>.15:diamond(k,2,3,GOLD)
	if wall==m.wall_mark and (depth not in stats.relics or (depth==1 and not stats.bone_key)) and burn<0:
		var at=screen_pos((Vector2(wall)+Vector2(m.secret))*.5)-Vector2(0,13)
		spr("rune"+str(depth),at+Vector2(0,12))
		if stats.quests[m.guide+1]==1:
			lamp(at,66+5*sin(time*4),1)
			for i in 3:
				var phase=fposmod(time*.75+i/3.,1)
				diamond(at+Vector2(sin(i*4+time*2)*12,9-phase*26),1.5,2.5,Color(GOLD,1.-phase))
	if wall in m.torches:
		var inside=m.torches[wall]
		var mount=screen_pos(m.mount_center(wall))
		var near_wall=wall.x+wall.y>inside.x+inside.y
		if depth==4:mount=p+Vector2(23*sign(mount.x-p.x),-17)
		else:mount.y-=19 if near_wall else 10
		sconce(mount,125,.86)
	if depth==4 and burn>=0:
		for off in Maze.DIRS:
			if m.forest_distance.get(wall+off,10000)<fire_radius():
				flame(p-Vector2(0,31),1.72,int(p.x))
				break

func dungeon():
	var m=maze()
	var base=Vector2i(hero.round())
	var radius=fire_radius()
	box(0,0,640,360,Color("0b0d1a"))
	for x in range(-10,11):
		for y in range(-10,11):
			var n=base+Vector2i(x,y)
			var p=screen_pos(Vector2(n)).round()
			if p.x< -48 or p.x>688 or p.y< -35 or p.y>440:continue
			var variant=m.variant(n)
			if depth==1 and n.y==0 and n.x<=Maze.VEIL.x:
				if hero.x>Maze.VEIL.x+.32:
					layer(p,"wall",n)
					continue
			if n in m.tiles or n in m.blocked:
				if depth in [0,2]:variant=str(absi(hash(n))%8)
				var tile="bridge" if n in m.bridges else m.decorations.get(n,"floor"+str(depth)+variant)
				spr(tile,p+Vector2(0,22))
				if n in m.furniture:
					var at=p+Vector2(0,3)
					var item=m.furniture[n]
					if item in ["throne","table","feast","banner","books","rack"]:lamp(at-Vector2(0,19),89,.4)
					layer(at,"prop",item)
					if item in ["geode","candles"] and absf(at.x-320)<190 and absf(at.y-180)<124:lamp(at-Vector2(0,16),40,-.6 if item=="geode" else .75)
				if trail_time>0 and n in trail:
					var blink=sin(time*5-trail.find(n)*.66)
					diamond(p,3+blink,2,DIAMOND)
				if depth==1 and variant in ["1","2","4"]:
					var wave=Vector2(sin(time*2+p.x)*4,sin(time+p.y)*2)
					line(p+wave,p+wave+Vector2(8,0),Color("62ceb793"))
				if depth==3 and variant=="2":
					var top=p+Vector2(59,-126)
					surface.draw_colored_polygon([p-Vector2(14,0),top,top+Vector2(10,0),p+Vector2(16,0)],Color("ffd67919"))
				if burn>=0 and m.forest_distance.get(n,INF)<=radius+1:
					layer(p,"fire")
			else:layer(p,"wall",n)
	for i in m.loot.size():
		var p=screen_pos(Vector2(m.loot[i]))
		if p.distance_squared_to(Vector2(320,180))<200000:layer(p,"chest",i)
	for i in m.seals.size():
		var p=screen_pos(Vector2(m.seals[i]))
		if p.distance_to(Vector2(320,180))<385:layer(p,"ward",i)
	for i in m.people:
		if visible_npc(i):layer(screen_pos(Vector2(m.people[i])),"person",i)
	for pack in packs():
		if depth!=pack.level:continue
		var p=screen_pos(Vector2(pack.pos))
		if p.distance_to(Vector2(320,180))<420:layer(p,"pack")
	var gate=screen_pos(Vector2(m.end))
	var unlocked=burn>=0 if depth==4 else st().wards.size()==3
	layer(gate,"gate","lit" if unlocked else "gate")
	if gate.distance_to(Vector2(320,180))<430:lamp(gate-Vector2(0,14),65,1)
	layer(screen_pos(Vector2(m.start))-Vector2(0,14),"gate","open")
	if depth==4 and burn>=0:
		# Fleeting sparks drift towards the exit at crossroads.
		var here=Vector2i(hero.round())
		var t=fmod(burn,3.2)
		if t<1.32:
			for dir in Maze.DIRS:
				if escape_path.get(here+dir,9999)<escape_path[here]:
					var p=screen_pos(Vector2(here)+Vector2(dir)*t)
					diamond(p,3,2,DIAMOND)
					box(p.x-1,p.y-1,2,2,WHITE)
					break

func draw_ash():
	for j in 108:
		var x=fposmod(j*47.61+time*(22+j%19)+11*sin(j+time*2),640)
		var y=360-fposmod(time*(14+j%27)+j*45.14,360)
		var c=Color("f5dfc9") if j%4==1 else GOLD if j%2 else FIRE
		if j%3==0:
			line(Vector2(x-3,y+4),Vector2(x,y),Color(c,.45),2)
			diamond(Vector2(x,y),2,3,c)
		else:box(x,y,2,2+int(sin(time*6+j)),Color(c,.88))

func _draw():
	surface=self
	layers.clear()
	light_count=0
	shake=Vector2(randf_range(-quake,quake),randf_range(-quake,quake)).round()
	draw_set_transform(shake)
	match area:
		"hall","arena","vault":hall()
		"ante","memorial":archive_room()
		"passage":passage()
		"maze":dungeon()
	for h in hazards:
		var p=screen_pos(h.p)
		ring(p,48,FIRE,2)
		if h.time>.72:ring(p,48*(h.time-.72),GOLD)
		else:
			for i in 5:
				var pos=p+Vector2((i-2)*14,(i%2)*10)
				if h.fire:flame(pos,1.42,i)
				else:
					diamond(pos-Vector2(0,11),5,15,Color("7ca844"))
					diamond(pos-Vector2(0,16),2,11,Color("e5ff76"))
	for e in enemies:
		var p=screen_pos(e.p)
		if p.distance_squared_to(Vector2(320,180))<240000:layer(p,"enemy",e)
	layer(screen_pos(hero),"hero")
	draw_layers()
	draw_shots()
	foreground()

	for i in 42:
		var x=fmod(i*123.456+6*sin(i+time)+20,640)
		var y=360-fmod(i*71.72+time*(3+i%8),360)
		box(x,y,1,1,Color(1,.8,.39,.45+.4*sin(i*3+time*1.8)))
	for z in particles:box(z[0].x,z[0].y,2,2,z[3])
	for z in popups:text(z[1],z[0].x,z[0].y,z[3],1,1)
	lighting.set_shader_parameter("lamps",lamps)
	lighting.set_shader_parameter("count",light_count)
	lighting.set_shader_parameter("dark",area=="maze")
	lighting.set_shader_parameter("blaze",clampf(burn*.33,0,1))
	lighting.set_shader_parameter("red",red_flash)
	lighting.set_shader_parameter("flash",flash)
	lighting.set_shader_parameter("lantern",screen_pos(hero)+Vector2(12 if screen_delta(face).x<0 else -12,-12))
	lighting.set_shader_parameter("radius",160.0+stats.wick*26+sin(time*5)*4)
