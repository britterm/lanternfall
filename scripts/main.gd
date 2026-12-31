extends "res://scripts/interface.gd"

func _ready():
	add_child(sfx)
	setup_art(draw_ui)
	var options={}
	var args=OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("for(const ev of ['contextmenu','auxclick','mousedown']) document.querySelector('canvas').addEventListener(ev,e=>{if(e.button===1||e.button===2)e.preventDefault()})",true)
		var query=JavaScriptBridge.eval("window.location.search.slice(1)",true)
		if query is String:args=query.split("&",false)
	for arg in args:
		var pair=arg.trim_prefix("--").split("=",true,1)
		options[pair[0]]=pair[1].uri_decode().to_lower() if pair.size()>1 else "1"
	debug=options.get("debug","0") not in ["0","false","off"]
	if debug:
		debug_seed=clampi(int(options.get("seed","0")),0,99999999)
		var key_name=options.get("level","")
		var levels={"1":0,"2":1,"3":2,"4":3,"5":4,"b4":0,"b3":1,"b2":2,"b1":3,"woods":4,"forest":4}
		if levels.has(key_name):
			seed_debug(levels[key_name],options.get("at",""))
		else:
			seed_debug(0,"hall")
			if key_name!="hall":set_mode("debug")
		sfx.full=options.get("mix","full")!="retro"
		if "listen" in options:open_sound_test(clampi(int(options.listen)-1,0,Sound.ESCAPE))
	elif not load_game():new_run()
	elif stats.won:set_mode("win")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if debug and event.keycode==KEY_F1:
			set_mode("debug" if mode!="debug" else "")
		else:navigate(event.keycode)
	elif event is InputEventMouseButton or event is InputEventMouseMotion:mouse_input(event)

func score_id():
	if mode=="listen":return preview
	if mode=="win" or stats.won:return depth
	if burn>=0:return Sound.ESCAPE
	for foe in enemies:
		if foe.boss<0:continue
		if foe.boss==2:
			# Stay in battle through short retreats near the edge of the clearing.
			var radius=6.7 if sfx.current==Sound.CINDERHEART else 5.3
			if planar(foe.p-hero).length()>radius:continue
		return Sound.FIRST_BOSS+foe.boss
	return depth

func _process(delta):
	delta=minf(delta,.07)
	time+=delta
	sfx.update_music(score_id(),mode not in ["","listen","win"],delta,mode=="listen")
	notice_for-=delta
	if mode=="":
		# Keep attack windows, wall collisions and the fire front stable on slow frames.
		var steps=ceili(delta*60)
		for i in steps:
			if mode=="":update_world(delta/steps)
	queue_redraw()
	overlay.queue_redraw()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not stats.is_empty() and mode=="":
		save_game()
		set_mode("pause")
	if what==NOTIFICATION_WM_CLOSE_REQUEST:save_game()
