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
	e.wind=.215
	g.parry()
	tick(.24)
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
	var map_seed=g.st().seed
	g.fall("Test")
	verify(g.mode=="dead" and g.stats.gold==0 and g.stats.potions==0 and g.stats.ore==0,"drop belongings")
	verify(g.depth==1 and g.hero==Vector2(lab.start) and g.st().lights.is_empty() and g.st().wards.is_empty(),"floor restart")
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
		g.place_light()
		verify(m.torches.get(pair[0])==pair[1] and cell in m.revealed,"mount on a wall and reveal the map")
		g.place_light()
		verify(m.torches.size()==count+1 and g.st().lights.size()==1,"do not stack fixtures")
		g.layouts[0]=null
		g.ensure_floor(0)
		verify(g.maze().torches==m.torches and g.maze().can_stand(Vector2(g.maze().last)),"wall mounts persist, travel targets stay on walkable tiles")
		break
	verify(g.st().lights.size()==1,"a reachable support was found")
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
	g.exchange(0)
	verify(g.stats.potions==4 and g.stats.gold==12,"purchase")
	g.exchange(6)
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
				g.exchange(6)
				verify(g.power()==5,"forge upgrade")
				g.set_mode("")
				use(g.NORTH)
				verify(g.stats.north and g.depth==1 and not g.stats.key,"north gate opens next floor")
				g.open_map()
				g.navigate(KEY_DOWN)
				g.navigate(KEY_ENTER)
				verify(g.depth==0 and g.hero==Vector2(m.last),"travel back to latest torch")
				g.open_map()
				g.navigate(KEY_UP)
				g.navigate(KEY_ENTER)
				verify(g.depth==1 and g.stats.top==1,"travel to discovered floor")
		if i==2:
			g.travel(0,true)
			use(g.SOUTH)
			use(g.BROTHER)
			close_dialog()
			g.travel(0,true)
			use(g.ARMORY)
			g.exchange(2)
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
		var rows=g.QuestBook.active(g)
		verify(rows.size()==2 and rows[0].goal==m.secret and rows[1].goal==m.loot[-1],"map coordinates")
		g.navigate(KEY_LEFT)
		verify(g.tracked==-1,"hide all quest markers")
		g.navigate(KEY_M)
		use(m.loot[-1])
		verify(g.stats.quests[key+4]==2,"recover treasure")
		use(m.people[key+2])
		close_dialog()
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
		verify(level in g.stats.relics and g.stats.quests[key+1]==2 and not g.st().boss,"bound relic independent from main boss")
		use(g.SOUTH)
		verify(g.area=="maze" and g.hero==Vector2(m.secret),"return through rune")
		g.fall("Test relic")
		verify(level in g.stats.relics,"relic persists after death")
	print("All field quests and secret rooms verified")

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
	if failed:
		quit(1)
		return
	g.sfx.music_level=0
	g.sfx.update_music(0,false,1.)
	g.queue_free()
	await create_timer(.35).timeout
	print("PASS: ",checks," adventure assertions")
	quit()
