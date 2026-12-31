extends SceneTree
## Simulate actions in the real scene. Debug mode protects the player's normal save.
const Game=preload("res://scripts/main.gd")
var g
var checks=0
var failed=false
func _init():
	call_deferred("play")

func verify(ok,what):
	checks+=1
	if not ok:
		failed=true
		printerr("FAIL: ",what)
		quit(1)
		assert(ok,what)

func tick(seconds):
	for j in ceili(seconds*60):
		if g.mode=="":g.update_world(1.0/60)

func use(p):
	g.hero=Vector2(p)
	g.interact()

func close_dialog():
	while g.mode=="talk":g.confirm_item()

func verify_fight():
	g.seed_debug(0,"boss")
	g.hurt_cd=0.
	var e=g.enemies[0]
	g.hero=e.p+Vector2(50,0)
	e.wind_time=.7
	e.reach=1.8
	e.wind=.16
	g.parry()
	tick(.2)
	verify(g.hp==g.max_hp() and e.stun>1,"in-window parry stuns and prevents damage")
	e.stun=0
	g.guard_cd=0
	e.wind=.285
	g.parry()
	tick(.31)
	verify(g.hp==g.max_hp()-4 and e.stun<=0,"early parry takes full damage")
	g.hurt_cd=0
	g.guard_cd=0
	e.wind=.01
	tick(.03)
	g.parry()
	verify(g.hp==g.max_hp()-8 and e.stun<=0,"late parry takes full damage")
	print("Parry timing, stun and full damage verified")

func fight_boss():
	var boss=g.enemies.filter(func(e):return e.boss>=0)[0]
	g.hero=boss.p+(Vector2(0,1.1) if g.area=="maze" else Vector2(63,0))
	var boss_name=g.BOSSES[boss.boss]
	for i in 9000:
		if boss not in g.enemies:break
		if boss.wind>0 and boss.wind<.10 and boss.move not in g.Beasts.SHOTS:g.parry()
		if boss.charge>0 and g.planar(boss.p-g.hero).length()<1.8:g.parry()
		for shot in g.shots:
			if g.planar(shot.p-g.hero).length()<.34+.115*shot.speed:g.parry()
		if boss.stun>.4:g.attack(true)
		tick(1.0/60)
		if g.mode=="dead":break
	if boss in g.enemies:print(boss_name," HP ",boss.hp," hero ",g.hp," ",g.mode," last ",boss.move)
	verify(boss not in g.enemies and g.mode!="dead","defeat "+boss_name)
	print("Beat ",boss_name," using parries and heavy attacks")

func verify_death():
	g.seed_debug(1)
	var lab=g.maze()
	var stash=lab.loot[5]
	use(stash)
	var gold=g.stats.gold
	var ore=g.stats.ore
	g.place_light()
	var chart=lab.revealed.duplicate()
	var lit=lab.torches.duplicate()
	var map_seed=g.st().seed
	g.fall("Test")
	verify(g.mode=="dead" and g.stats.gold==0 and g.stats.potions==0 and g.stats.ore==0,"drop belongings")
	verify(g.depth==1 and g.hero==Vector2(lab.start) and g.maze().torches==lit and g.maze().revealed==chart and g.st().wards.is_empty(),"floor restart preserves torches and chart")
	verify(g.st().seed==map_seed and lab.tiles==g.maze().tiles,"same layout on retry")
	verify(g.fallen.pos==stash and g.fallen.left>=90,"timed bag marker")
	g.confirm_item()
	use(stash)
	verify(g.stats.gold==gold and g.stats.ore==ore and g.fallen.is_empty(),"bag recovered")
	g.fall("Test again")
	g.confirm_item()
	g.fallen.left=.01
	tick(.1)
	verify(g.fallen.is_empty() and g.stats.gold==0,"bag expires")
	g.stats.gold=13
	g.hero=Vector2(lab.loot[1])
	g.fall("First fall")
	g.confirm_item()
	g.stats.gold=27
	g.hero=Vector2(lab.loot[3])
	g.fall("Second fall")
	g.confirm_item()
	verify(g.packs().size()==2,"independent pack timers")
	use(lab.loot[1])
	verify(g.stats.gold==13 and g.packs().size()==1,"recover earlier bag first")
	use(lab.loot[3])
	verify(g.stats.gold==40 and g.packs().is_empty(),"recover second bag")
	print("Floor restart, recovery and expiration verified")

func verify_save():
	g.seed_debug(2)
	var m=g.maze()
	use(m.seals[0])
	use(m.loot[2])
	g.place_light()
	g.stats.gold=137
	var seed_id=g.stats.seed
	var hero=g.hero
	var before=m.revealed.size()
	g.debug=false
	g.sfx.full=true
	g.save_path="res://output/test.save"
	g.save_game()
	g.sfx.full=false
	g.stats.gold=0
	g.hero=Vector2.ZERO
	g.stages=[]
	g.layouts=[]
	verify(g.load_game(),"load game")
	verify(g.sfx.full,"persist full soundtrack preference")
	g.sfx.full=false
	verify(g.stats.gold==137 and g.hero==hero and g.stats.seed==seed_id,"hero and inventory save")
	verify(g.st().wards==[0] and g.st().chests==[2] and g.maze().revealed.size()==before,"torch map and objectives save")
	g.debug=true
	print("Save and reload verified")

func verify_mounts():
	g.seed_debug(0)
	var m=g.maze()
	for wall in m.torches:
		var p=m.torches[wall]
		verify(wall not in m.tiles and p in m.tiles and wall.distance_squared_to(p)==1,"all pre-lit torches have wall support")
	var count=m.torches.size()
	g.hero=Vector2(m.start)
	g.place_light()
	verify(m.torches.size()==count and g.st().lights.is_empty(),"no mounting on an open floor")
	verify(not m.mount(m.start,m.start+Vector2i.UP),"reject walkable cell as support")
	for cell in m.tiles:
		if cell in m.seen:continue
		var pair=m.find_mount(Vector2(cell),.7)
		if pair.is_empty():continue
		g.hero=Vector2(cell)
		g.face=Vector2(pair[0]-pair[1])
		press_mouse(MOUSE_BUTTON_MIDDLE)
		verify(m.torches.get(pair[0])==pair[1] and cell in m.revealed,"mount on a wall and reveal the map")
		g.place_light()
		verify(m.torches.size()==count+1 and g.st().lights.size()==1,"do not stack fixtures")
		g.layouts[0]=null
		g.ensure_floor(0)
		verify(g.maze().torches==m.torches and g.maze().can_stand(Vector2(g.maze().last)),"wall mounts persist, travel targets stay on walkable tiles")
		break
	verify(g.st().lights.size()==1,"a reachable support was found")
	var chart=g.maze().revealed.duplicate()
	g.fall("Map memory")
	g.confirm_item()
	verify(g.maze().torches==m.torches and chart==g.maze().revealed and g.st().lights.size()==1,"mouse torch and revealed tiles survive death")
	g.layouts[0]=null
	g.ensure_floor(0)
	verify(g.maze().torches==m.torches and chart==g.maze().revealed,"retry torch memory survives regeneration")
	print("Wall-only light placement and map persistence verified")

func verify_story():
	g.new_run(702195)
	verify(g.hero==g.CENTER and g.area=="hall" and g.stats.top==0,"begin in hall")
	use(g.NORTH)
	verify(g.mode=="talk" and g.area=="hall" and not g.stats.north,"gate locked")
	close_dialog()
	for v in g.HALL_PEOPLE:
		use(v)
		close_dialog()
	use(g.SHOP)
	g.transaction()
	verify(g.stats.potions==4 and g.stats.gold==12,"purchase")
	g.selected=6
	g.transaction()
	verify(g.stats.potions==3 and g.stats.gold==18,"sale")
	g.set_mode("")
	use(g.SOUTH)
	verify(g.area=="passage","passage before maze")
	g.hero=g.BROTHER
	tick(.05)
	verify(g.stats.quests[2]==1 and g.mode=="talk","Corin introduction")
	close_dialog()
	use(Vector2(320,285))
	verify(g.area=="maze" and g.depth==0,"first maze")
	var first_layout=g.maze().tiles
	for i in 4:
		var m=g.maze()
		verify(g.depth==i and g.stats.top==i,"discovery of "+str(i))
		verify(m.distances(m.start).size()==m.tiles.size(),"all destinations reachable")
		verify(m.seals.size()==3 and m.mobs.size()>=42,"maze encounters")
		var original=m.revealed.size()
		verify(not m.can_stand(Vector2(500,500)),"walls stop movement")
		use(m.end)
		verify(g.area=="maze" and g.depth==i,"unlit wards block gate")
		for id in m.people:
			use(m.people[id])
			close_dialog()
		for n in 3:
			use(m.loot[n])
			use(m.seals[n])
		verify(g.st().wards.size()==3 and m.revealed.size()>original,"light wards, reveal map")
		use(m.end)
		if i in [0,2]:
			verify(g.area=="arena" and g.nearest().is_empty(),"boss door and no early reward")
			fight_boss()
			use(g.CENTER)
			close_dialog()
			if i==0:
				verify(g.stats.key and g.area=="hall","Warden key delivered")
				use(g.ARMORY)
				g.browse(2)
				g.transaction()
				verify(g.power()==5,"forge upgrade")
				g.set_mode("")
				use(g.NORTH)
				verify(g.stats.north and g.depth==1 and not g.stats.key,"north gate opens next floor")
				g.open_map()
				g.navigate(KEY_DOWN)
				g.navigate(KEY_ENTER)
				verify(g.depth==1 and g.hero==Vector2(g.maze().start),"map selection does not teleport")
				g.portal()
				verify(g.area=="hall","portal to hall")
				use(g.SOUTH)
				verify(g.area=="passage","B4 reached through the original passage")
				use(Vector2(320,87))
				use(g.SHORTCUTS[1])
				verify(g.depth==1 and g.stats.top==1,"new shortcut appears on discovery")
		if i==2:
			g.travel(0,true)
			use(g.SOUTH)
			use(g.BROTHER)
			close_dialog()
			g.travel(0,true)
			use(g.ARMORY)
			for k in g.goods().size():
				if g.goods()[k].id==2:g.selected=k
			g.transaction()
			verify(g.stats.weapon==2 and g.stats.quests[2]==2,"sister rescue and armory exchange")
			g.travel(3)
	verify(g.depth==4,"surface")
	var wood=g.maze()
	fight_boss()
	verify(g.burn>=0 and g.enemies.is_empty(),"ignition")
	verify(g.sfx.current==g.Sound.ESCAPE and g.sfx.active_key==g.Sound.ESCAPE,"start chase score at detonation")
	g.travel(0,true)
	verify(g.depth==4 and g.area=="maze","fire blocks fast travel")
	# Follow a legal path to the exit under the active fire clock.
	var distance=g.escape_path
	var current=Vector2i(g.hero.round())
	var steps=0
	while current!=wood.end and steps<250:
		for dir in wood.DIRS:
			if distance.get(current+dir,10000)<distance[current]:
				current+=dir
				break
		for sub in 26:
			g.hero=g.step_pos(g.hero,(Vector2(current)-g.hero).normalized(),minf(g.hero.distance_to(Vector2(current)),g.SPEED/60))
			tick(1.0/60)
		steps+=1
	verify(g.hero.distance_to(Vector2(wood.end))<.2 and g.mode=="","escape path walkable")
	g.interact()
	verify(g.mode=="win" and g.stats.won,"ending")
	print("Ascent and timed escape verified in ",steps," forest steps")
	g.new_run(1234)
	verify(first_layout!=g.maze().tiles,"new layouts for different seeds")
	g.seed_debug(4,"fire")
	g.burn=g.BURN_TIME-.02
	tick(.1)
	verify(g.mode=="dead" and g.depth==4 and not g.st().boss,"burnout restarts forest")
	print("New run and fire deadline verified")

func verify_encounters():
	for b in g.Beasts.DECKS.size():
		var moves={}
		var last=""
		var repeats=false
		for i in 40:
			var choice=g.Beasts.choose(b,last)
			if choice==last:repeats=true
			moves[choice]=true
			last=choice
		verify(not repeats and moves.size()==g.Beasts.DECKS[b].size() and moves.size()>=3,"varied boss moves")
	for level in 5:
		g.seed_debug(level)
		var m=g.maze()
		var key=m.guide
		var kinds={}
		var ranged=false
		for foe in g.enemies:
			if foe.boss>=0:continue
			kinds[foe.kind]=true
			ranged=ranged or foe.move in g.Beasts.RANGED
			if foe.hp<=roundi(3*1.85*1.24):verify(false,"starter heavy should leave foes alive")
		verify(kinds.size()==4 and ranged,"different enemy types including ranged")
		use(m.people[key])
		close_dialog()
		verify(g.trail.size()>0 and g.trail[0] in m.tiles,"guide lights a real route")
		use(m.people[key+1])
		close_dialog()
		use(m.people[key+4])
		close_dialog()
		g.open_map()
		verify(g.tracked==key+4,"track latest quest")
		g.navigate(KEY_LEFT)
		verify(g.tracked==key+1 and g.map_index==level,"cycle to vault objective")
		press_mouse(MOUSE_BUTTON_WHEEL_UP)
		verify(g.map_zoom==2 and g.map_focus==Vector2(m.secret),"zoom to selected quest")
		press_mouse(MOUSE_BUTTON_WHEEL_DOWN)
		verify(g.map_zoom==1 and g.map_focus==Vector2.ZERO,"restore map overview")
		var rows=g.QuestBook.active(g)
		verify(rows.size()==2 and rows[0].goal==m.secret and rows[1].goal==m.loot[-1],"map coordinates")
		g.navigate(KEY_LEFT)
		verify(g.tracked==-1,"hide all quest markers")
		g.navigate(KEY_M)
		use(m.loot[-1])
		verify(g.stats.quests[key+4]==2,"recover treasure")
		use(m.people[key+2])
		close_dialog()
		verify(g.changing>0,"impostor transformation begins")
		tick(1.47)
		verify(g.changing==0.,"impostor reveal completes")
		verify(not g.visible_npc(key+2) and g.enemies[-1].id==500,"impostor becomes hostile")
		use(m.people[key+3])
		close_dialog()
		verify(g.stats.quests[key+3]==1,"captive asks for help")
		for e in g.enemies.duplicate():
			if e.id in m.guards:g.kill(e)
		use(m.people[key+3])
		close_dialog()
		verify(g.stats.quests[key+3]==2 and not g.visible_npc(key+3),"rescue only after both guards")
		use(m.secret)
		verify(g.area=="vault" and g.enemies[0].boss==level+3,"correct secret keeper")
		fight_boss()
		close_dialog()
		var trophy=g.Gear.TROPHIES[level]
		var bank=g.stats.plates if trophy[0] else g.stats.blades
		verify(bank[trophy[1]]>=trophy[2],"guaranteed rare item from keeper")
		verify(level in g.stats.relics and g.stats.quests[key+1]==2 and not g.st().boss,"bound relic independent from main boss")
		if level==1:
			verify(not g.stats.bone_key,"key drops separately from relic")
			use(g.CENTER)
			close_dialog()
			verify(g.stats.bone_key,"pick up skeleton key")
		use(g.SOUTH)
		verify(g.area=="maze" and g.hero==Vector2(m.secret),"return through rune")
		g.fall("Test relic")
		verify(level in g.stats.relics,"relic persists after death")
	print("All field quests and secret rooms verified")

func verify_loadout():
	g.seed_debug(4,"armory")
	verify(g.goods().size()==14,"weapon collection")
	g.selected=9
	g.transaction()
	verify(g.stats.weapon==9,"equip from scrolled list")
	g.browse(1)
	verify(g.goods().size()==12,"armor collection")
	g.selected=5
	g.transaction()
	verify(g.stats.armor==5 and g.hero_frame(0)=="suit5_0","armor changes the sprite")
	g.browse(2)
	g.selected=9
	g.transaction()
	verify(g.stats.blades[9]==1 and g.stats.ore==9,"upgrade from library")
	g.set_mode("shop")
	for category in [1,2]:
		g.browse(category)
		var worn=g.stats.weapon if category==1 else g.stats.armor
		var rows=g.goods()
		verify(rows.all(func(item):return item.id!=0 and item.id!=worn),"equipped and starter protected")
		var first=rows[0]
		var coins=g.stats.gold
		g.transaction()
		verify(g.stats.gold==coins+first.price and g.goods().size()==rows.size()-1,"sell gear")
	g.seed_debug(0)
	var hits=0
	for id in 60:
		if g.Gear.offer(g,id,true)!="":hits+=1
	verify(hits>=26 and g.stats.blades[4]>=0 and g.stats.blades[11]==-1 and g.stats.blades[7]==-1,"armed drops respect floor pools")
	for i in range(1,5):
		g.seed_debug(i)
		for id in 200:g.Gear.offer(g,id,true)
		for index in g.Gear.ARM_POOLS[i]:verify(g.stats.blades[index]>=0,"floor weapon drops")
		for index in g.Gear.SUIT_POOLS[i]:verify(g.stats.plates[index]>=0,"floor armor drops")
	g.seed_debug(0,"boss")
	var foe=g.enemies[0]
	g.hero=foe.p+Vector2(100,0)
	g.face=Vector2.LEFT
	g.heavy=false
	var life=foe.hp
	g.strike()
	verify(foe.hp==life,"sword cannot reach")
	g.stats.blades[3]=0
	g.stats.weapon=3
	g.strike()
	verify(foe.hp<life and foe.slow>0,"pike reaches and chills")
	for id in [4,5]:
		life=foe.hp
		g.stats.weapon=id
		g.Gear.enchant(g,foe,10)
		for i in 250:g.Gear.affliction(g,foe,1./60)
		verify(life-foe.hp==(6 if id==4 else 10),"fire and venom tick damage")
	g.spawn(foe.p+Vector2(48,0),10)
	g.stats.weapon=6
	var other=g.enemies[-1]
	g.Gear.enchant(g,foe,10)
	verify(other.hp==other.max-5,"chain lightning")
	g.hurt_cd=0
	g.stats.armor=5
	g.stats.plates[5]=0
	g.harm(7,foe,true)
	verify(g.hp==g.max_hp()-3,"projectile resistance")

func verify_actions():
	g.seed_debug(0,"boss")
	g.hurt_cd=0
	g.navigate(KEY_SPACE)
	var p=g.hero
	g.harm(3)
	tick(.35)
	g.harm(3)
	verify(g.hp==g.max_hp() and g.hero!=p and g.roll>0,"roll protects through the final frames")
	tick(.07)
	g.dodge()
	verify(g.roll<=0 and g.roll_cd>0,"roll must recharge")
	g.harm(3)
	verify(g.hp==g.max_hp()-3,"invulnerability expires")
	var foe=g.enemies[0]
	for attack in ["salvo","howl"]:
		foe.planned=attack
		g.Beasts.prepare(g,foe)
		g.Beasts.volley(g,foe)
		verify(foe.rays.size()==(3 if attack=="salvo" else 7) and g.shots.size()==foe.rays.size(),"ray count")
		for i in g.shots.size():verify(g.shots[i].dir==foe.rays[i].dir,"ray matches shot direction")
		g.shots.clear()
	g.seed_debug(0)
	var m=g.maze()
	m.tiles={Vector2i.ZERO:true,Vector2i(1,0):true,Vector2i.ONE:true}
	var glance=Vector2(1.,.93)
	verify(m.clear_path(Vector2.ZERO,glance) and not m.shot_clear(Vector2.ZERO,glance),"projectile width catches a grazing corner")
	verify(m.shot_clear(Vector2.ZERO,Vector2(1.,.35)),"open fire lane remains usable")
	m.tiles={Vector2i.ZERO:true,Vector2i.ONE:true,Vector2i(2,0):true}
	verify(not m.clear_path(Vector2.ZERO,Vector2.ONE),"closed diagonal corner blocks rays")
	verify(m.ray_length(Vector2.ZERO,Vector2(2,0))<.5,"ray stops at wall face")
	foe=g.enemies[0]
	foe.p=Vector2.ZERO
	foe.move="arrow"
	foe.aim=Vector2.RIGHT
	foe.rays=g.Beasts.rays(g,foe)
	g.hero=Vector2(2,0)
	g.hurt_cd=0
	g.Beasts.volley(g,foe)
	g.Beasts.fly(g,.5)
	verify(g.shots.is_empty() and g.hp==g.max_hp(),"projectile cannot skip a wall on a slow frame")
	g.seed_debug(1,"rune")
	var at=g.hero
	g.enemies[0].hp-=4
	var hurt=g.enemies[0].hp
	g.navigate(KEY_P)
	verify(g.area=="hall" and g.hero==g.CENTER,"place portal")
	g.debug=false
	g.save_game()
	verify(g.load_game() and g.nearest()[1].begins_with("Portal"),"portal survives save and load")
	g.debug=true
	g.navigate(KEY_E)
	verify(g.hero==at and g.depth==1 and g.enemies[0].hp==hurt and g.stats.portal.is_empty(),"round trip preserves expedition")
	g.seed_debug(1,"wall")
	g.stats.bone_key=false
	g.hero=Vector2(g.Maze.VEIL)+Vector2.LEFT*1.25
	tick(.02)
	verify(g.area=="ante","walk through illusion")
	use(g.NORTH)
	verify(g.area=="ante" and g.mode=="talk","archive requires key")
	close_dialog()
	g.stats.bone_key=true
	use(g.NORTH)
	verify(g.area=="memorial" and g.stats.archive,"unlock archive")
	use(Vector2(320,157))
	verify(g.mode=="talk" and "Xavier" in g.dialog[0] and "creat" in g.dialog[0],"inspect tapestry")
	close_dialog()
	use(g.SOUTH)
	use(g.SOUTH)
	verify(g.area=="maze" and g.depth==1 and g.maze().can_stand(g.hero),"leave archive safely")
	print("Dodge, volley walls, portal, equipment and archive verified")

func press_mouse(button):
	var click=InputEventMouseButton.new()
	click.button_index=button
	click.pressed=true
	click.position=Vector2(501,180)
	g.mouse_input(click)

func verify_bindings():
	g.set_mode("debug")
	g.navigate(KEY_T)
	verify(g.area=="memorial" and g.depth==1 and g.nearest()[1]=="Inspect tapestry","debug tapestry jump")
	g.seed_debug(0,"hammer")
	press_mouse(MOUSE_BUTTON_LEFT)
	verify(not g.heavy and g.swing>0 and g.screen_delta(g.face).x>0,"mouse slash follows pointer")
	tick(.12)
	verify(g.fractures.size()==1 and g.fractures[0].chips.size()>10,"hammer strikes ground once")
	tick(.23)
	press_mouse(MOUSE_BUTTON_RIGHT)
	verify(g.shield==g.PARRY,"mouse parry")
	g.navigate(KEY_SPACE)
	verify(g.roll==g.ROLL_DURATION and g.shield==0,"Space rolls")
	g.seed_debug(4,"gates")
	for i in range(1,5):
		g.hero=g.SHORTCUTS[i]
		verify(g.nearest()[1]=="Enter "+g.FLOORS[i],"unlocked doorway")
	g.hero=g.SOUTH
	verify(g.nearest()[1]=="South passage","B4 still uses south passage")
	g.seed_debug(3,"dining")
	var m=g.maze()
	var diner=g.enemies.filter(func(e):return e.id in m.diners)[0]
	g.hero=diner.p+Vector2(3,0)
	var spot=diner.p
	g.Beasts.tick(g,diner,.1)
	verify(diner.p==spot and not diner.get("awake",false),"feasting monsters stay until approached")
	g.hero=diner.p
	g.Beasts.tick(g,diner,.1)
	verify(diner.awake and diner.alert>0,"diner notices intruder")
	print("Mouse, roll, map, gates and feast checks passed")

func play():
	if "--debug" not in OS.get_cmdline_user_args():
		printerr("Run tests with -- --debug")
		quit(1)
		return
	g=Game.new()
	root.add_child(g)
	g.set_process(false)
	g.sfx.muted=true
	seed(212)
	g.debug_seed=702195
	verify_fight()
	verify_death()
	verify_save()
	verify_mounts()
	verify_story()
	verify_encounters()
	verify_loadout()
	verify_actions()
	verify_bindings()
	if failed:
		quit(1)
		return
	g.sfx.music_level=0
	g.sfx.update_music(0,false,1.)
	g.queue_free()
	await create_timer(.35).timeout
	print("PASS: ",checks," adventure assertions")
	quit()
