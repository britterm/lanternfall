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
		game.open_map()
		await frame()
		game.set_mode("")
		game.fall("Test")
		await frame()
		game.confirm_item()
		game.hero=Vector2(game.fallen.pos)
		await frame()
		if level in [0,2,4]:
			game.seed_debug(level,"boss")
			await frame()
			game.hazards.append({"p":game.hero,"time":.6,"fire":level==4})
			await frame()
	game.seed_debug(4,"fire")
	game.burn=65
	await frame()
	game.set_mode("win")
	await frame()
	print("UI smoke pass complete")
	quit()
