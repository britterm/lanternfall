extends SceneTree
# Force the renderer through every screen, including fire, death and sunrise.
const Game=preload("res://scripts/main.gd")
var game
func _init():
	call_deferred("smoke")

func frame():
	game.queue_redraw()
	game.overlay.queue_redraw()
	await process_frame
	await process_frame

func smoke():
	if "--debug" not in OS.get_cmdline_user_args():
		printerr("Append -- --debug to keep this test separate from player saves.")
		quit(1)
		return
	game=Game.new()
	root.add_child(game)
	game.sfx.muted=true
	game.debug_seed=10953
	for screen in ["","debug","shop","armory","pause","controls","journal","confirm"]:
		game.set_mode(screen)
		await frame()
	for i in 11:
		game.set_mode("debug")
		game.selected=i
		await frame()
	for place in ["shop","armory"]:
		game.seed_debug(4,place)
		for i in 3:
			game.browse(i)
			for j in game.goods().size():
				game.selected=j
				await frame()
	for place in ["key","wall","ante","tribute"]:
		game.seed_debug(1,place)
		await frame()
	game.seed_debug(0,"hammer")
	for i in game.Gear.WEAPONS.size():
		game.stats.weapon=i
		game.swing_cd=0
		game.attack(true)
		game.swing=.22
		await frame()
	game.seed_debug(0,"range")
	game.Beasts.prepare(game,game.enemies[0])
	game.dodge()
	await frame()
	game.enter("passage",0,game.BROTHER)
	game.meet(2)
	await frame()
	for level in 5:
		game.seed_debug(level)
		await frame()
		var m=game.maze()
		for i in m.people:
			game.hero=Vector2(m.people[i])
			await frame()
		for cell in [m.end,m.loot[2],m.mobs[1]]:
			game.hero=Vector2(cell)
			await frame()
		game.meet(m.guide+1)
		game.open_map()
		await frame()
		game.choose_quest(m.guide+1)
		game.zoom_by(2)
		await frame()
		game.zoom_by(-2)
		game.set_mode("")
		game.fall("Test")
		await frame()
		game.confirm_item()
		game.hero=Vector2(game.fallen.pos)
		await frame()
		game.seed_debug(level,"relic")
		await frame()
		game.seed_debug(level,"secret")
		game.Beasts.prepare(game,game.enemies[0])
		game.attack(true)
		game.swing=.28
		await frame()
		var player=game.sfx.players[game.sfx.active_key]
		assert(game.sfx.current==8+level and player.playing and player.stream.loop)
		if level in [0,2,4]:
			game.seed_debug(level,"boss")
			await frame()
			assert(game.sfx.current==5+level/2)
			game.hazards.append({"p":game.hero,"time":.6,"fire":level==4})
			await frame()
	game.seed_debug(4,"fire")
	assert(game.sfx.current==13)
	game.burn=65
	await frame()
	game.set_mode("win")
	await frame()
	game.sfx.music_level=0
	game.sfx.update_music(4,true,1.)
	assert(game.sfx.players.is_empty())
	game.queue_free()
	await create_timer(.15).timeout
	print("UI and soundtrack smoke pass complete")
	quit()
