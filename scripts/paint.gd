extends "res://scripts/core.gd"
const ATLAS=preload("res://art/sprites.png")
const GLYPHS=preload("res://art/letters.png")
const S=preload("res://scripts/sprites.gd").RECTS
const WIDTH=preload("res://scripts/type.gd").WIDTH
const ARCHIVE=preload("res://art/archive.png")
const ANTE=preload("res://art/ante.png")
var actors=preload("res://scripts/actors.gd").new()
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
const COPPER=Color("624338")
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
			"enemy":
				if data.id==500 and changing>0:transformation(p,data)
				else:draw_enemy(data,p)
			"person":person(p,data)
			"small":spr(data,p,.68)
			"prop":ground_item(p,data)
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
				spr("contact",p+Vector2(1,16),1.18)
				var tint=[Color("d4bfef"),Color("b8f8e7"),Color("c1e299"),Color("ffdfa1"),Color("f6d3a0")][depth]
				if close:tint.a=.34
				diamond(p,38,17,Color("15152c"))
				diamond(p-Vector2(0,3),33,14,Color("595568"))
				var skew=.50 if data[1].x==0 else -.50
				var offset=Vector2(skew*19,-5)
				# A rear course and a side reveal give the portal a footprint.
				surface.draw_set_transform_matrix(Transform2D(Vector2(.7,.7*skew),Vector2(0,.84),p+shake+offset))
				spr(data[0],Vector2.ZERO,1.,tint.darkened(.48))
				surface.draw_set_transform(shake)
				portal_arch(p+Vector2(0,3),data[0],.71,skew,tint,.84)
				for j in [-1,1]:
					diamond(p+Vector2(28*j,2),8,4,Color("333048"))
					if depth in [2,4]:spr("fern",p+Vector2(29*j,7),.48,tint)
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
	surface.draw_texture(ANTE if area=="ante" else ARCHIVE,Vector2.ZERO)
	for a in [-1,1]:
		if area=="ante":
			for y in [113,166,221,276]:
				var orb=Vector2(320+a*(59+(y-90)/15),y-34)
				lamp(orb,74+sin(time*4+y)*6,-.93)
				diamond(orb,2,3,WHITE)
			for j in 19:
				var u=320+a*(109+(j*19)%116)
				var v=fposmod(j*83+time*(60+j*2),330)
				line(Vector2(u,v),Vector2(u,v+13),Color("407da35a"))
		else:
			for x in [96,160]:lamp(Vector2(320+x*a,65),114,.96)
			for y in [131,264]:
				spr("candles",Vector2(320+72*a,y),.78)
				lamp(Vector2(320+72*a,y-18),87,.73)
			sconce(Vector2(320+a*85,236),98)
	if area=="ante":
		portal_arch(NORTH+Vector2(0,8),"lit" if stats.archive else "north",1.05,0.,Color("b2cfe1"))
		if not stats.archive:key_art(NORTH+Vector2(0,4))
	else:
		spr("tapestry",Vector2(320,143),1.27)
		lamp(Vector2(320,73),113,.87)
		for i in 16:
			var p=Vector2(269+fposmod(62*i+sin(time+i)*11,103),133-fposmod(i*53+time*7,113))
			diamond(p,1,2,GOLD)
	text("South exit",320,292,PAPER,1,1)
	for i in 3:diamond(Vector2(320,307+i*5),4-i,2,DIAMOND)

func portal_arch(p,key,scale,grade,tint,rise=0.):
	# Match the wall tangent. The threshold projects inwards and the sides
	# meet the next course of masonry.
	var basis=Vector2(scale,scale*grade)
	var height=Vector2(0,rise if rise else scale*maxf(1.,absf(grade)*1.65))
	var support=Vector2(-grade*10.,7.)*scale
	var foot=p-basis*33
	var other=p+basis*33
	for j in 3:
		var from=foot+support*j*.39
		var to=other+support*j*.39
		line(from+Vector2.DOWN*3,to+Vector2.DOWN*3,SHADOW,6.)
		line(from,to,Color("5d576f").darkened(.12*j),5.)
		line(from,to,Color("a69283"),1.)
	surface.draw_set_transform_matrix(Transform2D(basis,height,p+shake))
	for a in [-1,1]:
		for j in 5:
			var x=a*32-11-4*(j%2)
			box(x,-11-j*9,24,10,Color(SHADOW,tint.a))
			box(x+1,-10-j*9,22,8,Color("3c3b52",tint.a))
			box(x+2,-10-j*9,21,1,Color("706780",tint.a))
			box(x+3,-8-j*9,4,2,Color("494761",tint.a))
	spr(key,Vector2.ZERO,1.,tint)
	surface.draw_set_transform(shake)

func ground_item(p,key):
	var heavy_prop=key in ["table","feast","bed","throne","pillar","books","rack","boulder","stump"]
	var width=23 if key in ["table","feast","bed","books","throne"] else 16 if heavy_prop else 10
	var near=area=="maze" and p.y>184+camera_shift.y and p.y<248+camera_shift.y and absf(p.x-320-camera_shift.x)<26
	var plant=key in ["flowers","fern","shrooms","stump"]
	var organic=plant or key in ["bones","shards","geode","rubble","stalagmite"]
	var factor=.82 if organic and not heavy_prop else 1.
	var root=p+Vector2(0,3 if organic else 1)
	var c=[Color("cdc5f7"),Color("c4e1ef"),Color("c5e2ae"),Color("f5d9c4"),Color("cce8aa")][depth]
	if area!="maze":c=Color("efe1df")
	var fade=Color(c,.47 if heavy_prop and near else 1.)
	spr("contact",p+Vector2(1,width*.59),width*.042)
	if heavy_prop:diamond(p+Vector2(4,2),width+4,width*.37,Color("09071373"))
	if key=="pillar":
		diamond(p,19,8,SHADOW)
		diamond(p-Vector2(0,2),18,8,Color("767392"))
		diamond(p-Vector2(0,4),16,7,Color("444562"))
	# Soil and loose chips continue across the foot of the prop.
	var seed_id=absi(hash(key))
	for i in 9:
		var v=Vector2.from_angle(i*2.39+seed_id%8)*Vector2(width*(.7+.17*(i%4)),width*.34)
		var spot=p+v
		var color=Color("507250") if plant else Color("66556a") if depth==0 else Color("747586")
		diamond(spot,2+i%4,1+(i%2),Color(color.darkened(.48),.8))
		if organic:box(spot.x,spot.y-1,2,1,Color(color.lightened(.16),.75))
		if plant:line(spot,spot+Vector2(i%5-2,-3-i%4),color,1)
	if key=="banner":line(p,p-Vector2(0,48),Color("a77859"),3)
	spr(key,root,factor,fade)
	if organic:
		for j in [-1,1]:
			var at=p+Vector2(j*7,1)
			diamond(at,4,2,Color("2a2a33ba"))
			diamond(at-Vector2(0,1),3,1,Color("67864b" if plant else "766777"))
	if key=="candles":lamp(p-Vector2(0,23),54,.5)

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
		portal_arch(Vector2(320,82),"lit" if stats.north else ("south" if stats.key else "north"),.97,0.,Color.WHITE)
		for a in [-1,1]:
			var p=Vector2(320+a*226,190)
			portal_arch(p,"lit",.58,a*1.03,Color("f9ddba"))
			lamp(p-Vector2(0,15),74,.72)
			# Hanging trade emblems face into the hall above each door.
			var crest=p+Vector2(-a*2,-63)
			for u in [-1,1]:line(crest+Vector2(7*u,-16),crest+Vector2(7*u,-4),COPPER,2)
			diamond(crest,14,16,SHADOW)
			diamond(crest,12,14,GOLD)
			diamond(crest,11,13,Color("813a33") if a<0 else Color("243c62"))
			if a<0:spr("potion",crest+Vector2(0,7),1.25)
			else:
				for u in [-1,1]:weapon(crest+Vector2(5*u,6),-PI*.5-u*.67,16,0)
			ground_item(Vector2(320+a*168,159),"barrel")
			ground_item(Vector2(320+a*190,147),"crate")
			ground_item(Vector2(320+a*172,249),"crate")
			ground_item(Vector2(320+a*149,257),"barrel")
		for i in range(1,5):
			if not stages[i].visited:continue
			var pt=SHORTCUTS[i]
			var dx=pt.x-320.
			var grade=dx*.49/sqrt(236.*236.-dx*dx)
			portal_arch(pt,"open",.70,grade,Color("b5d5ed"))
			lamp(pt-Vector2(0,17),49,-.61)
			box(pt.x-12,pt.y-34,25,14,SHADOW)
			box(pt.x-10,pt.y-33,21,1,GOLD)
			text(DEPTH[i],pt.x,pt.y-30,WHITE,1,1)
		if not stats.portal.is_empty():draw_link(CENTER)
		for i in 2:layer(HALL_PEOPLE[i],"person",i)
	elif st().boss and not st().reward:
		shadow(CENTER,18)
		spr("chest0",CENTER,1.35)
		lamp(CENTER-Vector2(0,19),69,1.0)
	for a in [-1,1]:
		for p in [Vector2(52 if area=="hall" else 66,73),Vector2(211,127)]:
			sconce(Vector2(320+a*p.x,p.y),76,.94)

func foreground():
	if area=="vault":portal_arch(Vector2(320,326),"open",.82,0.,Color.WHITE)
	if area in ["hall","arena"]:
		var rim=preload("res://art/hall_front.png") if area=="hall" else preload("res://art/arena_front.png")
		surface.draw_texture(rim,Vector2.ZERO)
		for a in [-1,1]:
			if area=="hall":signboard(320+a*211,206,"Shop" if a<0 else "Armory")
			for p in [Vector2(167,277),Vector2(80,305)]:
				sconce(Vector2(320+a*p.x,p.y),76,.94)
		portal_arch(Vector2(320,323),"south" if area=="hall" else "open",.83,0.,Color.WHITE)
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

func glint(p,r,c):
	diamond(p,r*1.75,r*.28,c)
	diamond(p,r*.31,r*1.4,c)
	diamond(p,maxf(1,r*.35),maxf(1,r*.35),WHITE)

func gauntlet(p,c):
	diamond(p,5,5,SHADOW)
	diamond(p,4,4,c.darkened(.38))
	box(p.x-3,p.y-3,6,3,c)
	box(p.x-2,p.y-3,3,1,WHITE)

func limb(shoulder,grip,c,elbow):
	var mid=(shoulder+grip)*.5+elbow
	for width in [8,5,2]:
		var tint=SHADOW if width==8 else c.darkened(.53) if width==5 else c
		var bias=Vector2(0,-1 if width==2 else 0)
		line(shoulder+bias,mid+bias,tint,width)
		line(mid+bias,grip+bias,tint,width)
	diamond(mid,3,3,c.darkened(.24))

func crescent(p,a,spin,reach,phase,c):
	var fade=sin(PI*clampf(phase,0.,1.))
	if fade<.02:return
	var previous=Vector2.from_angle(a)
	for j in range(1,19):
		var v=Vector2.from_angle(a-spin*j*.102)
		var f=1.-j/19.
		var length=reach+sin(j*.19)*4
		line(p+previous*length,p+v*length,Color(c,.28*f*fade),14*f+2)
		line(p+previous*length,p+v*length,Color(c,fade*f),7*f+1)
		line(p+previous*(length+2),p+v*(length+2),Color(WHITE,fade),1.8)
		if j in [6,12,17]:diamond(p+v*(length+9*f),2,2,WHITE)
		previous=v

func sweep(p,angle,t,big,id,edge,flip):
	var style=Gear.STYLE[id]
	var spin=-1. if flip else 1.
	var contact=.56 if big else .25
	var phase=clampf(.5+(t-contact)/(.48 if big else .44),0.,1.)
	var draw_back=1.-smoothstep(0.,contact,t)
	var punch=smoothstep(.03,contact,t)*(1.-smoothstep(contact+.04,1.,t))
	var d=Vector2.from_angle(angle)
	var side=Vector2(spin,0)
	var shoulder=p+side*7
	var metal=Color(Gear.CLOTH[stats.armor]).lightened(.32)
	var palm=p
	var reach=46. if big else 36.
	var a=angle
	if style in ["spear","fork","glaive"]:
		# The rear hand braces at the hip. The lead hand pushes the shaft
		# forward with the torso and pulls it back along the same axis.
		var ready=-PI*.5+spin*.52
		a=lerp_angle(ready,a,smoothstep(0.,contact*.66,t)*(1.-smoothstep(.81,1.,t)))
		a+=spin*(.34*(phase-.5) if style=="glaive" else -.12*draw_back)
		d=Vector2.from_angle(a)
		palm=p+d*(4+15*punch-8*draw_back)+Vector2(0,3-4*punch)
		reach=59. if style!="glaive" else 55.
		var rear=palm-d*17.
		limb(p-side*6,rear,metal,Vector2(-3*spin,3))
		line(rear-d*7,palm,SHADOW,6)
		line(rear-d*7,palm,HIGHLIGHT,3)
		gauntlet(rear,metal)
		if punch>.32:
			for j in [-1,1]:
				var off=d.orthogonal()*j*(6+5*(1.-punch))
				line(palm+d*12+off,palm+d*reach+off*.5,Color(edge,punch*.7),3)
				line(palm+d*32+off,palm+d*reach+off*.5,WHITE)
			glint(palm+d*reach,punch*6,edge)
	elif style=="maul":
		# Clamp to the impact point, dwell, then lift. No follow-through.
		var target=screen_pos(hammer_impact if strike_done else maul_point())
		var force=smoothstep(contact*.37,contact,t)*(1.-smoothstep(contact+.2,1.,t))
		var start=p+Vector2(-spin*14,-47)
		var peak=start.lerp(target,force)+Vector2(spin*26,-18)*sin(PI*force)
		d=(peak-p).normalized()
		palm=p+d*13
		a=d.angle()
		reach=clampf(palm.distance_to(peak)*1.22,29,68)
		if force>.15 and force<.99:line(palm,peak,Color(edge,.38),9)
		if force>.98:glint(peak,9,edge)
		limb(p-side*6,palm-d*8,metal,Vector2(-4*spin,5))
		gauntlet(palm-d*8,metal)
	else:
		var span={"knife":1.17,"sabre":2.35,"axe":1.98,"hook":2.42}.get(style,1.84)
		if big:span+=.28
		if style=="knife":reach-=10
		a+=spin*(lerpf(-span,span,smoothstep(0.,1.,phase))+.52*draw_back-.48*smoothstep(.78,1.,t))
		palm=p+Vector2.from_angle(a)*(10+sin(phase*PI)*6)
		crescent(p,a,spin,reach+16,phase,edge)
		if absf(phase-.5)<.13:glint(palm+Vector2.from_angle(a)*reach,6,edge)
	limb(shoulder,palm,metal,Vector2(2*spin,4))
	weapon(palm,a,reach,id)
	gauntlet(palm,metal)

func fracture_art(mark):
	var at=screen_pos(mark.at)
	var age_s=mark.age
	var fade=1.-smoothstep(.6,1.55,age_s)
	for path in mark.paths:
		var prev=at
		for j in range(1,path.size()):
			var tip=at+path[j]*minf(1.,age_s*14)
			line(prev,tip,Color(SHADOW,fade),5.-j*.8)
			line(prev+Vector2.DOWN,tip+Vector2.DOWN,Color(mark.color,fade*.76),1)
			prev=tip
	if age_s<.24:
		ring(at,age_s*213,Color(mark.color,1.-age_s/.24),4)
		glint(at,16*(1-age_s/.24),mark.color)
	for chip in mark.chips:
		var h=age_s*(chip[1]-235.*age_s)
		if h<0:continue
		var ground=at+chip[0]*Vector2(1,.54)*age_s
		diamond(ground,chip[2],1,Color(SHADOW,.6))
		diamond(ground-Vector2(0,h),chip[2],chip[2]*1.2,Color("766778"))
		diamond(ground-Vector2(1,h+1),chip[2]*.7,chip[2]*.45,PAPER)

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
					line(prev,a,Color("c62153",opacity*.46),8.-i*.39)
					line(prev,a,Color("ff7043",opacity),5.-i*.28)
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
	line(from,from+v*wind,Color(hot,.7),4)
	var progress=from+v*wind
	diamond(progress,6,6,hot)
	diamond(progress,3,3,WHITE)
	for i in range(0,int(v.length()),26):
		var k=from+dir*minf(i+fmod(time*45,26),v.length())
		for side in [-1,1]:line(k,k-dir*5+n*3*side,hot,2)
	diamond(to,5,5,hot)
	diamond(to,2,2,SHADOW)

# Carry an enemy weapon on the actual fist, including during recovery.
func swing_arm(e,id,fist,aim,wind,act,contact):
	var side=-1 if e.facing else 1
	var length=49 if e.boss>=0 else 32
	var base=-PI*.5+side*.57
	var a=base
	if e.move not in Beasts.SHOTS and (e.wind>0 or e.swing>0):
		var t=contact if e.wind>0 else 1.+act
		if Gear.STYLE[id]=="maul":
			var target=screen_pos(e.p+from_plane(e.aim*.68))
			var power_s=smoothstep(.1,1.,t)*(1.-smoothstep(1.58,2.,t))
			a=lerp_angle(-PI*.5-side*.44,(target-fist).angle(),power_s)
			length=lerpf(42.,clampf(fist.distance_to(target)*1.23,28.,65.),power_s)
			if power_s>.93:glint(target,8,FIRE)
		else:
			var stage=clampf(t*.5,0.,1.)
			var theta=aim.angle()+side*lerpf(-1.94,1.94,smoothstep(0.,1.,stage))
			a=lerp_angle(base,theta,smoothstep(.0,.43,wind) if e.wind>0 else 1.-smoothstep(.64,1.,act))
			crescent(fist,a,side,length,stage,FIRE)
	weapon(fist,a,length,id)
	if e.boss==0:glint(fist,2.5,GOLD)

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
	if e.slow>0:col=Color(.55,1.23,1.6)
	elif e.dot>0:col=Color(.8,1.42,.67) if e.venom else Color(1.6,.76,.5)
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
		for a in [-1,1]:line(p-aim*42+aim.orthogonal()*12*a,p,DIAMOND if near else Color("ff9933"),3)
		if near:ring(p,38,DIAMOND,2)
	var overlaps=p.y>screen_pos(hero).y and p.y-screen_pos(hero).y<(94 if big else 46) and absf(p.x-screen_pos(hero).x)<(52 if big else 21)
	if overlaps:col.a=.55
	if e.boss==2:lamp(p-Vector2(0,38),133,1.1)
	var pose=actors.draw(self,e,p,aim,wind,act,col)
	var body=pose[0]
	# Small cues distinguish wing beats, drifting souls and planting feet.
	if (big and e.boss==2) or (not big and e.kind in [1,4]):
		for j in [-1,1]:
			var hop=fposmod(age*(1.13 if big else 2.1)+e.id*.27+j*.17,1.)
			var mark=body+Vector2(j*(25+hop*19)*(1.6 if big else .87),hop*21-(47 if big else 20))
			line(mark,mark+Vector2(j*5,8),Color(GOLD if big else SILVER,.68*(1.-hop)),2)
	elif e.boss==4 or (not big and e.kind==11):
		for i in 6:
			var drift=fposmod(age*.9+i*.17,1.)
			var mote=body+Vector2(sin(age*2+i*5)*(36 if big else 18),5-30*drift)
			diamond(mote,1,3,Color(DIAMOND if big else Color("eb71ef"),1.-drift))
	elif e.get("walking",false):
		var stride=e.get("stride",0.)*2
		var step=fposmod(stride,1.)
		var dust=p+Vector2((-1 if int(stride)%2 else 1)*(9+step*7),-6*step)
		diamond(dust,4*step+.5,2*step+.1,Color(PAPER,(1.-step)*.53))
	if e.dot>0:
		for i in 6:
			var k=fposmod(age*1.8+i*.25,1.)
			var ember=body+Vector2(18*sin(i*5+age),-4-k*38)
			diamond(ember,2,4,Color("97ff61") if e.venom else FIRE)
			if not e.venom and i%2==0:flame(body+Vector2((i-2)*5,-5-k*13),.8+.22*sin(age*12+i),i)
		if not e.venom:lamp(p-Vector2(0,14),64,.9)
	if e.slow>0:ring(p,22,Color("9edaff"),2)
	var hand=body-Vector2(0,40 if big else 20)
	if e.wind>0 and e.move in Beasts.SHOTS:
		var target=screen_pos(e.target)
		var focus=target+Vector2(0,4)
		var radius=39.-wind*22
		for j in 4:
			var theta=j*PI/2+wind*1.1
			var hot=Color("ff7150") if wind<.75 else GOLD
			surface.draw_arc(focus,radius,theta,theta+1.15,12,Color(hot,.9),2.)
			var dir=Vector2.from_angle(theta)
			line(focus+dir*radius,focus+dir*(radius+5),hot,2)
		var muzzle=hand+aim*(28 if big else 16)
		if e.kind==6 and not big:muzzle=pose[1]
		if e.kind==8 and not big:muzzle=hand+aim*20
		if e.kind==2 and not big:muzzle=body-Vector2(0,18)+aim*9
		if big:
			for i in 4:
				var phi=age*4+i*PI*.5
				surface.draw_arc(muzzle,8+14*wind,phi,phi+1.05,8,Color("ffd499"),2)
				diamond(muzzle+Vector2.from_angle(phi)*(8+14*wind),3,4,WHITE)
		for i in 6:
			var ray=Vector2.from_angle(i*TAU/6+age*5)
			diamond(muzzle+ray*(17-12*wind),2,3,GOLD)
		glint(muzzle,3+wind*7,Color("ff8957"))
	if pose[2]:return
	var armed=e.boss in [0,6] or (not big and e.kind in [0,3])
	if armed:
		var id=1 if e.boss==0 else 2 if e.boss==6 else 11 if e.kind==3 else 0
		swing_arm(e,id,pose[1],aim,wind,act,contact)
	elif not big and e.kind==8:
		var dir=aim if wind>0 or e.swing>0 else Vector2(-1 if e.facing else 1,0)
		var mid=hand+dir*(14+wind*4)
		var nock=mid-dir*(5+wind*19)
		limb(hand,mid,Color("8fbd65"),dir.orthogonal()*4)
		limb(hand,nock,GOLD,-dir.orthogonal()*6)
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
	if e.get("alert",0.)>0:
		var dot=Vector2(p.x,y-19-abs(sin(e.alert*8))*4)
		diamond(dot,10,14,SHADOW)
		diamond(dot,8,12,Color("da473c"))
		box(dot.x-3,dot.y-8,6,10,SHADOW)
		box(dot.x-2,dot.y-7,4,8,WHITE)
		box(dot.x-3,dot.y+3,6,5,SHADOW)
		box(dot.x-2,dot.y+3,4,4,WHITE)
		for sign_x in [-1,1]:line(dot+Vector2(sign_x*10,0),dot+Vector2(sign_x*15,-5),GOLD,2)
	if not big and e.id in [0,1] and area=="maze" and stats.quests[maze().guide+3]==1:
		text("Guard",p.x,y-24,FIRE,1,1)
	if not big and (e.hp<e.max or e.wind>0 or e.stun>0):
		box(p.x-13,y-1,26,5,SHADOW)
		box(p.x-12,y,24*e.hp/e.max,3,FIRE)
	if big:return
	if e.stun>0:text("* * *",p.x,y-11,DIAMOND,1,1)
	elif e.wind>0 and e.move not in Beasts.SHOTS and e.get("alert",0.)<=0:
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
	var progress=1.-swing/(.5 if heavy else .28) if swing>0 else 0.
	var contact=.56 if heavy else .25
	var pull=sin(PI*clampf(progress/contact,0.,1.)) if swing>0 else 0.
	var drive=smoothstep(.0,contact,progress)*(1.-smoothstep(contact+.04,1.,progress))
	var spear=style in ["spear","fork","glaive"]
	var hammer=style=="maul"
	var sign_x=-1 if flipped else 1
	var stride=sin(walk_clock*1.7) if walking else 0.
	var metal=Color(Gear.CLOTH[stats.armor])
	var guard=1. if shield>0 else 0.
	# Plant the forward boot and sink the hips before transferring weight.
	var hip=body-Vector2(0,9)+aim*(drive*5-pull*2)+Vector2(0,2*pull+3*drive+2*guard)
	for side in [-1,1]:
		var stretch=side*(5.+(6 if spear else 4)*drive+guard*2)
		var lift=maxf(0.,side*cos(walk_clock*1.7))*4 if walking else 0.
		var foot=p+Vector2(sign_x*(stretch+side*stride*4),-lift-2+stride*side*2)+aim*drive*side*3
		var knee=hip.lerp(foot,.52)+Vector2(sign_x*(2+side*2),-2-drive*2)
		limb(hip+Vector2(side*sign_x*3,0),foot,metal,knee-hip.lerp(foot,.5))
		box(foot.x-5,foot.y-3,10,6,SHADOW)
		box(foot.x-4,foot.y-2,8,3,metal.darkened(.47))
		box(foot.x-3,foot.y-2,5,1,SILVER)
	var tilt=sign_x*((.37 if spear else .27)*drive-(.38 if hammer else .19)*pull+.18*guard+.046*stride)
	var center=hip-Vector2(0,5+absf(stride)*2)
	var arm=center+Vector2(sign_x*8,0)
	var grip=arm+Vector2(sign_x*(5+stride*3),3-guard*9)
	var rear=aim.y<-.16
	var wrist=center+Vector2(sign_x*(-12+3*stride),2-pull*6)
	if (spear or hammer) and swing>0:wrist=hip-Vector2(sign_x*11,1)
	var hook=wrist+Vector2(stride*1.8,12-4*drive)
	if swing<=0 or not (spear or hammer):limb(center-Vector2(sign_x*7,1),wrist,metal,Vector2(-sign_x*3,-2))
	if rear and swing<=0:weapon(grip,-PI*.5+.52*sign_x,54 if spear else 25,stats.weapon)
	surface.draw_set_transform(center.round()+shake,tilt)
	spr("body%d_%d"%[stats.armor,int(rear)],Vector2(0,14),1,col,flipped)
	surface.draw_set_transform(shake)
	spr("lantern",hook,.91)
	if swing>0:
		var shoulder=center+aim*((8 if spear else 4)*drive-3*pull)
		sweep(shoulder,aim.angle(),progress,heavy,stats.weapon,edge,flipped)
	else:
		limb(arm,grip,metal,Vector2(sign_x*2,1))
		if not rear:
			var a=-PI*.5+sign_x*(.59+stride*.09-.36*guard)
			weapon(grip,a,54 if spear else 18 if style=="knife" else 26,stats.weapon)
		gauntlet(grip,metal.lightened(.32))
	if shield>0 or parry_flash>0:
		var aura=body-Vector2(0,17)
		var k=1.-shield/PARRY
		ring(p,35-k*10,DIAMOND,2)
		for i in 4:
			var a=TAU*i/4+k*.65
			surface.draw_arc(aura,23,a,a+1.3,10,DIAMOND,2.)
			diamond(aura+Vector2.from_angle(a)*23,2,3,WHITE)
		if parry_flash>0:
			var t=1.-parry_flash/.38
			for i in 12:
				var ray=Vector2.from_angle(i*TAU/12+.3)
				line(aura+ray*(13+46*t),aura+ray*(34+31*t),Color(WHITE,1.-t),3)
			surface.draw_arc(aura,20+29*t,0,TAU,32,Color(DIAMOND,1.-t),3.)

var incoming=INF

func impact_time(origin,dir,distance,speed):
	var rel=planar(hero-origin)
	var across=absf(rel.cross(dir))
	var ahead=rel.dot(dir)
	if across>=.34 or ahead<0 or ahead>distance+.34:return INF
	if area=="maze" and not maze().shot_clear(origin,hero):return INF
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
					if n in m.tiles and item in ["bones","rubble","fern","shrooms","flowers","shards"]:
						at+=Vector2(absi(hash(n))%15-7,absi(hash(n.y))%7-3)
					if item in ["throne","table","feast","banner","books","rack"]:lamp(at-Vector2(0,19),89,.4)
					if item in ["bones","rubble","shards","flowers"]:ground_item(at,item)
					else:layer(at,"prop",item)
					if item in ["geode","candles"] and absf(at.x-320)<190 and absf(at.y-180)<124:lamp(at-Vector2(0,16),40,-.6 if item=="geode" else .75)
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
	var gate=screen_pos(Vector2(m.doorways[m.end]))
	var unlocked=burn>=0 if depth==4 else st().wards.size()==3
	layer(gate,"gate",["lit" if unlocked else "gate",m.doorways[m.end]-m.end])
	if gate.distance_to(Vector2(320,180))<430:lamp(gate-Vector2(0,14),65,1)
	layer(screen_pos(Vector2(m.doorways[m.start])),"gate",["open",m.doorways[m.start]-m.start])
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

func path_lights(points,color):
	var head=fposmod(age*3.8,5.)
	for i in range(points.size()-1):
		var here=screen_pos(Vector2(points[i]))
		var next=screen_pos(Vector2(points[i+1]))
		if here.distance_to(screen_pos(hero))>272:continue
		for j in 4:
			var p=here.lerp(next,j*.25)
			if j==2 and i%2==1:lamp(p,41,-.51)
			if p.distance_to(screen_pos(hero))<14:continue
			var k=1.-fposmod(head-i-.25*j,5.)/5.
			var pulse=k*k*k
			var glow=Color(color,.23+.24*pulse)
			surface.draw_circle(p,4+pulse*4,glow)
			diamond(p,2.5+2.4*pulse,2.+pulse*2,color)
			if pulse>.4:glint(p,3.*pulse,WHITE)
			diamond(p,1,1,WHITE)
			if j==2:
				var d=(next-here).normalized()
				for a in [-1,1]:line(p+d*5,p-d*2+d.orthogonal()*a*4,Color(color,.92),1.75)

func routes():
	if area!="maze":return
	if trail_time>0 and trail:path_lights([maze().people[maze().guide]]+trail,Color("70f5c7"))
	if not bag_path.is_empty():
		var pos=Vector2i(hero.round())
		var points=[pos]
		for i in 9:
			var last=pos
			for d in Maze.DIRS:
				if bag_path.get(last+d,99999)<bag_path.get(last,0):
					pos=last+d
					points.append(pos)
					break
			if pos==last:break
		path_lights(points,Color("7acbff"))

func transformation(p,e):
	var fraction=1.-changing/1.45
	var pos=screen_pos(reveal_from).lerp(p,smoothstep(.38,.72,fraction))
	var pulse=sin(PI*fraction)
	shadow(pos,15)
	lamp(pos-Vector2(0,17),113,-pulse)
	ring(pos,19+pulse*18,Color("ef72ff"),2)
	if fraction<.57:
		spr("npc"+str(maze().guide+2),pos+Vector2(sin(time*63)*pulse*4,-pulse*9),1.,Color(1.35,1.-pulse*.74,1.5))
	else:draw_enemy(e,pos)
	for i in 18:
		var phase=TAU*i/18+fraction*4.8
		var h=fposmod(i*.37+fraction*2.,1.)
		var q=pos+Vector2(cos(phase)*(9+24*pulse),sin(phase)*10-h*61.)
		diamond(q,3*pulse,7*pulse,Color("b344ef"))
		diamond(q,pulse,4*pulse,WHITE)
	if absf(.56-fraction)<.14:glint(pos-Vector2(0,24),38*(1.-absf(.56-fraction)/.14),Color("ff8cda"))

var ash=[]
func draw_ash():
	if not ash:
		var random=RandomNumberGenerator.new()
		random.seed=stats.seed
		for j in 93:
			ash.append([random.randf_range(0,690),random.randf_range(0.,7.),random.randf_range(13.,82.),random.randf_range(-8.,44.),random.randf_range(.7,3.8),random.randf_range(4.,28.),random.randf_range(.6,2.35)])
	for item in ash:
		var t=age+item[1]*10.
		var gust=sin(age*1.3)*12.+sin(age*.38)*29.
		var drift=t*item[4]
		var x=fposmod(item[0]+t*item[3]+gust*item[6]+item[5]*sin(drift)+6*cos(drift*2.7),690.)-25.
		var y=386.-fposmod(t*item[2]+item[5]*.53*cos(drift*.92)+5.*sin(drift*2.1),410.)
		var p=Vector2(x,y)
		var glow=.58+.36*sin(t*7.+item[0])+.06*cos(drift)
		var c=Color("fce5c9") if item[2]<34 else Color("ffb857") if item[0]<230 else FIRE
		var v=Vector2(item[3]+cos(drift)*item[5]*item[4],-item[2]).normalized()
		if item[6]>1.75:line(p-v*item[6]*2.2,p,Color(c,glow*.48),2.)
		diamond(p,item[6],item[6]*(1.25+.35*cos(drift)),Color(c,glow))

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
	routes()
	for mark in fractures:fracture_art(mark)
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

	var tones=[Color("ffcd72"),Color("94e6ff"),Color("b6f884"),GOLD,Color("ffda82")]
	for i in 42:
		var x=fmod(i*123.456+6*sin(i+time)+20,640)
		var y=360-fmod(i*71.72+time*(3+i%8),360)
		var tint=Color(tones[depth],.45+.4*sin(i*3+time*1.8))
		if area=="maze" and depth in [2,4] and i%6==0:
			var leaf=Vector2(x+sin(time+i)*17.,360-y)
			line(leaf,leaf+Vector2(4*cos(time*4+i),2),tint,2)
		else:box(x,y,1,1,tint)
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
