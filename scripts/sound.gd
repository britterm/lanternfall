extends Node
## Short synthesized Foley. Samples are prepared once, never during a fight.
var library={}
var voices=[]
var muted=false
var light_audio=OS.has_feature("web")
var played={}
var media
var last_volume=-1.
func _ready():
	prepare_music()
	var noise=RandomNumberGenerator.new()
	noise.seed=32
	for k in 8:
		var voice=AudioStreamPlayer.new()
		if OS.has_feature("web"):voice.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE
		add_child(voice)
		voices.append(voice)
	for name_id in ["slash","cleave","guard","parry","hit","hurt","ward","wood","loot","ignite","blast","step","click"]:
		var spec={
			"slash":[.16,410,80,.85],"cleave":[.31,208,40,.84],"guard":[.16,900,700,.3],
			"parry":[.41,1870,1850,.05],"hit":[.13,240,53,.46],"hurt":[.29,163,48,.55],
			"ward":[.59,410,1420,.03],"wood":[.32,121,40,.62],"loot":[.24,1220,1395,.04],
			"ignite":[.44,75,215,.91],"blast":[1.48,82,29,.74],"step":[.065,88,56,.7],
			"click":[.045,570,390,.4]
		}[name_id]
		var audio=AudioStreamWAV.new()
		audio.format=AudioStreamWAV.FORMAT_16_BITS
		audio.mix_rate=22050
		var n=int(22050*spec[0])
		var buf=PackedByteArray()
		buf.resize(n*2)
		var phase=0.0
		var fuzz=0.0
		for j in n:
			var t=float(j)/n
			phase+=TAU*lerpf(spec[1],spec[2],t)/22050.0
			fuzz=lerpf(fuzz,noise.randf_range(-1,1),.11 if name_id in ["blast","wood"] else .44)
			var wave=lerpf(sin(phase)+.28*sin(phase*2.58),fuzz*1.72,spec[3])
			var scale=13000 if name_id=="blast" else 1600 if name_id=="step" else 6400
			buf.encode_s16(j*2,int(wave*scale*minf(j/96.0,1.0)*pow(1-t,2)))
		audio.data=buf
		library[name_id]=audio

func play(key):
	if muted or key not in library:return
	var v
	if light_audio:
		var now=Time.get_ticks_msec()
		if now-played.get(key,-1000)<(198 if key=="step" else 70):return
		played[key]=now
		# Reserve one channel for defense, even during a multi-hit volley.
		if key in ["parry","hurt","guard"]:v=voices[0]
		else:
			for k in range(1,4):
				if not voices[k].playing:
					v=voices[k]
					break
			if not v:
				if key in ["step","click","hit"]:return
				v=voices[3]
		v.pitch_scale=1.
	else:
		v=voices.pop_front()
		voices.append(v)
		v.pitch_scale=randf_range(.96,1.04)
	v.stream=library[key]
	v.play()

# Both editions stream on demand in browsers.
const TITLES=["Below the Wick","Procession of Dust","Under the Roots","The Hollow Crown","Run Before the Dawn","Iron Liturgy","Crown of Thorns","Pyre of Wings","Splinter Jaw","Rattle the Crypt","Nectar and Venom","Shattered Vespers","Moonfang","Ninety Seconds to Ash"]
var retro={}
const FIRST_BOSS=5
const CINDERHEART=7
const ESCAPE=13
const MIX=[0.0,.22,.48,.82]
const VOLUME_LABEL=["Off","Low","Medium","High"]
var music_level=2
var full=false
var current=-1
var active_key=-1
var players={}
var gains={}
var full_tracks={}
var duck=1.0

func prepare_music():
	if OS.has_feature("web"):
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/web_score.js"),true)
		media=JavaScriptBridge.get_interface("lanternScore")

func file_name(id):
	return TITLES[id].replace(" ","-")+".ogg"

func duration(id):
	if media:return media.duration()
	if id not in retro:retro[id]=load("res://retro/"+file_name(id))
	return retro[id].get_length()

func seek(t):
	if media:media.seek(t)
	elif active_key in players:players[active_key].seek(t)

func toggle_style():
	full=not full


func style_name():
	if not full:return "Retro 16-bit"
	if media and media.fallback:return "Retro (Full offline)"
	return "Full stereo"

func position():
	if media:return media.position()
	if active_key in players:return players[active_key].get_playback_position()
	return 0.

func start_track(key,id,offset):
	var player=players.get(key)
	if not player:
		player=AudioStreamPlayer.new()
		var bank=full_tracks if key>=TITLES.size() else retro
		if id not in bank:bank[id]=load(("res://music/" if key>=TITLES.size() else "res://retro/")+file_name(id))
		player.stream=bank[id]
		player.stream.loop=true
		player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		player.volume_db=-80
		add_child(player)
		players[key]=player
		gains[key]=0.
	# Restart encounters, but match the playhead on a style change.
	player.play(fposmod(offset,player.stream.get_length()))
	active_key=key

func update_music(id,quiet,dt,preview=false):
	var previous=current
	current=id
	var volume=MIX[music_level]
	var key=id+TITLES.size() if full else id
	if media:
		if quiet:volume*=.57
		if volume<=0:key=-1
		if active_key!=key:
			active_key=key
			media.start(file_name(id),full,volume,file_name(ESCAPE) if id==CINDERHEART and not preview else "")
		elif volume!=last_volume:media.volume(volume)
		last_volume=volume
		return
	if volume<=0:
		active_key=-1
	elif key!=active_key:
		var pos=position() if previous==id else 0.
		start_track(key,id,pos)
	duck=move_toward(duck,.57 if quiet else 1.,dt*1.4)
	var speed=8. if id==ESCAPE else (2.6 if id>=FIRST_BOSS or preview or not volume else .85)
	for k in players.keys():
		var player=players[k]
		gains[k]=move_toward(gains[k],volume if k==active_key else 0.,dt*speed)
		player.volume_linear=gains[k]*duck
		if k!=active_key and gains[k]<=0.:
			player.stop()
			player.queue_free()
			players.erase(k)
			gains.erase(k)
