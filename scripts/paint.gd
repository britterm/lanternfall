extends "res://scripts/core.gd"
const ATLAS=preload("res://art/sprites.png")
const GLYPHS=preload("res://art/letters.png")
const S=preload("res://scripts/sprites.gd").RECTS
const WIDTH=preload("res://scripts/type.gd").WIDTH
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
			"prop":spr(data,p)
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
				var close=p.y>184 and p.y<255 and absf(p.x-320)<49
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
		box(p.x-2,y-1,5,10,SHADOW)
		box(p.x-2,y+8,5,5,SHADOW)
		box(p.x-1,y,3,7,c)
		box(p.x-1,y+9,3,3,c)
		box(p.x-1,y,1,4,WHITE)

func hall():
	surface.draw_texture(HALL if area=="hall" else ARENA,Vector2.ZERO)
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
		for i in 2:layer(HALL_PEOPLE[i],"person",i)
	elif st().boss and not st().reward:
		shadow(CENTER,18)
		spr("chest0",CENTER,1.35)
		lamp(CENTER-Vector2(0,19),69,1.0)
	for a in [-1,1]:
		for p in [Vector2(66,73),Vector2(211,127)]:
			sconce(Vector2(320+a*p.x,p.y),76,.94)

func foreground():
	if area in ["hall","arena"]:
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

func draw_enemy(e,p):
	var big=e.boss>=0
	if p.x< -110 or p.x>750 or p.y< -60 or p.y>480:return
	var bob=round(sin(time*(4 if big else 6)+e.id)*1.1)
	var col=Color(2.8,2.0,2.0) if e.flash>0 else Color.WHITE
	shadow(p,32 if big else 14)
	if e.wind>0:
		ring(p,e.reach*62,Color("fc583986"),2)
		var pct=e.wind/e.wind_time
		ring(p,e.reach*62*(.15+.85*pct),GOLD if e.wind>PARRY else DIAMOND,2)
		col=Color(1.5,.83,.75)
	if e.swing>0:ring(p,62*e.reach*(1-e.swing*4),Color("ffcb8f"),2)
	if big:
		if e.boss==2:
			for x in [-24,-9,8,25]:flame(p+Vector2(x,-48+abs(x)*.53),1.5,x)
			lamp(p-Vector2(0,38),153,1.5)
		spr("boss"+str(e.boss),p+Vector2(0,bob),1.0,col,e.facing)
	else:
		spr("mob"+str(e.kind)+str(int(time*4+e.id)%2),p+Vector2(0,bob),1.0,col,e.facing)
	var y=p.y-(85 if big else 37)
	if not big and (e.hp<e.max or e.wind>0 or e.stun>0):
		box(p.x-13,y-1,26,5,SHADOW)
		box(p.x-12,y,24*e.hp/e.max,3,FIRE)
	if e.stun>0:text("* * *",p.x,y-11,DIAMOND,1,1)
	elif e.wind>0:
		text("!",p.x,y-17,DIAMOND if e.wind<=PARRY else GOLD,2,1)
		box(p.x-13,y-7,26,4,SHADOW)
		box(p.x-12,y-6,24*(1-e.wind/e.wind_time),2,GOLD)
		box(p.x+12-24*PARRY/e.wind_time,y-6,24*PARRY/e.wind_time,2,DIAMOND)

func hero_frame(frame):
	if stats.armor==0 and stats.weapon==0:return "hero"+str(frame)
	return "hero%d%d%d"%[stats.armor,stats.weapon,frame]

func draw_hero():
	var p=screen_pos(hero).round()
	var flipped=screen_delta(face).x<0
	var frame=(4 if screen_delta(face).y<-.05 else 0)+(int(walk_clock)%4 if walking else 0)
	var col=Color.WHITE
	if red_flash>.03 and int(red_flash*16)%2==0:col=Color(1.3,.66,.71,.8)
	shadow(p,15)
	spr(hero_frame(frame),p,1.0,col,flipped)
	if shield>0:
		ring(p,25+shield*35,DIAMOND,2)
		surface.draw_arc(p-Vector2(0,18),22,0,TAU,24,Color("a0fff8"),1)
	if swing>0:
		var angle=screen_delta(face).angle()
		var progress=1.0-swing/(.5 if heavy else .28)
		var radius=(79 if heavy else 59)
		var arc=PackedVector2Array()
		for i in 14:
			var a=angle+(progress-.5)*4-i*.09+.61
			arc.append((p+Vector2(cos(a),sin(a)*.56)*radius-Vector2(0,12)).round())
		surface.draw_polyline(arc,GOLD if heavy else WHITE,4 if heavy else 2)
		line(arc[0],p.lerp(arc[0],.34),WHITE,2)

func draw_wall(p,wall):
	var m=maze()
	var c=Color(.76,.84,.96) if depth<4 else Color.WHITE
	if depth==4 and p.y>=184 and p.y<270 and abs(p.x-320)<66:c.a=.32
	spr("wall"+str(depth)+m.variant(wall),p+Vector2(0,22),1.0,c)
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
			if n in m.tiles:
				spr("floor"+str(depth)+variant,p+Vector2(0,22))
				if depth==1 and variant in ["1","2","4"]:
					var wave=Vector2(sin(time*2+p.x)*4,sin(time+p.y)*2)
					line(p+wave,p+wave+Vector2(8,0),Color("62ceb793"))
				if depth==3 and variant=="2":
					var top=p+Vector2(59,-126)
					surface.draw_colored_polygon([p-Vector2(14,0),top,top+Vector2(10,0),p+Vector2(16,0)],Color("ffd67919"))
				if n in m.decorations and depth<4:
					layer(p+Vector2(-22,1),"small","crate" if m.decorations[n] else "barrel")
				if burn>=0 and m.forest_distance[n]<=radius+1:
					layer(p,"fire")
			else:layer(p,"wall",n)
	for i in m.loot.size():
		var p=screen_pos(Vector2(m.loot[i]))
		if p.distance_squared_to(Vector2(320,180))<200000:layer(p,"chest",i)
	for i in m.seals.size():
		var p=screen_pos(Vector2(m.seals[i]))
		if p.distance_to(Vector2(320,180))<385:layer(p,"ward",i)
	for i in m.people:
		if stats.quests[i]!=2:layer(screen_pos(Vector2(m.people[i])),"person",i)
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
		for j in 72:
			var x=fmod(j*13.27+time*18,640)
			var y=360-fmod(time*(17+j%23)+j*45.14,360)
			box(x+6*sin(j+time*3),y,1,2,GOLD if j%2 else FIRE)

func _draw():
	surface=self
	layers.clear()
	light_count=0
	shake=Vector2(randf_range(-quake,quake),randf_range(-quake,quake)).round()
	draw_set_transform(shake)
	match area:
		"hall","arena":hall()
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
