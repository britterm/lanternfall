extends Node
## Short synthesized Foley. Samples are prepared once, never during a fight.
var library={}
var voices=[]
var muted=false
func _ready():
	prepare_music()
	var noise=RandomNumberGenerator.new()
	noise.seed=32
	for k in 8:
		var voice=AudioStreamPlayer.new()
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
	var v=voices.pop_front()
	voices.append(v)
	v.stream=library[key]
	v.pitch_scale=randf_range(.96,1.04)
	v.play()

# Use a resident retro bank. Full stereo streams are separate from the Web PCK.
const TITLES=["Below the Wick","Procession of Dust","Under the Roots","The Hollow Crown","Run Before the Dawn","Iron Liturgy","Crown of Thorns","Pyre of Wings","Splinter Jaw","Rattle the Crypt","Nectar and Venom","Shattered Vespers","Moonfang","Ninety Seconds to Ash"]
const RETRO=[
	preload("res://retro/Below-the-Wick.ogg"),
	preload("res://retro/Procession-of-Dust.ogg"),
	preload("res://retro/Under-the-Roots.ogg"),
	preload("res://retro/The-Hollow-Crown.ogg"),
	preload("res://retro/Run-Before-the-Dawn.ogg"),
	preload("res://retro/Iron-Liturgy.ogg"),
	preload("res://retro/Crown-of-Thorns.ogg"),
	preload("res://retro/Pyre-of-Wings.ogg"),
	preload("res://retro/Splinter-Jaw.ogg"),
	preload("res://retro/Rattle-the-Crypt.ogg"),
	preload("res://retro/Nectar-and-Venom.ogg"),
	preload("res://retro/Shattered-Vespers.ogg"),
	preload("res://retro/Moonfang.ogg"),
	preload("res://retro/Ninety-Seconds-to-Ash.ogg")]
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
var pending={}
var unavailable={}
var duck=1.0
var base_url=""

func prepare_music():
	for track in RETRO:track.loop=true
	if OS.has_feature("web"):
		base_url=JavaScriptBridge.eval("new URL('music/', document.baseURI).href",true)

func file_name(id):
	return TITLES[id].replace(" ","-")+".ogg"

func request_full(id):
	if id in full_tracks or id in pending or id in unavailable:return
	if not OS.has_feature("web"):
		var stream=load("res://music/"+file_name(id))
		if stream:
			stream.loop=true
			full_tracks[id]=stream
		else:unavailable[id]=true
		return
	var req=HTTPRequest.new()
	add_child(req)
	req.timeout=20.
	pending[id]=req
	req.request_completed.connect(receive_full.bind(id))
	if req.request(base_url+file_name(id))!=OK:
		receive_full(-1,0,[],PackedByteArray(),id)

func receive_full(result,status,_headers,body,id):
	pending[id].queue_free()
	pending.erase(id)
	if result==HTTPRequest.RESULT_SUCCESS and status==200 and body.slice(0,4).get_string_from_ascii()=="OggS":
		var stream=AudioStreamOggVorbis.load_from_buffer(body)
		if stream:
			stream.loop=true
			full_tracks[id]=stream
			return
	# No per-frame retries. Switching back to Full explicitly retries the transfer.
	unavailable[id]=true

func toggle_style():
	full=not full
	if full:unavailable.clear()

func style_name():
	if not full:return "Retro 16-bit"
	if current in unavailable:return "Retro (Full offline)"
	if current in pending:return "Loading Full..."
	return "Full stereo"

func position():
	if active_key in players:return players[active_key].get_playback_position()
	return 0.

func start_track(key,id,offset):
	var player=players.get(key)
	if not player:
		player=AudioStreamPlayer.new()
		player.stream=full_tracks[id] if key>=RETRO.size() else RETRO[id]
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
	if full and volume>0:
		request_full(id)
		# Prime the timed chase while fighting the phoenix. The explosion never
		# waits on a request, even if the network goes away mid-fight.
		if id==CINDERHEART and not preview:request_full(ESCAPE)
	var key=id+RETRO.size() if full and id in full_tracks else id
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
