extends SceneTree
## Exercise the two mixes and scene changes independently of combat timing.
const Game=preload("res://scripts/main.gd")
var game
var mixer
var checks=0

func _init():
	call_deferred("run")

func check(condition,what):
	checks+=1
	if not condition:
		printerr("FAIL: ",what)
		quit(1)
		assert(condition,what)

func tick_score():
	mixer.update_music(game.score_id(),false,1.,game.mode=="listen")

func run():
	if "--debug" not in OS.get_cmdline_user_args():
		quit(1)
		return
	game=Game.new()
	root.add_child(game)
	game.set_process(false)
	mixer=game.sfx
	mixer.muted=true
	game.debug_seed=702195
	check(mixer.full,"start in full stereo")
	mixer.full=false
	game.navigate(KEY_M)
	check(game.mode=="listen","sound test shortcut")
	for id in 14:
		game.open_sound_test(id)
		tick_score()
		check(mixer.active_key==id,"select retro cue")
		var old=mixer.players[id]
		check(old.stream.loop and old.playing and old.stream.get_length()>60.,"long, looping retro theme")
		old.seek(12.)
		await create_timer(.055).timeout
		var elapsed=mixer.position()
		check(elapsed>11.6,"audition an excerpt")
		game.navigate(KEY_RIGHT)
		tick_score()
		check(mixer.active_key==id+14 and mixer.players.size()==1,"toggle Full mix")
		var player=mixer.players[id+14]
		check(player.stream.loop and player.playing,"full loop active")
		check(absf(player.stream.get_length()-old.stream.get_length())<.01,"mixes are time aligned")
		await create_timer(.055).timeout
		check(absf(mixer.position()-elapsed)<.25,"match playhead to within .25s")
		game.navigate(KEY_LEFT)
		tick_score()
		check(mixer.active_key==id,"return to retro")
	game.navigate(KEY_ESCAPE)
	for full in [false,true]:
		mixer.full=full
		var shift=14 if full else 0
		for i in 5:
			game.seed_debug(i)
			tick_score()
			check(mixer.active_key==i+shift,"explore without early battle music")
			game.seed_debug(i,"secret")
			tick_score()
			check(mixer.active_key==i+8+shift,"individual hidden keeper theme")
			game.kill(game.enemies[0])
			tick_score()
			check(mixer.active_key==i+shift,"return to exploration after keeper dies")
		for i in [0,2,4]:
			game.seed_debug(i,"boss")
			tick_score()
			check(mixer.active_key==5+i/2+shift,"individual main boss theme")
			var boss=game.enemies.filter(func(e):return e.boss>=0)[0]
			game.kill(boss)
			if i!=4:
				tick_score()
				check(mixer.active_key==i+shift,"return to exploration after guardian dies")
		check(mixer.active_key==13+shift,"explosion starts chase without waiting for a frame")
		check(mixer.players[mixer.active_key].stream.get_length()>game.BURN_TIME,"whole escape covered")
		game.open_map()
		tick_score()
		check(mixer.active_key==13+shift,"map preserves escape music")
		game.fall("Test")
		tick_score()
		check(mixer.active_key==4+shift,"fire music stops on death")
		game.seed_debug(4,"fire")
		game.set_mode("win")
		tick_score()
		check(mixer.active_key==4+shift,"fire music stops at dawn")
	mixer.music_level=0
	tick_score()
	check(mixer.players.is_empty(),"mute fades and stops all music")
	game.queue_free()
	await create_timer(.2).timeout
	print("PASS: ",checks," music checks")
	quit()
