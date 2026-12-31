extends Node2D
const Maze = preload("res://scripts/labyrinth.gd")
const Sound = preload("res://scripts/sound.gd")
const QuestBook=preload("res://scripts/quests.gd")
const Beasts=preload("res://scripts/bestiary.gd")
const FLOORS=["Deep Caverns","Ancient Ruins","The Rootbound","Ancient Castle","Dark Woods"]
const DEPTH=["B4","B3","B2","B1","Sky"]
const PEOPLE=QuestBook.NAMES
const BOSSES=Beasts.NAMES
var tracked=-1
var trail=[]
var trail_time=0.
var shots=[]
var hit_dir=Vector2.ZERO
var camera_shift=Vector2.ZERO
const Gear=preload("res://scripts/gear.gd")
const WEAPONS=Gear.WEAPONS
const ARMORS=Gear.ARMORS
const SHORTCUTS=[Vector2.ZERO,Vector2(157,118),Vector2(233,92),Vector2(407,92),Vector2(483,118)]
var fractures=[]
var changing=0.
var transition=0.
var death_at=0.
var relic_shown=-1
var reveal_from=Vector2.ZERO
var reveal_to=Vector2.ZERO
var attack_cursor=false
var hammer_impact=Vector2.ZERO
var death_site=""
const ROLL_DURATION=.4
var roll=0.
var roll_cd=0.
var roll_dir=Vector2.RIGHT
var parry_flash=0.
var sprint=false
var bolts=[]
var tab=0
var scroll=0
const CENTER=Vector2(320,191)
const SOUTH=Vector2(320,265)
const NORTH=Vector2(320,94)
const HALL_PEOPLE=[Vector2(222,169),Vector2(422,174)]
const SHOP=Vector2(122,191)
const ARMORY=Vector2(518,191)
const BROTHER=Vector2(345,183)
var save_path="user://lanternfall-v1.save"
const BURN_TIME=90.0
const PARRY=.25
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
var contacts=[]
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
	return Gear.DAMAGE[stats.weapon]+stats.blades[stats.weapon]*2+int(0 in stats.relics)

func defense():
	return Gear.DEFENSE[stats.armor]+stats.plates[stats.armor]+int(3 in stats.relics)

func note(msg,seconds=2.6):
	notice=msg
	notice_for=seconds

func set_mode(value):
	mode=value
	if value!="talk":relic_shown=-1
	tab=0
	scroll=0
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
		"blades":[0,-1,-1],"plates":[0,-1,-1],"quests":[],"relics":[],"kills":0,
		"chests":0,"top":0,"north":false,"key":false,"won":false,"packs":[],
		"seed":seed_value if seed_value>0 else randi_range(1,99999999)}
	Gear.expand(stats)
	stats.quests.resize(PEOPLE.size())
	stats.quests.fill(0)
	tracked=-1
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
		for t in 14:
			state.seed=start_seed+t
			lab=Maze.new(i,state.seed)
			if lab.suitable():break
	else:lab=Maze.new(i,state.seed)
	for pair in state.lights:
		if pair is Vector2i:lab.light(pair)
		else:lab.mount(pair[0],pair[1])
	for pair in state.get("memory",[]):lab.mount(pair[0],pair[1])
	for id in state.wards:lab.light(lab.seals[id])
	if state.last!=null:lab.last=state.last
	layouts[i]=lab

func save_game():
	if debug or stats.is_empty() or mode=="dead" or mode=="win":return
	stats.tracked=tracked
	stats.music_level=sfx.music_level
	stats.music_full=sfx.full
	stats.light_audio=sfx.light_audio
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
	Gear.expand(stats)
	tracked=stats.get("tracked",-1)
	if not stats.has("packs"):stats.packs=[]
	stages=data[2]
	fallen=data[3]
	layouts=[null,null,null,null,null]
	hp=data[7]
	age=data[9]
	sfx.muted=data[10]
	sfx.music_level=stats.get("music_level",2)
	sfx.full=stats.get("music_full",true)
	sfx.light_audio=stats.get("light_audio",sfx.light_audio)
	for i in range(stats.top+1):ensure_floor(i)
	enter(data[4],data[5],data[6],false)
	burn=data[8]
	if burn>=0:
		enemies.clear()
		prepare_fire(st().get("origin",Vector2i.ZERO))
	return true

func enter(where,level,pos,write=true):
	transition=.6 if area in ["ante","memorial"] or where in ["ante","memorial"] else 0.
	changing=0.
	fractures.clear()
	area=where
	if area=="maze" and not stats.portal.is_empty() and stats.portal.level==level:stats.portal={}
	depth=level
	stats.top=maxi(stats.top,depth)
	ensure_floor(depth)
	update_pack_path()
	hero=pos
	camera_shift=Vector2.ZERO
	if area=="maze" and not maze().can_stand(hero):hero=Vector2(maze().start)
	face=Vector2(.5,1)
	enemies.clear()
	hazards.clear()
	shots.clear()
	bolts.clear()
	roll=0.
	roll_cd=0.
	parry_flash=0.
	trail.clear()
	particles.clear()
	contacts.clear()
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
			note("Middle click   Mount a wall torch.     M   Map",4.7)
			if depth==4:note("Seek Cinderheart in the central clearing.",4.7)
		for i in m.mobs.size():
			if i not in st().dead:spawn(Vector2(m.mobs[i]),i)
		if st().get("trick",false) and 500 not in st().dead:spawn_impostor()
		if depth==4 and not st().boss:spawn(Vector2.ZERO,-1,2)
		if st().has("suspended"):
			enemies=st().suspended
			st().erase("suspended")
	elif area=="vault" and depth not in stats.relics:
		spawn(Vector2(320,139),-1,3+depth)
		note(QuestBook.VAULTS[depth]+"    /    "+BOSSES[depth+3],2)
	elif area=="arena" and not st().boss:
		spawn(Vector2(320,147),-1,0 if depth==0 else 1)
	if write:save_game()

func portal():
	if area!="maze" or burn>=0:
		note("Portals only open in the maze before the fire.")
		return
	if roll>0:return
	# Only this expedition is suspended. Opening a different floor doorway
	# leaves the original link intact until the player moves or uses it.
	stats.portal={"level":depth,"pos":hero}
	st().suspended=enemies.duplicate(true)
	enter("hall",0,CENTER)
	sfx.play("ward")
	note("Portal open. Press E here to return.",3.)

func shortcut(level):
	ensure_floor(level)
	enter("maze",level,Vector2(layouts[level].start))
	sfx.play("ward")

func travel(level,home=false):
	if burn>=0:return
	if home:
		enter("hall",0,CENTER)
	elif level==0 and not stages[0].visited:
		enter("hall",0,CENTER)
	else:
		ensure_floor(level)
		shortcut(level)
		return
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
	if place=="fallen":
		enter("maze",level,Vector2(m.loot[0]))
		fall("You fell in battle.")
	elif place=="relic":
		enter("vault",level,Vector2(320,232))
		kill(enemies[0])
	elif place=="hammer":
		enter("maze",level,Vector2(m.start))
		stats.blades[11]=2
		stats.weapon=11
	elif place=="range":
		var spot=Vector2(m.start)
		enter("maze",level,spot)
		enemies.clear()
		var ray=Vector2.RIGHT
		for side in Maze.DIRS:
			if m.clear_path(spot,spot+Vector2(side)*2):
				ray=Vector2(side)
				break
		spawn(spot+ray*2,3)
		enemies[0].kind=8
		enemies[0].wait=.4
		stats.blades[3]=0
		stats.weapon=3
	elif place in ["armory","shop","gates"]:
		stats.blades.fill(0)
		stats.plates.fill(0)
		for i in range(level+1):stages[i].visited=true
		stats.armor=7
		stats.weapon=3
		enter("hall",0,CENTER)
		if place!="gates":set_mode(place)
	elif level==1 and place in ["wall","ante","tribute","key"]:
		stats.bone_key=place!="key"
		stats.relics.append(1)
		if place=="wall":enter("maze",1,Vector2(Maze.VEIL)+Vector2.RIGHT)
		elif place=="key":enter("vault",1,Vector2(320,216))
		elif place=="ante":enter("ante",1,Vector2(320,211))
		else:
			stats.archive=true
			enter("memorial",1,Vector2(320,178))
	elif place=="secret":
		stages[level].visited=true
		stats.quests[m.guide+1]=1
		tracked=m.guide+1
		enter("vault",level,Vector2(320,232))
	elif place=="rune":
		stats.quests[m.guide+1]=1
		tracked=m.guide+1
		enter("maze",level,Vector2(m.secret))
	elif place in ["guide","rumor","impostor","rescue","cache"]:
		var id=m.guide+["guide","rumor","impostor","rescue","cache"].find(place)
		var spot=Vector2(m.people[id])
		for d in Maze.DIRS:
			if m.can_stand(spot+Vector2(d)*.83):
				spot+=Vector2(d)*.83
				break
		enter("maze",level,spot)
	elif place in ["throne","dining","library","bridge"]:
		var point=m.bridges.keys()[0] if place=="bridge" else m.rooms.find_key({"throne":"Throne Room","dining":"Dining Hall","library":"Royal Library"}[place])
		if point==null:point=m.start
		var landing=Vector2(point)
		if place=="dining":
			for off in [Vector2(0,4),Vector2(0,-4),Vector2(-4,0),Vector2(4,0)]:
				if m.can_stand(landing+off) and Vector2i(landing+off) not in m.mobs:
					landing+=off
					break
		elif place!="bridge" and m.can_stand(landing+Vector2(1,1)):landing+=Vector2(1,1)
		enter("maze",level,landing)
		m.light(point)
	elif place=="hall":enter("hall",0,CENTER)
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

func from_plane(v,scale=62.225):
	return v if area=="maze" else Vector2(v.x,v.y*.5)*scale

func screen_pos(p):
	if area!="maze":return p
	return Vector2(320,184)+camera_shift.round()+screen_delta(p-hero)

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
	if area in ["ante","memorial"]:
		return dest.clamp(Vector2(266,101) if area=="ante" else Vector2(178,140),Vector2(374,257) if area=="ante" else Vector2(462,257))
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

func move_vector():
	var v=Vector2.ZERO
	v.x=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	v.y=int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	return v

func roll_delay():
	return 1.17 if Gear.EFFECT[stats.armor]=="roll" else 1.8

func dodge():
	if roll_cd>0:return
	roll=ROLL_DURATION
	roll_cd=roll_delay()
	shield=0.
	swing=0.
	var input=move_vector()
	roll_dir=direction(input) if input!=Vector2.ZERO else from_plane(planar(face).normalized(),1.)
	face=roll_dir
	sfx.play("slash")

func move_player(delta):
	var v=move_vector()
	var prev=hero
	sprint=Input.is_key_pressed(KEY_SHIFT) and swing<=0 and shield<=0
	if roll>0:
		hero=step_pos(hero,roll_dir,delta*(3.1+3.7*sin(roll/ROLL_DURATION*PI)))
	elif v!=Vector2.ZERO:
		var dir=direction(v)
		if swing<=0:face=dir
		var speed=SPEED*(.43 if swing>0 else 1.54 if sprint else 1.)*(1.18 if Gear.EFFECT[stats.armor]=="haste" else 1.)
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
	if walking and roll<=0:
		walk_clock+=delta*(14 if sprint else 9)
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
		hp=mini(max_hp(),hp+(8 if 1 in stats.relics else 6)+(2 if Gear.EFFECT[stats.armor]=="mend" else 0))
		stats.potions-=1
		sfx.play("loot")
		burst(screen_pos(hero),Color("73fdd1"),14)
		save_game()

func spawn(p,id,boss=-1):
	enemies.append(Beasts.unit(p,id,depth,boss))

func spawn_impostor():
	var p=Vector2(maze().people[maze().guide+2])
	if hero.distance_to(p)<.72:
		for side in Maze.DIRS:
			if maze().can_stand(p+Vector2(side)) and hero.distance_to(p+Vector2(side))>.8:
				p+=Vector2(side)
				break
	spawn(p,500)
	enemies[-1].wait=.45

func visible_npc(id):
	if stats.quests[id]==2:return false
	if id==maze().guide+2 and st().get("trick",false):return false
	return burn<0

func burst(p,c,n):
	for i in n:
		var vel=Vector2(randf_range(-72,72),randf_range(-100,-16))
		particles.append([p+Vector2(0,-13),vel,randf_range(.19,.62),c])

func attack(big,cursor=null):
	if swing_cd>0 or shield>0 or roll>0:return
	heavy=big
	swing=.5 if big else .28
	swing_cd=(.77 if big else .395)*Gear.delay(stats.weapon)
	strike_done=false
	sfx.play("cleave" if big else "slash")
	attack_cursor=cursor!=null
	if attack_cursor:
		var dir=cursor-screen_pos(hero)+Vector2(0,17)
		if dir.length()>5:face=direction(Vector2(dir.x,dir.y*2))
	var nearest=1.72+Gear.reach(stats.weapon)
	for e in enemies:
		var d=planar(e.p-hero).length()
		if attack_cursor and screen_delta(e.p-hero).normalized().dot(screen_delta(face).normalized())<.82:continue
		if d<nearest and (area!="maze" or maze().clear_path(e.p,hero)):
			nearest=d
			face=(e.p-hero).normalized()

func parry():
	if guard_cd>0 or swing>0 or roll>0:return
	shield=PARRY
	guard_cd=.39 if 2 in stats.relics else .54
	sfx.play("guard")

# Store impact geometry in world space so the cracks stay on the ground when moving.
func smash(pos,color):
	var paths=[]
	for i in 8:
		var at=Vector2.ZERO
		var angle=i*TAU/8+randf_range(-.18,.18)
		var path=[at]
		for j in 4:
			at+=Vector2.from_angle(angle+randf_range(-.62,.62))*randf_range(6.,14.)
			path.append(Vector2(at.x,at.y*.58))
		paths.append(path)
	var chips=[]
	for i in 18:
		chips.append([Vector2.from_angle(randf()*TAU)*randf_range(28.,154.),randf_range(84.,146.),randf_range(1.3,3.6)])
	fractures.append({"at":pos,"color":color,"paths":paths,"chips":chips,"age":0.})
	quake=3.5

func maul_point():
	var offset=planar(face).normalized()*(.98 if heavy else .76)
	if area=="maze":offset=offset.normalized()*maze().ray_length(hero,hero+offset)
	return hero+from_plane(offset)

func strike():
	strike_done=true
	if Gear.STYLE[stats.weapon]=="maul":
		hammer_impact=maul_point()
		smash(hammer_impact,Color(Gear.EDGES[stats.weapon]))
		sfx.play("blast")
	for e in enemies.duplicate():
		if e not in enemies:continue
		var v=planar(e.p-hero)
		if v.length()>(1.32 if heavy else 1.03)+Gear.reach(stats.weapon)+(.34 if e.boss>=0 else 0.0):continue
		if v.length()>.34 and v.normalized().dot(planar(face).normalized())<(.65 if Gear.STYLE[stats.weapon] in ["spear","fork"] else -.44 if heavy else .0):continue
		if area=="maze" and not maze().clear_path(e.p,hero):continue
		var dmg=roundi(power()*(1.85 if heavy else 1.0)*(1.24 if e.stun>0 else 1.0))
		e.hp-=dmg
		var at=screen_pos(e.p)
		e.flash=.22
		e.hit_dir=screen_delta(e.p-hero).normalized()
		quake=1.85 if heavy else .78
		contacts.append([e.p, e.hit_dir, Color(Gear.EDGES[stats.weapon]), 0., 1.14 if heavy else .82, 28 if e.boss>=0 else 17])
		burst(at,Color("ffc771"),9 if heavy else 5)
		popups.append([at+Vector2(0,-40),str(dmg),.52,Color("fff1b3")])
		sfx.play("hit")
		Gear.enchant(self,e,dmg)
		if burn>=0 or mode!="":return
		if e.hp<=0:
			kill(e)
			if burn>=0 or mode!="":return

func kill(e):
	enemies.erase(e)
	burst(screen_pos(e.p),Color("77ebdb"),16)
	shots=shots.filter(func(shot):return shot.source.id!=e.id)
	if e.boss>=3:
		stats.relics.append(depth)
		stats.quests[maze().guide+1]=2
		hazards.clear()
		flash=.55
		quake=5
		sfx.play("ward")
		var title=Gear.trophy(self)
		talk(QuestBook.RELICS[depth],[QuestBook.BOONS[depth]+". This relic stays with you after death."])
		relic_shown=depth
		note(title+" sent to your armory.",6.)
		if depth==1 and not stats.bone_key:dialog.append("A skeleton key fell among the bones. Pick it up in the center of this room.")
	elif e.boss>=0:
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
		if e.id%6==1:stats.potions+=1
		if e.id%6==2:stats.gems+=1
		var drop=Gear.offer(self,e.id,e.kind in [0,3,6,8])
		if drop!="":note(drop,2.4)
	save_game()

func harm(amount,e=null,ranged=false):
	if roll>0:return
	if shield>0 and e!=null:
		e.stun=1.08 if e.boss>=0 else 1.19
		e.wind=0
		e.charge=0
		e.wait=.38
		e.swing=0
		parry_flash=.38
		contacts.append([hero,screen_delta(e.p-hero).normalized(),Color("72ffdf"),0.,1.2,19])
		quake=2.6
		sfx.play("parry")
		burst(screen_pos(hero),Color("a9fff1"),19)
		popups.append([screen_pos(e.p)+Vector2(0,-41),"PARRY!",.86,Color("78ffdc")])
		return
	if hurt_cd>0:return
	var hit=maxi(1,amount-defense()) if e!=null else amount
	var effect=Gear.EFFECT[stats.armor]
	if (ranged and effect=="missile") or (effect=="fire" and (burn>=0 or (e!=null and e.boss==2))):hit=maxi(1,hit/2)
	if effect=="guard" and not ranged and e!=null:hit=maxi(1,hit-1)
	hit_dir=screen_delta(hero-e.p).normalized() if e!=null else Vector2.UP
	hp-=hit
	hurt_cd=.65
	red_flash=.47
	if e!=null:contacts.append([hero,hit_dir,Color("ff674c"),0.,.9,17])
	quake=3
	sfx.play("hurt")
	burst(screen_pos(hero),Color("f85250"),11)
	if hp<=0:fall("The forest took you." if burn>=0 else "You fell in battle.")
	elif effect=="thorns" and not ranged and e!=null and e in enemies:Gear.hit(self,e,3,Color("9be673"))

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
	sfx.update_music(Sound.ESCAPE,false,.025)
	for j in 12:
		burst(screen_pos(at+Vector2(randf_range(-1,1),randf_range(-1,1))),Color("ff8a28"),20)
	enemies.clear()
	shots.clear()
	note("The woods are burning! Reach the north gate!",5.0)
	save_game()

func fire_radius():
	if burn<0:return -100
	return (burn/BURN_TIME)*(maze().forest_distance[maze().end]+2)-1.0

# Keep the firebird's wings and the hero in frame as the fight crosses the clearing.
func follow_keeper(delta):
	var target=Vector2.ZERO
	for foe in enemies:
		if foe.boss!=2:continue
		var v=foe.p-hero
		var relative=screen_delta(v)
		target=Vector2(-.34*relative.x,22.-.54*relative.y).clamp(Vector2(-76,-49),Vector2(76,78))
		target*=1.-smoothstep(4.3,5.7,v.length())
	camera_shift=camera_shift.lerp(target,1.-exp(-delta*6.))

func update_world(delta):
	transition=maxf(0.,transition-delta)
	if changing>0:
		var previous=changing
		changing=maxf(0.,changing-delta)
		if previous>.63 and changing<=.63:
			sfx.play("blast")
			quake=4.
			burst(screen_pos(reveal_to),Color("ed7eff"),31)
		quake=maxf(0.,quake-delta*9)
		return
	age+=delta
	for mark in fractures:mark.age+=delta
	while fractures and fractures[0].age>1.55:fractures.pop_front()
	trail_time-=delta
	roll_cd=maxf(0.,roll_cd-delta)
	parry_flash=maxf(0.,parry_flash-delta)
	for impact in contacts:impact[3]+=delta
	while contacts and contacts[0][3]>=.21:contacts.pop_front()
	for arc in bolts:arc[2]-=delta
	while bolts and bolts[0][2]<=0:bolts.pop_front()
	if area in ["maze","arena","vault"] and not st().done:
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
	roll=maxf(0.,roll-delta)
	if area=="maze" and depth==1 and hero.x< -37.15:
		enter("ante",1,Vector2(320,238))
		return
	if mode!="":return
	if area=="maze":
		if depth==4:follow_keeper(delta)
		var cell=Vector2i(hero.round())
		if path_origin!=cell:
			path_cache=maze().distances(cell,10)
			path_origin=cell
		if burn<0 and stats.quests[maze().guide+3]==0 and hero.distance_to(Vector2(maze().people[maze().guide+3]))<2.95:
			stats.quests[maze().guide+3]=1
			tracked=maze().guide+3
			note(PEOPLE[tracked]+" is trapped! Defeat the guards.",3)
		if burn>=0:
			burn+=delta
			if burn>=BURN_TIME:
				fall("The last path burned away.")
				return
			if maze().forest_distance[cell]<=fire_radius():harm(1 if 4 in stats.relics else 2)
			if mode=="dead":return
	for e in enemies.duplicate():
		if e.dot>0:
			Gear.affliction(self,e,delta)
			if mode!="" or burn>=0:return
			if e.hp<=0:continue
		Beasts.tick(self,e,delta)
		if mode!="":return
	Beasts.fly(self,delta)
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
	death_at=time
	death_site=FLOORS[depth]
	stats.portal={}
	fail_reason=reason
	# The arena threshold is accessible on the new attempt even before reactivating its wards.
	var p=maze().end if area=="arena" else (maze().secret if area=="vault" else Vector2i(hero.round()))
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
	var memory=[]
	for wall in maze().torches:memory.append([wall,maze().torches[wall]])
	stages[depth]={"seed":seed_used,"visited":true,"last":state.last,"lights":state.lights,"memory":memory,"wards":[],"dead":[],"chests":[],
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
	if who>=6:
		QuestBook.converse(self,who)
		return
	var q=stats.quests
	var lines=[]
	if q[who]==2:
		lines=[["Your lantern shines brighter with each step.","The road to the sky is yours.","You brought Linn home. We'll remember.","The stars look different from here.","The cistern sings again.","The wind carries smoke. Be swift."][who]]
	elif who==0:
		if q[0]==0:
			q[0]=1
			lines=["Beyond the south maze waits the Iron Warden. Wake three crystal wards, then enter the red gate at the far end.",
				"He changes his attacks. Parry when a swing turns teal, or when a bolt reaches you. Move out of his charge lane.",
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
				"Your lantern is short of reach. Middle-click to mount a wall torch and chart a path. M opens it, even in the dark."]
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
				"The next door opens into the Deep Caverns. Follow the three ward marks on your map to unseal the far gate."]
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
		else:lines=["You've placed %d of 8 torches in the Ancient Ruins."%stages[1].lights.size()]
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
	if q[who]==1:tracked=who
	if who==3:tracked=2
	talk(PEOPLE[who],lines,who)
	save_game()

func nearest():
	var choices=[]
	match area:
		"hall":
			choices=[[NORTH,"Ascend" if stats.north or stats.key else "Locked gate",-1],
				[SOUTH,"South passage",-1],[SHOP,"Shop",-1],[ARMORY,"Armory",-1]]
			for i in range(1,5):
				if stages[i].visited:choices.append([SHORTCUTS[i],"Enter "+FLOORS[i],i])
			if not stats.portal.is_empty():choices.append([CENTER,"Portal to "+FLOORS[stats.portal.level],-1])
			for a in 2:choices.append([HALL_PEOPLE[a],"Speak to "+PEOPLE[a],a])
		"passage":
			choices=[[Vector2(320,87),"Return to hall",-1],[Vector2(320,285),"Enter the maze",-1],[BROTHER,"Speak to Corin",2]]
		"vault":
			choices=[[SOUTH,"Leave secret room",-1]]
			if depth==1 and 1 in stats.relics and not stats.bone_key:choices.append([CENTER,"Take skeleton key",-1])
		"ante":
			choices=[[SOUTH,"Back to ruins",-1],[NORTH,"Open archive",-1]]
		"memorial":
			choices=[[SOUTH,"Back to antechamber",-1],[Vector2(320,157),"Inspect tapestry",-1]]
		"arena":
			if st().boss and not st().reward:choices.append([CENTER,"Open reward chest",-1])
			choices.append([SOUTH,"Leave arena",-1])
		"maze":
			var m=maze()
			for pack in packs():
				if depth==pack.level and hero.distance_to(Vector2(pack.pos))<1.1 and m.clear_path(hero,Vector2(pack.pos)):
					return [Vector2(pack.pos),"Recover pack",pack]
			for k in m.people:
				if visible_npc(k):choices.append([Vector2(m.people[k]),"Speak to "+PEOPLE[k],k])
			if burn<0 and (depth not in stats.relics or (depth==1 and not stats.bone_key)):choices.append([Vector2(m.secret),"Inspect the rune",-1])
			for i in m.loot.size():
				if i not in st().chests:choices.append([Vector2(m.loot[i]),"Open chest",i])
			for i in m.seals.size():
				if i not in st().wards:choices.append([Vector2(m.seals[i]),"Light ward",i])
			if burn<0:choices.append([Vector2(m.start),"Return to passage" if depth==0 else "Return to hall",-1])
			var title="Guardian gate" if depth in [0,2] else "Ascend"
			if depth==4:title="Escape the woods"
			if depth in [0,2] and st().reward:title="Return to hall" if depth==0 else "Ascend"
			choices.append([Vector2(m.end),title,-1])
	if area=="maze":
		var m=maze()
		for door in m.doorways:
			if burn>=0 and door==m.start:continue
			var at=Vector2(m.doorways[door])
			var edge=at+Vector2(signf(hero.x-at.x)*minf(.51,absf(hero.x-at.x)),signf(hero.y-at.y)*minf(.51,absf(hero.y-at.y)))
			if hero.distance_to(edge)>.63:continue
			for o in choices.duplicate():
				if o[0]==Vector2(door) and o[2]==-1:choices.append([edge,o[1],-1])
	var best=1.02 if area=="maze" else .86
	var target=[]
	for o in choices:
		var d=planar(hero-o[0]).length()
		if d<best and (area!="maze" or maze().clear_path(hero,o[0])):
			target=o
			best=d
	return target

func inscription():
	# The public build embeds only the dedication. A local, ignored overlay
	# is read at inspection time and is never stored in a saved game.
	var dedication="For Xavier, creator of Lanternfall. Every passage, every hidden door and the light that led us home began with you."
	var file="res://output/private/inscription.txt"
	if OS.has_feature("editor") and FileAccess.file_exists(file):
		return "Lanternfall was created by Xavier. "+FileAccess.get_file_as_string(file).strip_edges()
	if OS.has_feature("web"):
		var extra=JavaScriptBridge.eval("window.lanternfallInscription || ''",true)
		if extra is String and not extra.is_empty():return "Lanternfall was created by Xavier. "+extra
	return dedication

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
	if action.begins_with("Enter ") and area=="hall":
		shortcut(id)
		return
	if action.begins_with("Portal to "):
		enter("maze",stats.portal.level,stats.portal.pos)
		sfx.play("ward")
		return
	match action:
		"Take skeleton key":
			stats.bone_key=true
			sfx.play("ward")
			talk("Skeleton key",["A tiny arch is cut into the bow. An inscription reads, 'Walk into stone at the far western rim of the ruins.'"])
		"Back to ruins":enter("maze",1,Vector2(Maze.VEIL)+Vector2.RIGHT)
		"Back to antechamber":enter("ante",1,Vector2(320,127))
		"Open archive":
			if not stats.bone_key:talk("A bone lock",["The lock bears the crest of the Choir of Bones. A skeleton key would fit."])
			else:
				stats.archive=true
				enter("memorial",1,Vector2(320,232))
		"Inspect tapestry":talk("The lantern tapestry",[inscription()])
		"Locked gate":
			talk("North gate",["A heavy chain binds the door. The key lies with the Iron Warden beyond the southern maze."])
		"Shop","Armory":set_mode(action.to_lower())
		"South passage":enter("passage",0,Vector2(320,111))
		"Return to passage":enter("passage",0,Vector2(320,253))
		"Return to hall":travel(0,true)
		"Enter the maze":enter("maze",0,Vector2(maze().start))
		"Recover pack":remove_pack(id,true)
		"Inspect the rune":
			stats.quests[maze().guide+1]=1
			tracked=maze().guide+1
			enter("vault",depth,Vector2(320,232))
		"Leave secret room":enter("maze",depth,Vector2(maze().secret))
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
			var tonic=id%5!=4
			if tonic:stats.potions+=1
			stats.gems+=1
			var cache=id==maze().loot.size()-1
			if cache:
				stats.quests[maze().guide+4]=2
				stats.gold+=40
				stats.ore+=4
			sfx.play("loot")
			burst(screen_pos(o[0]),Color("ffc252"),18)
			var item=Gear.offer(self,id,false,true)
			note(("Cache!   " if cache else "")+"+%d gold   +%d ore   +1 amber"%[coins+(40 if cache else 0),ore+(4 if cache else 0)]+("   +1 tonic" if tonic else "")+("    /    "+item if item else ""))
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
				talk("The roots part",["Beyond the Briar King, warm air rises from broken stone. You found 60 gold, 5 ore and a path into the castle."])
		"Escape the woods":
			if burn<0:note("Cinderheart holds this gate. Seek the central clearing.")
			else:
				stats.won=true
				save_game()
				set_mode("win")
	save_game()
