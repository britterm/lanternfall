extends SceneTree
## Exercise the actual draw code on both sides of every contact frame.
## Use --fixed-fps 60 to render consecutive poses without waiting in real time.
const Game=preload("res://scripts/main.gd")
const DIRECTIONS=[Vector2(1.,.03),Vector2(-1.,-.3),Vector2.DOWN,Vector2.UP]
var game
var poses=0

func _init():
	call_deferred("smoke")

func frame():
	game.age+=.05
	game.queue_redraw()
	game.overlay.queue_redraw()
	await process_frame
	poses+=1

func monster_poses():
	var foes=game.Beasts.FOES.size()
	var count=foes+game.Beasts.DECKS.size()
	for i in count:
		var boss=maxi(-1,i-foes)
		var moves=game.Beasts.DECKS[boss] if boss>=0 else [game.Beasts.FOES[i][4]]
		for move in moves:
			for axis in DIRECTIONS:
				var e=game.Beasts.unit(Vector2(320.,188.),1,0,boss)
				if boss<0:e.kind=i
				e.planned=move
				e.facing=axis.x<0
				game.enemies=[e]
				game.hero=e.p+game.from_plane(axis)
				game.Beasts.prepare(game,e)
				assert(move==e.move)
				for tick in [-1.,-.7,-.23,-.15,-.08,-.04,-.02,0.,.03,.08,.13,.17,.23,.25,.31,.39,.50]:
					e.wind=maxf(0.,-tick)*e.wind_time
					if tick==0. and move in game.Beasts.SHOTS:
						game.Beasts.volley(game,e)
						assert(game.shots.size()==e.rays.size())
					if tick>=0.:
						e.swing=maxf(0.,.26-tick)
						if move in game.Beasts.CHARGES:e.charge=maxf(0.,.4-tick)
					await frame()
				game.shots.clear()
	await frame()
	assert(game.actors.cache.size()==count)
	game.enemies.clear()

func hero_poses():
	game.hero=Vector2(320,191)
	for id in game.Gear.WEAPONS.size():
		game.stats.weapon=id
		game.stats.armor=id%game.Gear.EFFECT.size()
		for axis in DIRECTIONS:
			game.face=game.from_plane(axis)
			for heavy in [false,true]:
				game.heavy=heavy
				var hit=.22 if heavy else .21
				for tick in ([.48,.34,.25,.22,.17,.1,.047] if heavy else [.27,.245,.229,.21,.17,.11,.048]):
					game.swing=tick
					game.strike_done=tick<=hit
					game.hammer_impact=game.maul_point()
					if game.strike_done:
						game.contacts=[[game.hammer_impact,axis.normalized(),Color(game.Gear.EDGES[id]),hit-tick,1.14 if heavy else .82,17]]
					await frame()
					game.contacts.clear()

func smoke():
	if "--debug" not in OS.get_cmdline_user_args():
		printerr("Append -- --debug to isolate the test from saved games.")
		quit(1)
		return
	game=Game.new()
	root.add_child(game)
	game.sfx.muted=true
	game.debug_seed=10953
	game.seed_debug(0,"boss")
	game.set_process(false)
	await monster_poses()
	await hero_poses()
	await process_frame
	game.queue_free()
	await create_timer(.15).timeout
	print("Animation smoke pass complete, %d frames" % poses)
	quit()
