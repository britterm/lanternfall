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

# Music stays on the same playhead in the hall, passages and boss rooms.
# Crossfade independent players on floor changes so rapid map travel is safe.
const SCORE=[
	preload("res://music/Below-the-Wick.ogg"),
	preload("res://music/Procession-of-Dust.ogg"),
	preload("res://music/Under-the-Roots.ogg"),
	preload("res://music/The-Hollow-Crown.ogg"),
	preload("res://music/Run-Before-the-Dawn.ogg")]
const TITLES=["Below the Wick","Procession of Dust","Under the Roots","The Hollow Crown","Run Before the Dawn"]
const MIX=[0.0,.22,.48,.82]
const VOLUME_LABEL=["Off","Low","Medium","High"]
var music_level=2
var players=[]
var gains=[]
var current=-1
var duck=1.0

func prepare_music():
	for track in SCORE:
		var player=AudioStreamPlayer.new()
		track.loop=true
		player.stream=track
		player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		player.volume_db=-80
		add_child(player)
		players.append(player)
		gains.append(0.0)

func update_music(floor_id,quiet,dt):
	current=floor_id
	duck=move_toward(duck,.57 if quiet else 1.0,dt*1.4)
	for i in players.size():
		var player=players[i]
		var active=i==current and music_level>0
		if active and not player.playing:player.play()
		if not player.playing:continue
		gains[i]=move_toward(gains[i],MIX[music_level] if active else 0.,dt*(2.0 if music_level==0 else .38))
		player.volume_linear=gains[i]*duck
		if not active and gains[i]<=0.:player.stop()
