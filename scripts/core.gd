extends Node2D
const Maze = preload("res://scripts/labyrinth.gd")
const Sound = preload("res://scripts/sound.gd")
const FLOORS=["The Underkeep","Drowned Halls","Rootbound Vault","Twilight Ruins","Dark Woods"]
const DEPTH=["B4","B3","B2","B1","Sky"]
const PEOPLE=["Orin the Seer","Captain Vale","Corin","Linn","Neris","Rowan"]
const BOSSES=["The Iron Warden","Briar King","Cinderheart"]
const WEAPONS=["Wayfarer blade","Cave axe","Sunsteel sabre"]
const ARMORS=["Travel coat","Iron mail","Dawnplate"]
const CENTER=Vector2(320,191)
const SOUTH=Vector2(320,265)
const NORTH=Vector2(320,94)
const HALL_PEOPLE=[Vector2(222,169),Vector2(422,174)]
const SHOP=Vector2(122,191)
const ARMORY=Vector2(518,191)
const BROTHER=Vector2(345,183)
var save_path="user://emberward-v1.save"
const BURN_TIME=90.0
const PARRY=.18
const SPEED=2.32
var sfx=Sound.new()
var stats={}
var stages=[]
var layouts=[]
var depth=0
var area="hall"
var hero=CENTER
var face=Vector2.RIGHT
var walk_clock=0.0
var walking=false
var hp=10
var shield=0.0
var guard_cd=0.0
var hurt_cd=0.0
var red_flash=0.0
var swing=0.0
var swing_cd=0.0
var heavy=false
var strike_done=false
var enemies=[]
var particles=[]
var popups=[]
var quake=0.0
var flash=0.0
var time=0.0
var burn=-1.0
var escape_path={}
var hazards=[]
var fallen={}
var mode=""
var selected=0
var map_index=0
var dialog=[]
var speaker=""
var portrait=-1
var notice=""
var notice_for=0.0
var debug=false
var saved_at=0.0
var age=0.0
var bag_path={}
var path_cache={}
var path_origin=Vector2i(-999,-999)
var fail_reason=""
var debug_seed=0
var last_step=0

func st():
	return stages[depth]

func maze():
	return layouts[depth]

func max_hp():
	return 10+stats.life*2

func power():
	return [3,5,6][stats.weapon]+stats.blades[stats.weapon]*2

func defense():
	return stats.armor+stats.plates[stats.armor]

func note(msg,seconds=2.6):
	notice=msg
	notice_for=seconds

func set_mode(value):
	mode=value
	selected=0
	walking=false
	notice_for=0.0

func talk(name_text,lines,who=-1):
	speaker=name_text
	portrait=who
	dialog=lines
	set_mode("talk")

func new_run(seed_value=0):
	stats={"gold":24,"ore":0,"gems":0,"potions":3,"life":0,"wick":0,"weapon":0,"armor":0,
		"blades":[0,-1,-1],"plates":[0,-1,-1],"quests":[0,0,0,0,0,0],"kills":0,
		"chests":0,"top":0,"north":false,"key":false,"won":false,"packs":[],
		"seed":seed_value if seed_value>0 else randi_range(1,99999999)}
	hp=max_hp()
	age=0.0
	fallen={}
	stages.clear()
	layouts.clear()
	for i in 5:
		stages.append({"wards":[],"chests":[],"dead":[],"lights":[],"boss":false,"reward":false,
				"done":false,"seed":0,"last":null,"visited":false})
		layouts.append(null)
	ensure_floor(0)
	enter("hall",0,CENTER)

func ensure_floor(i):
	if layouts[i]!=null:return
	var state=stages[i]
	var lab
	if state.seed==0:
		var start_seed=stats.seed+1567*i
		for t in 36:
			state.seed=start_seed+t
			lab=Maze.new(i,state.seed)
			if lab.suitable():break
	else:lab=Maze.new(i,state.seed)
	for pair in state.lights:
		if pair is Vector2i:lab.light(pair)
		else:lab.mount(pair[0],pair[1])
	for id in state.wards:lab.light(lab.seals[id])
	if state.last!=null:lab.last=state.last
	layouts[i]=lab

func save_game():
	if debug or stats.is_empty() or mode=="dead" or mode=="win":return
	var f=FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_var([1,stats,stages,fallen,area,depth,hero,hp,burn,age,sfx.muted])
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path+".tmp"),ProjectSettings.globalize_path(save_path))
	saved_at=age

func load_game() -> bool:
	if not FileAccess.file_exists(save_path):return false
	var f=FileAccess.open(save_path,FileAccess.READ)
	if not f:return false
	var data=f.get_var()
	if not (data is Array) or data.size()!=11 or data[0]!=1:return false
	stats=data[1]
	if not stats.has("packs"):stats.packs=[]
	stages=data[2]
	fallen=data[3]
	layouts=[null,null,null,null,null]
	hp=data[7]
	age=data[9]
	sfx.muted=data[10]
	for i in range(stats.top+1):ensure_floor(i)
	enter(data[4],data[5],data[6],false)
	burn=data[8]
	if burn>=0:
		enemies.clear()
		prepare_fire(st().get("origin",Vector2i.ZERO))
	return true

func enter(where,level,pos,write=true):
	area=where
	depth=level
	stats.top=maxi(stats.top,depth)
	ensure_floor(depth)
	update_pack_path()
	hero=pos
	face=Vector2(.5,1)
	enemies.clear()
	hazards.clear()
	particles.clear()
	popups.clear()
	set_mode("")
	burn=-1.0
	quake=0
	flash=0
	swing=0
	swing_cd=0
	shield=0
	guard_cd=0
	hurt_cd=.75
	red_flash=0
	path_origin=Vector2i(-999,-999)
	if area=="maze":
		var m=maze()
		if not st().visited:
			st().visited=true
			note("T   Mount a wall torch to chart the maze.     M   Map",4.7)
			if depth==4:note("Seek Cinderheart in the central clearing.",4.7)
		for i in m.mobs.size():
			if i not in st().dead:spawn(Vector2(m.mobs[i]),i)
		if depth==4 and not st().boss:spawn(Vector2.ZERO,-1,2)
	elif area=="arena" and not st().boss:
		spawn(Vector2(320,147),-1,0 if depth==0 else 1)
	if write:save_game()

func travel(level,home=false):
	if burn>=0:return
	if home:
		enter("hall",0,CENTER)
	elif level==0 and not stages[0].visited:
		enter("hall",0,CENTER)
	else:
		ensure_floor(level)
		enter("maze",level,Vector2(layouts[level].last))
	sfx.play("ward")

func seed_debug(level,place=""):
	new_run(debug_seed)
	for i in range(level+1):
		ensure_floor(i)
		if i<level:
			stages[i].visited=true
			stages[i].done=true
			stages[i].wards=[0,1,2]
			stages[i].boss=true
			stages[i].reward=true
	stats.north=level>0
	stats.gold=125
	stats.ore=12
	stats.potions=6
	stats.life=min(3,level)
	stats.blades[0]=level
	stats.plates[0]=level/2
	hp=max_hp()
	var m=layouts[level]
	if place=="hall":enter("hall",0,CENTER)
	elif place=="boss" and level in [0,2]:
		stages[level].wards=[0,1,2]
		stages[level].visited=true
		enter("arena",level,Vector2(320,232))
	elif level==4 and place in ["boss","fire"]:
		enter("maze",4,Vector2(2,2))
		if place=="fire":
			st().boss=true
			enemies.clear()
			start_fire()
	else:enter("maze",level,Vector2(m.start))

func screen_delta(v):
	return Vector2(v.x-v.y,(v.x+v.y)*.5)*44 if area=="maze" else v

func planar(v):
	# One combat unit is the same distance on every floor and in a boss room.
	return v if area=="maze" else Vector2(v.x,v.y*2)/62.225

func screen_pos(p):
	if area!="maze":return p
	return Vector2(320,184)+screen_delta(p-hero)

func direction(input_dir):
	var a=input_dir.normalized()
	if area=="maze":
		return Vector2(a.x+a.y,a.y-a.x).normalized()
	return Vector2(a.x,a.y*.5)

func step_pos(p,dir,amount):
	var dest=p+dir*amount*(1.0 if area=="maze" else 62.225)
	if area=="maze":
		var at=p
		for k in 2:
			var n=at
			n[k]=dest[k]
			if maze().can_stand(n):at=n
		return at
	if area=="passage":
		return dest.clamp(Vector2(280,86),Vector2(360,269))
	var radius=Vector2(208,101)
	if ((dest-CENTER)/radius).length()>1.0:
		dest=CENTER+((dest-CENTER)/radius).normalized()*radius
	# The southern doorway projects into the room. Stop at the threshold.
	if dest.y>267 and absf(dest.x-320)<44:
		if p.y<=267:dest.y=267
		else:dest.x=320+signf(p.x-320)*44
	return dest

func move_player(delta):
	var v=Vector2.ZERO
	v.x=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	v.y=int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var prev=hero
	if v!=Vector2.ZERO:
		var dir=direction(v)
		if swing<=0:face=dir
		var speed=SPEED*(.43 if swing>0 else 1.0)
		var next=step_pos(hero,dir,speed*delta)
		# Allow sliding past a foe but never walk inside its sprite.
		for e in enemies:
			var gap=1.0 if e.boss>=0 else .73
			var next_d=planar(next-e.p).length()
			if next_d<minf(gap,planar(hero-e.p).length()):
				var normal=planar(hero-e.p).normalized()
				var slide=planar(next-hero).slide(normal)
				if area!="maze":slide.y*=.5
				next=step_pos(hero,slide,1.0)
		hero=next
	walking=prev!=hero
	if walking:
		walk_clock+=delta*9
		if int(walk_clock)/2!=last_step:
			last_step=int(walk_clock)/2
			sfx.play("step")
	if area=="passage" and stats.quests[2]==0 and hero.y>151:meet(2)

func place_light():
	if area!="maze":
		note("Mount torches on the walls inside a maze.")
		return
	var pair=maze().find_mount(hero,1.08,face)
	if pair.is_empty():
		note("Move closer to a tree trunk." if depth==4 else "Move closer to a wall to mount a torch.")
		return
	var wall=pair[0]
	var p=pair[1]
	if not maze().mount(wall,p):
		note("A torch already burns on this wall." if depth<4 else "That tree already has a torch.")
		return
	st().lights.append(pair)
	st().last=p
	maze().last=p
	sfx.play("ignite")
	burst(screen_pos(maze().mount_center(wall))-Vector2(0,16),Color("ffc153"),10)
	note("Torch mounted    /    Map updated",1.1)
	save_game()

func potion():
	if stats.potions<=0:
		note("No tonics left. Find a chest or visit the shop.")
	elif hp==max_hp():note("Already at full health.")
	else:
		hp=mini(max_hp(),hp+6)
		stats.potions-=1
		sfx.play("loot")
		burst(screen_pos(hero),Color("73fdd1"),14)
		save_game()

func spawn(p,id,boss=-1):
	var kind=depth
	if id>=0 and id%4==3:kind=maxi(0,depth-1)
	var life=(8+depth*5) if boss<0 else [60,118,190][boss]
	enemies.append({"p":p,"home":p,"id":id,"boss":boss,"kind":kind,"hp":life,"max":life,
		"flash":0.0,"stun":0.0,"wait":.65,"wind":0.0,"wind_time":0.0,"reach":0.0,
		"intent":0,"target":p,"facing":false,"swing":0.0})

func burst(p,c,n):
	for i in n:
		var vel=Vector2(randf_range(-72,72),randf_range(-100,-16))
		particles.append([p+Vector2(0,-13),vel,randf_range(.19,.62),c])

func attack(big):
	if swing_cd>0 or shield>0:return
	heavy=big
	swing=.5 if big else .28
	swing_cd=.77 if big else .395
	strike_done=false
	sfx.play("cleave" if big else "slash")
	var nearest=1.72
	for e in enemies:
		var d=planar(e.p-hero).length()
		if d<nearest and (area!="maze" or maze().clear_path(e.p,hero)):
			nearest=d
			face=(e.p-hero).normalized()

func parry():
	if guard_cd>0 or swing>0:return
	shield=PARRY
	guard_cd=.54
	sfx.play("guard")

func strike():
	strike_done=true
	for e in enemies.duplicate():
		var v=planar(e.p-hero)
		if v.length()>(1.32 if heavy else 1.03)+(.34 if e.boss>=0 else 0.0):continue
		if v.length()>.34 and v.normalized().dot(planar(face).normalized())<(-.44 if heavy else .0):continue
		if area=="maze" and not maze().clear_path(e.p,hero):continue
		var dmg=roundi(power()*(2.08 if heavy else 1.0)*(1.45 if e.stun>0 else 1.0))
		e.hp-=dmg
		var at=screen_pos(e.p)
		e.flash=.12
		quake=1.85 if heavy else .78
		burst(at,Color("ffc771"),9 if heavy else 5)
		popups.append([at+Vector2(0,-40),str(dmg),.52,Color("fff1b3")])
		sfx.play("hit")
		if e.hp<=0:kill(e)

func kill(e):
	enemies.erase(e)
	burst(screen_pos(e.p),Color("77ebdb"),16)
	if e.boss>=0:
		st().boss=true
		hazards.clear()
		if e.boss==2:start_fire(e.p)
		else:
			sfx.play("blast")
			quake=5
			flash=.45
			note("The guardian fell. Open the reward chest.",4)
	else:
		st().dead.append(e.id)
		stats.kills+=1
		stats.gold+=randi_range(2,5)
		if e.id%3==0:stats.ore+=1
		if e.id%5==1:stats.potions+=1
		if e.id%6==2:stats.gems+=1
	save_game()

func harm(amount,e=null):
	if shield>0 and e!=null:
		e.stun=1.65
		e.wait=.38
		e.swing=0
		quake=2.6
		sfx.play("parry")
		burst(screen_pos(hero),Color("a9fff1"),19)
		popups.append([screen_pos(e.p)+Vector2(0,-41),"PARRY!",.86,Color("78ffdc")])
		return
	if hurt_cd>0:return
	var hit=maxi(1,amount-defense()) if e!=null else amount
	hp-=hit
	hurt_cd=.65
	red_flash=.47
	quake=3
	sfx.play("hurt")
	burst(screen_pos(hero),Color("f85250"),11)
	if hp<=0:fall("The forest took you." if burn>=0 else "You fell in battle.")

func enemy_tick(e,delta):
	var d=planar(hero-e.p).length()
	e.flash=maxf(0,e.flash-delta)
	e.swing=maxf(0,e.swing-delta)
	if e.stun>0:
		e.stun-=delta
		return
	var boss=e.boss>=0
	if d>4.5 and not boss:return
	e.wait-=delta
	var visible=area!="maze" or maze().clear_path(e.p,hero)
	if e.wind>0:
		e.wind-=delta
		if e.wind<=0:
			e.swing=.2
			e.wait=.88 if not boss else (.45 if e.hp<e.max*.45 else .78)
			sfx.play("cleave")
			if boss:quake=1.9
			if visible and d<=e.reach:harm((4+depth) if boss else 2+depth,e)
			if mode=="" and e.boss>0 and e.intent%2==0 and e.stun<=0:
				# A successful parry also stops the roots or fire from erupting.
				var loc=e.target
				if area=="maze":loc=loc.round()
				hazards.append({"p":loc,"time":1.6,"fire":e.boss==2})
		return
	if boss and depth==4 and d>5.3:return
	if e.wait>0 and d<1.0:return
	var reach=1.44 if boss else .83
	if d<reach and visible and e.wait<=0:
		e.intent+=1
		var slam=boss and e.intent%3==1
		e.wind_time=(1.03 if slam else .67) if boss else [.75,.58,.9,.69,.54][e.kind]
		if boss and e.hp<e.max*.45:e.wind_time*=.81
		e.wind=e.wind_time
		e.reach=(2.6 if slam else 1.82) if boss else 1.09
		e.target=hero
		return
	if d>(1.05 if boss else .75):
		var target=hero
		if not visible:
			var loc=Vector2i(e.p.round())
			if loc not in path_cache:return
			var best=path_cache[loc]
			target=Vector2(loc)
			for u in Maze.DIRS:
				if path_cache.get(loc+u,999)<best:
					target=Vector2(loc+u)
					best=path_cache[loc+u]
			var delta_pos=target-Vector2(loc)
			if absf((e.p-Vector2(loc)).cross(delta_pos))>.24:target=Vector2(loc)
		var v=target-e.p
		var dir=v.normalized() if area=="maze" else direction(Vector2(v.x,v.y*2))
		var speed=(1.35 if boss else [1.11,1.62,.95,1.27,1.58][e.kind])
		var next=step_pos(e.p,dir,minf(planar(v).length(),delta*speed))
		for other in enemies:
			if other.id==e.id:continue
			if planar(next-other.p).length()<minf(.59,planar(e.p-other.p).length()):return
		e.p=next
		e.facing=screen_delta(hero-e.p).x<0

func prepare_fire(origin):
	st().origin=origin
	maze().forest_distance=maze().distances(origin)
	escape_path=maze().distances(maze().end)

func start_fire(at=Vector2.ZERO):
	burn=0.0
	prepare_fire(Vector2i(at.round()))
	flash=1.0
	quake=10
	sfx.play("blast")
	for j in 12:
		burst(screen_pos(at+Vector2(randf_range(-1,1),randf_range(-1,1))),Color("ff8a28"),20)
	enemies.clear()
	note("The woods are burning! Reach the north gate!",5.0)
	save_game()

func fire_radius():
	if burn<0:return -100
	return (burn/BURN_TIME)*(maze().forest_distance[maze().end]+2)-1.0

func update_world(delta):
	age+=delta
	if area in ["maze","arena"] and not st().done:
		st().elapsed=st().get("elapsed",0.0)+delta
	quake=maxf(0,quake-12*delta)
	flash=maxf(0,flash-delta)
	guard_cd=maxf(0,guard_cd-delta)
	shield=maxf(0,shield-delta)
	hurt_cd=maxf(0,hurt_cd-delta)
	red_flash=maxf(0,red_flash-delta)
	swing_cd=maxf(0,swing_cd-delta)
	if swing>0:
		swing=maxf(0,swing-delta)
		if not strike_done and swing<(.22 if heavy else .21):strike()
	move_player(delta)
	if mode!="":return
	if area=="maze":
		var cell=Vector2i(hero.round())
		if path_origin!=cell:
			path_cache=maze().distances(cell,10)
			path_origin=cell
		if burn>=0:
			burn+=delta
			if burn>=BURN_TIME:
				fall("The last path burned away.")
				return
			if maze().forest_distance[cell]<=fire_radius():harm(2)
			if mode=="dead":return
	for e in enemies:
		enemy_tick(e,delta)
		if mode=="dead":return
	for hazard in hazards.duplicate():
		hazard.time-=delta
		if hazard.time<.72 and planar(hazard.p-hero).length()<.78:
			harm(2)
			if mode=="dead":return
		if hazard.time<=0:hazards.erase(hazard)
	for z in particles:
		z[0]+=z[1]*delta
		z[1].y+=185*delta
		z[2]-=delta
	while particles.size()>430:particles.pop_front()
	particles=particles.filter(func(z):return z[2]>0)
	for z in popups:
		z[0].y-=delta*18
		z[2]-=delta
	popups=popups.filter(func(z):return z[2]>0)
	for pack in packs():
		pack.left-=delta
		if pack.left<=0:remove_pack(pack,false)
	if age-saved_at>10:save_game()

func fall(reason):
	fail_reason=reason
	# The arena threshold is accessible on the new attempt even before reactivating its wards.
	var p=maze().end if area=="arena" else Vector2i(hero.round())
	var dist=maze().distances(maze().start)[p]
	var loot={}
	for k in ["gold","ore","gems","potions"]:
		loot[k]=stats[k]
		stats[k]=0
	if not fallen.is_empty():stats.packs.append(fallen)
	fallen={"pos":p,"level":depth,"loot":loot,"left":ceil(90+dist*1.35)}
	var state=st()
	var seed_used=state.seed
	var done=state.done
	var reward=state.reward
	stages[depth]={"seed":seed_used,"visited":true,"last":null,"lights":[],"wards":[],"dead":[],"chests":[],
		"boss":false,"done":done,"reward":reward}
	layouts[depth]=null
	ensure_floor(depth)
	hp=max_hp()
	enter("maze",depth,Vector2(maze().start))
	set_mode("dead")

func packs():
	if fallen.is_empty():return stats.packs
	return [fallen]+stats.packs

func update_pack_path():
	bag_path={}
	for pack in packs():
		if pack.level==depth:
			bag_path=maze().distances(pack.pos)
			break

func remove_pack(pack,recovered):
	if recovered:
		for key in pack.loot:stats[key]+=pack.loot[key]
		sfx.play("loot")
		note("Pack recovered.")
	else:note("The dungeon claimed a lost pack.")
	if pack==fallen:
		fallen=stats.packs.pop_back() if stats.packs.size() else {}
	else:stats.packs.erase(pack)
	update_pack_path()
	save_game()

func meet(who):
	var q=stats.quests
	var lines=[]
	if q[who]==2:
		lines=[["Your lantern shines brighter with each step.","The road to the sky is yours.","You brought Linn home. We'll remember.","The stars look different from here.","The cistern sings again.","The wind carries smoke. Be swift."][who]]
	elif who==0:
		if q[0]==0:
			q[0]=1
			lines=["Beyond the south maze waits the Iron Warden. Wake three crystal wards, then enter the red gate at the far end.",
				"Every third swing is a great slam. Tap SPACE as the attack ring turns teal, then use K while he is stunned.",
				"Bring me 3 amber shards from chests and beasts. I can mend your heart and give you another."]
		elif stats.gems>=3:
			stats.gems-=3
			q[0]=2
			stats.life+=1
			hp=max_hp()
			lines=["The amber still remembers the sun. Take its warmth with you.   +1 heart and full health."]
			sfx.play("ward")
		else:lines=["Bring me 3 amber shards. For the Warden, parry as the ring turns teal. A heavy cut hits hard while he is stunned."]
	elif who==1:
		if q[1]==0:
			q[1]=1
			lines=["Our patrol scattered in the dark. Clear eight monsters for me and I'll leave iron mail in the armory.",
				"Your lantern is short of reach. Mount a wall torch with T to add paths to your map. M opens it, even in the dark."]
		elif stats.kills>=8:
			q[1]=2
			stats.plates[1]=maxi(0,stats.plates[1])
			stats.ore+=4
			lines=["Eight fewer shadows. Your iron mail and four pieces of ore are ready. Equip the mail in the armory."]
			sfx.play("loot")
		else:lines=["You've slain %d of 8 monsters. Come back for your iron mail."%stats.kills]
	elif who==2:
		if q[2]==0:
			q[2]=1
			lines=["Wait! My sister Linn went into the dungeon. Her last letter smelled of moss. She wears a blue cloak.",
				"If you find her, guide her home. I'll give you our father's Sunsteel sabre.",
				"The next door opens into the Underkeep. Follow the three ward marks on your map to unseal the far gate."]
		elif q[3]==2:
			q[2]=2
			stats.blades[2]=maxi(0,stats.blades[2])
			stats.gold+=65
			lines=["Linn made it! As promised, the Sunsteel sabre is yours. I sent it to the armory with 65 gold."]
			sfx.play("ward")
		else:lines=["Please find Linn. Try the mossy vaults nearer the surface."]
	elif who==3:
		q[3]=2
		q[2]=1
		lines=["Corin sent you? I thought the roots had sealed the passage forever. I can follow your torchlight back.",
			"See Corin in the passage below the hall. He'll have something for you."]
	elif who==4:
		if q[4]==0:
			q[4]=1
			lines=["These halls once held a river. Light eight new torches here to show the ferrymen the old banks. I'll trade you my axe."]
		elif stages[1].lights.size()>=8:
			q[4]=2
			stats.blades[1]=maxi(0,stats.blades[1])
			stats.ore+=3
			lines=["I can hear their oars! The cave axe and 3 ore are yours. Visit the armory to change weapons."]
		else:lines=["You've placed %d of 8 torches in the Drowned Halls."%stages[1].lights.size()]
	elif who==5:
		if q[5]==0:
			q[5]=1
			lines=["The woods above us hide a fire spirit. Give me 5 ore and I'll make a coat of Dawnplate before you face it."]
		elif stats.ore>=5:
			stats.ore-=5
			stats.plates[2]=maxi(0,stats.plates[2])
			q[5]=2
			lines=["Your Dawnplate is at the armory. Remember the north gate. When the fire spirit falls, run toward the sky."]
		else:lines=["Five ore will be enough for the Dawnplate."]
	talk(PEOPLE[who],lines,who)
	save_game()

func nearest():
	var choices=[]
	match area:
		"hall":
			choices=[[NORTH,"Ascend" if stats.north or stats.key else "Locked gate",-1],
				[SOUTH,"South passage",-1],[SHOP,"Shop",-1],[ARMORY,"Armory",-1]]
			for a in 2:choices.append([HALL_PEOPLE[a],"Speak to "+PEOPLE[a],a])
		"passage":
			choices=[[Vector2(320,87),"Return to hall",-1],[Vector2(320,285),"Enter the maze",-1],[BROTHER,"Speak to Corin",2]]
		"arena":
			if st().boss and not st().reward:choices.append([CENTER,"Open reward chest",-1])
			choices.append([SOUTH,"Leave arena",-1])
		"maze":
			var m=maze()
			for pack in packs():
				if depth==pack.level and hero.distance_to(Vector2(pack.pos))<1.1 and m.clear_path(hero,Vector2(pack.pos)):
					return [Vector2(pack.pos),"Recover pack",pack]
			for k in m.people:
				if stats.quests[k]!=2:choices.append([Vector2(m.people[k]),"Speak to "+PEOPLE[k],k])
			for i in m.loot.size():
				if i not in st().chests:choices.append([Vector2(m.loot[i]),"Open chest",i])
			for i in m.seals.size():
				if i not in st().wards:choices.append([Vector2(m.seals[i]),"Light ward",i])
			if burn<0:choices.append([Vector2(m.start),"Return to passage" if depth==0 else "Return to hall",-1])
			var title="Guardian gate" if depth in [0,2] else "Ascend"
			if depth==4:title="Escape the woods"
			if depth in [0,2] and st().reward:title="Return to hall" if depth==0 else "Ascend"
			choices.append([Vector2(m.end),title,-1])
	var best=1.02 if area=="maze" else .86
	var target=[]
	for o in choices:
		var d=planar(hero-o[0]).length()
		if d<best and (area!="maze" or maze().clear_path(hero,o[0])):
			target=o
			best=d
	return target

func interact():
	var o=nearest()
	if o.is_empty():
		note("Move closer to a door, chest or traveler.",1.65)
		return
	var id=o[2]
	var action=o[1]
	if action.begins_with("Speak"):
		meet(id)
		return
	sfx.play("wood")
	match action:
		"Locked gate":
			talk("North gate",["A heavy chain binds the door. The key lies with the Iron Warden beyond the southern maze."])
		"Shop","Armory":set_mode(action.to_lower())
		"South passage":enter("passage",0,Vector2(320,111))
		"Return to passage":enter("passage",0,Vector2(320,253))
		"Return to hall":travel(0,true)
		"Enter the maze":enter("maze",0,Vector2(maze().start))
		"Recover pack":remove_pack(id,true)
		"Light ward":
			st().wards.append(id)
			var p=maze().seals[id]
			maze().light(p)
			maze().last=p
			st().last=p
			sfx.play("ward")
			burst(screen_pos(Vector2(p)),Color("5affd5"),30)
			note("The far gate is open!" if st().wards.size()==3 else "Ward awakened    %d / 3"%st().wards.size())
		"Open chest":
			st().chests.append(id)
			stats.chests+=1
			var coins=randi_range(9,21)
			var ore=randi_range(1,3)
			stats.gold+=coins
			stats.ore+=ore
			stats.potions+=1
			stats.gems+=1
			sfx.play("loot")
			burst(screen_pos(o[0]),Color("ffc252"),18)
			note("+%d gold    +%d ore    +1 tonic    +1 amber"%[coins,ore])
		"Guardian gate","Ascend":
			if area=="hall":
				stats.north=true
				stats.key=false
				travel(1)
			elif st().wards.size()<3:
				note("Light all three wards.    %d / 3 active"%st().wards.size())
			elif action=="Guardian gate":enter("arena",depth,Vector2(320,232))
			else:
				st().done=true
				hp=max_hp()
				travel(depth+1)
		"Leave arena":enter("maze",depth,Vector2(maze().end))
		"Open reward chest":
			st().reward=true
			st().done=true
			stats.gold+=60
			stats.ore+=5
			hp=max_hp()
			if depth==0:
				stats.key=true
				travel(0,true)
				talk("The Warden's key",["A brass key rests on 60 gold and 5 ore. It fits the locked door on the north side of the hall."])
			else:
				travel(3)
				talk("The roots part",["Beyond the Briar King, warm air rises from broken stone. You found 60 gold, 5 ore and a path into the ruins."])
		"Escape the woods":
			if burn<0:note("Cinderheart holds this gate. Seek the central clearing.")
			else:
				stats.won=true
				save_game()
				set_mode("win")
	save_game()
