extends RefCounted

# Sprite, starting durability, move speed, tell duration, attack, damage.
const FOES=[
	["skeleton",19,1.23,.70,"sabre",3],
	["bat",13,2.04,.49,"bite",2],
	["spore",22,.93,.86,"spit",3],
	["sentinel",31,.89,1.05,"maul",5],
	["nightwing",15,1.96,.48,"bite",3],
	["beetle",28,.86,.91,"crush",4],
	["seer",16,1.08,.86,"bolt",3],
	["wolf",17,1.88,.58,"claw",3],
	["archer",20,1.14,.83,"arrow",4],
	["imp",16,1.81,.49,"talon",3],
	["golem",32,.78,1.06,"fist",5],
	["shade",24,1.44,.69,"rend",4]]
const GROUPS=[[1,5,0,6],[0,9,8,10],[2,7,10,4],[3,8,9,0],[7,4,2,5]]
const NAMES=["Iron Warden","Briar King","Cinderheart","The Prism Maw","Choir of Bones","Widow Bloom","The Bell Knight","Pale Howler"]
const HEALTH=[110,238,380,72,113,146,191,216]
const DECKS=[
	["cleave","tremor","rush","salvo"],
	["roots","thorns","crush","swipe"],
	["dive","meteor","inferno","talon"],
	["rush","shards","fist"],
	["spirits","bite","tremor"],
	["spores","roots","bite"],
	["cleave","lance","chime"],
	["rush","claw","howl"]]
const SHOTS=["bolt","arrow","spit","salvo","thorns","inferno","shards","spirits","spores","chime","howl"]
const CHARGES=["rush","dive","lance"]
const BLASTS=["meteor","roots"]
const SHOCK=["crush","tremor","maul","fist"]
const RANGED=["bolt","arrow","spit"]

static func unit(p,id,level,boss):
	var kind=GROUPS[level][posmod(id,4)] if id!=500 else 11
	var type=FOES[kind]
	var life=HEALTH[boss] if boss>=0 else type[1]+level*8+(5 if id==500 else 0)
	return {"p":p,"home":p,"id":id,"boss":boss,"kind":kind,"hp":life,"max":life,
		"flash":0.0,"stun":0.0,"wait":.85,"wind":0.0,"wind_time":0.0,"reach":0.0,
		"move":"cleave" if boss>=0 else type[4],"target":p,"facing":false,"swing":0.0,
		"force":4+level if boss>=0 else type[5]+level,"aim":Vector2.DOWN,"charge":0.0,
		"rays":[],"slow":0.,"dot":0.,"pulse":0.,"venom":false,"hit_dir":Vector2.ZERO,"rage":false,"last":"","planned":""}

static func choose(boss,last):
	var choices=DECKS[boss].duplicate()
	choices.erase(last)
	return choices.pick_random()

static func prepare(g,e):
	var kind=FOES[e.kind]
	var big=e.boss>=0
	e.move=kind[4]
	if big:
		e.move=e.planned if e.planned!="" else choose(e.boss,e.last)
		e.planned=""
	e.last=e.move
	e.target=g.hero
	e.aim=g.planar(g.hero-e.p).normalized()
	if e.aim==Vector2.ZERO:e.aim=Vector2.DOWN
	e.reach=1.83 if big else 1.11
	var wind=kind[3] if not big else .7
	if e.move in SHOCK:
		e.reach=2.54 if big else 1.42
		wind=1.05
	elif e.move in CHARGES:
		e.reach=3.25
		wind=.88
	elif e.move in BLASTS:
		e.reach=1.07
		wind=1.08
	elif e.move in SHOTS:
		wind=.98
		e.rays=rays(g,e)
	elif e.move in ["claw","talon","swipe"]:wind=.55
	e.wind_time=wind*(.86 if e.rage else 1.0)
	e.wind=e.wind_time
	if big:g.sfx.play("guard" if e.move in CHARGES else "step")

static func rays(g,e):
	var result=[]
	var count=1 if e.move in RANGED else (7 if e.move in ["howl","chime","inferno"] else 3)
	var speed=3.7 if count==1 else 3.35
	if e.move=="arrow":speed=4.3
	for i in count:
		var angle=(i-(count-1)*.5)*(.36 if count==3 else TAU/count)
		var dir=e.aim.rotated(angle)
		var reach=speed*1.95
		if g.area=="maze":reach=g.maze().shot_length(e.p,e.p+dir*reach)
		result.append({"dir":dir,"speed":speed,"distance":reach})
	return result

static func volley(g,e):
	for ray in e.rays:
		g.shots.append({"p":e.p,"dir":ray.dir,"speed":ray.speed,"source":e,
			"force":maxi(2,e.force-1),"life":ray.distance/ray.speed,"style":e.move})
	g.sfx.play("slash")

static func release(g,e,visible,d):
	e.swing=.26
	if e.move in SHOCK:g.smash(e.p+g.from_plane(e.aim*.68),Color("ffad51"))
	e.wait=(.47 if e.rage else .74) if e.boss>=0 else (.95 if e.move in RANGED else .74)
	if e.move in SHOTS:
		volley(g,e)
		return
	if e.move in CHARGES:
		e.charge=.4
		g.sfx.play("cleave")
		return
	g.sfx.play("cleave" if e.move in SHOCK or e.boss>=0 else "slash")
	if e.boss>=0:g.quake=2.1
	if e.move in BLASTS:
		var off=e.aim.orthogonal()
		for k in [-1,1]:
			var loc=e.target+g.from_plane(off*1.38*k)
			if g.area!="maze" or g.maze().can_stand(loc):
				g.hazards.append({"p":loc,"time":1.38,"fire":e.move=="meteor"})
		g.burst(g.screen_pos(e.target),Color("ff8631") if e.move=="meteor" else Color("a8e967"),27)
		if visible and g.planar(g.hero-e.target).length()<=e.reach:g.harm(e.force,e)
	elif visible and d<=e.reach:
		if e.move in SHOCK or e.aim.dot(g.planar(g.hero-e.p).normalized())>-.28:
			g.harm(e.force+(1 if e.move in SHOCK else 0),e)

static func tick(g,e,dt):
	if e.slow>0:
		e.slow-=dt
		if e.wind<=0 and e.stun<=0:dt*=.52
	var d=g.planar(g.hero-e.p).length()
	e.walking=false
	e.alert=maxf(0.,e.get("alert",0.)-dt)
	if d>5.6:e.awake=false
	e.flash=maxf(0,e.flash-dt)
	e.swing=maxf(0,e.swing-dt)
	if e.stun>0:
		e.stun-=dt
		return
	var boss=e.boss>=0
	if e.charge>0:
		e.charge-=dt
		var n=g.step_pos(e.p,g.from_plane(e.aim,1.0),dt*8.0)
		if d<=1.07 and (g.area!="maze" or g.maze().clear_path(e.p,g.hero)):
			e.charge=0
			g.harm(e.force+1,e)
		elif n.distance_to(e.p)<.001:e.charge=0
		else:
			e.stride=e.get("stride",0.)+g.planar(n-e.p).length()
			e.p=n
		return
	if d>5.0 and not boss and e.wind<=0:return
	if e.id in [0,1] and g.area=="maze" and d>3.35 and e.wind<=0:return
	e.wait-=dt
	var visible=g.area!="maze" or g.maze().clear_path(e.p,g.hero)
	if g.area=="maze" and e.id in g.maze().diners and e.hp==e.max and not e.get("awake",false) and e.wind<=0:
		if d>2.15 or not visible:
			e.facing=g.maze().diners[e.id].y>0
			e.wait=.58
			return
	if visible and not boss and d<=5. and not e.get("awake",false):
		e.awake=true
		e.alert=.95
	if e.wind>0:
		e.wind-=dt
		if e.wind<=0:release(g,e,visible,d)
		return
	if boss and g.area=="maze" and d>5.3:return
	e.rage=boss and e.hp<e.max*.46
	e.facing=g.screen_delta(g.hero-e.p).x<0
	var ranged=not boss and FOES[e.kind][4] in RANGED
	var reach=1.57 if boss else (3.62 if ranged else .93)
	# Pick once per tell. A ranged keeper can engage across the arena,
	# while a melee attack requires it to close the gap first.
	if boss:
		if e.planned=="":e.planned=choose(e.boss,e.last)
		if e.planned in SHOTS or e.planned in BLASTS:reach=4.1
		elif e.planned in CHARGES:reach=3.18
	if visible and g.area=="maze" and (ranged or e.planned in SHOTS) and not g.maze().shot_clear(e.p,g.hero):
		# Step clear of the jamb before aiming.
		visible=false
	if d<=reach and visible and e.wait<=0:
		prepare(g,e)
		return
	if d<=reach*.92 and visible:return
	var target=g.hero
	if not visible:
		var loc=Vector2i(e.p.round())
		if loc not in g.path_cache:return
		var best=g.path_cache[loc]
		target=Vector2(loc)
		for u in g.maze().DIRS:
			if g.path_cache.get(loc+u,999)<best:
				target=Vector2(loc+u)
				best=g.path_cache[loc+u]
		var delta_pos=target-Vector2(loc)
		if absf((e.p-Vector2(loc)).cross(delta_pos))>.22:target=Vector2(loc)
	var v=target-e.p
	var dir=g.from_plane(g.planar(v).normalized(),1.0)
	var speed=(1.75 if e.rage else 1.44) if boss else FOES[e.kind][2]
	var next=g.step_pos(e.p,dir,minf(g.planar(v).length(),dt*speed))
	for other in g.enemies:
		if other.id==e.id:continue
		if g.planar(next-other.p).length()<minf(.68,g.planar(e.p-other.p).length()):return
	var distance=g.planar(next-e.p).length()
	e.walking=distance>.0001
	if e.walking and absf(g.screen_delta(next-e.p).x)>.001:e.facing=g.screen_delta(next-e.p).x<0
	e.stride=e.get("stride",0.)+distance
	e.p=next

static func fly(g,dt):
	for shot in g.shots.duplicate():
		var from=shot.p
		var dest=from+g.from_plane(shot.dir*shot.speed*minf(dt,shot.life))
		shot.life-=dt
		var contact=Geometry2D.get_closest_point_to_segment(g.planar(g.hero-from),Vector2.ZERO,g.planar(dest-from))
		var hit=from+g.from_plane(contact)
		var clear=g.area!="maze" or g.maze().shot_clear(from,dest)
		if clear and g.planar(g.hero-hit).length()<.34 and (g.area!="maze" or g.maze().shot_clear(hit,g.hero)):
			g.shots.erase(shot)
			g.harm(shot.force,shot.source,true)
			if g.mode=="dead":return
		elif not clear or shot.life<=0:g.shots.erase(shot)
		else:shot.p=dest
