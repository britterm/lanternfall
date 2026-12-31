extends RefCounted
## Pixel puppets. Coordinates are percentages of the individual silhouette.
## Each bone starts with its pivot, then the outline of the pixels it carries.
## The rest of the texture stays on the trunk. Nothing is written to disk.
var cache={}
const SKELETON=[
 ["foot",41,65, 0,100,0,86,39,58,47,63,42,100],
 ["boot",64,65, 56,100,58,59,72,62,79,74,98,92,98,100],
 ["arm",32,30, 19,30,27,22,39,31,33,44,26,60,30,79,8,84,8,62],
 ["hand",74,32, 68,21,82,18,100,58,100,82,81,77,74,55,66,37],
 ["head",56,28, 40,0,68,0,69,20,62,34,49,32,43,20]]
const PLATE=[
 ["foot",38,69, 9,100,20,76,42,58,52,68,43,100],
 ["boot",72,69, 54,100,64,59,84,69,94,100],
 ["arm",33,35, 0,45,22,25,41,29,36,55,30,76,0,82],
 ["hand",81,37, 76,24,100,19,100,82,82,77,74,52],
 ["head",60,34, 43,0,78,0,73,37,63,43,51,39,46,25]]
const SEER=[
 ["foot",33,87, 18,100,26,84,42,86,40,100],
 ["boot",72,85, 62,100,66,83,81,82,95,100],
 ["arm",29,39, 0,32,30,23,41,38,37,56,25,64,2,81],
 ["hand",69,43, 61,35,76,5,100,5,100,47,76,55,67,53],
 ["head",57,29, 32,0,69,0,77,24,62,34,47,31,37,22]]
const ARCHER=[
 ["foot",41,69, 0,100,23,78,44,61,54,69,43,100],
 ["boot",70,69, 57,100,61,62,73,62,84,71,100,100],
 ["arm",40,37, 17,53,35,32,46,38,37,58,40,76,24,75],
 ["hand",71,41, 63,37,77,33,100,50,100,73,81,71,66,52],
 ["head",55,33, 26,0,80,0,81,27,61,38,42,32,33,19]]
const IMP=[
 ["foot",37,67, 0,100,25,71,37,56,51,62,34,100],
 ["boot",60,67, 47,100,51,62,60,58,75,71,84,100],
 ["arm",35,48, 0,67,29,42,43,46,37,56,26,67,34,77,0,84],
 ["hand",75,52, 69,51,85,42,100,55,100,85,77,81,72,66],
 ["head",60,45, 15,0,87,0,89,38,62,55,47,46,34,40,26,27]]
const GOLEM=[
 ["foot",33,84, 11,100,13,86,40,79,50,100],
 ["boot",69,70, 45,100,56,64,73,64,84,100],
 ["arm",26,30, 0,14,32,8,41,31,37,46,47,61,47,79,0,86],
 ["hand",83,32, 75,20,99,10,100,87,77,82,71,61,82,53],
 ["head",61,32, 42,0,80,0,78,23,64,37,48,34]]
const WARDEN=[
 ["foot",41,69, 22,100,28,76,39,60,54,62,54,100],
 ["boot",76,69, 62,100,70,62,85,62,100,99],
 ["arm",33,30, 8,29,24,8,38,13,47,36,37,54,42,64,24,70,14,61],
 ["hand",81,32, 74,13,100,5,100,70,83,68,75,59,77,42],
 ["head",60,25, 43,0,71,0,70,25,59,30,49,25]]
const BELL=[
 ["foot",36,75, 26,100,27,77,37,62,47,67,44,100],
 ["boot",72,77, 66,100,68,65,81,68,84,100],
 ["arm",32,44, 17,49,34,31,42,41,37,56,41,71,27,73],
 ["hand",71,43, 58,39,73,32,82,42,86,70,74,72,68,55],
 ["head",55,39, 37,26,48,21,57,21,70,33,62,41,47,41]]
const WINGS=[
 ["wing",37,48, 0,0,39,0,35,39,39,54,32,82,0,100],
 ["pinion",71,48, 65,0,100,0,100,100,71,84,68,50,73,28],
 ["jaw",53,65, 43,59,64,57,61,78,48,78]]
const HOUND=[
 ["foot",18,59, 0,39,25,55,22,76,30,100,0,100],
 ["boot",56,66, 43,58,63,63,70,86,86,100,45,100],
 ["hind",31,62, 23,63,46,64,51,100,24,100],
 ["paw",75,59, 62,60,83,61,100,76,100,100,82,100,65,81],
 ["tail",24,19, 0,0,39,0,27,25,0,54],
 ["head",76,41, 56,28,78,9,100,5,100,80,79,76,66,63]]
const BUG=[
 ["foot",21,60, 0,45,25,51,14,100,0,100],
 ["boot",38,61, 19,56,46,55,35,100,14,100],
 ["hind",57,63, 47,62,62,55,72,100,40,100],
 ["paw",80,60, 62,55,100,44,100,100,72,100],
 ["jaw",62,41, 55,24,66,0,100,0,100,49,82,58,57,49]]
const SPIRIT=[
 ["arm",27,45, 0,30,26,28,32,56,22,85,0,95],
 ["hand",73,43, 75,29,100,21,100,94,74,82,66,57],
 ["tail",50,73, 24,72,78,68,86,100,17,100],
 ["head",51,39, 22,0,81,0,74,32,49,46,31,34]]
const PATTERNS=[
 SKELETON, WINGS,
 [["foot",38,76,0,85,41,75,52,82,48,100,0,100],["boot",62,78,54,81,75,67,100,78,100,100,50,100],
 ["head",50,51,0,0,100,0,100,57,71,55,47,46,0,58],["arm",28,65,0,54,34,57,35,75,0,86],["hand",75,63,68,56,100,58,100,84,75,78]],
 PLATE, WINGS, BUG, SEER, HOUND, ARCHER, IMP, GOLEM, SPIRIT,
 WARDEN,
 [["arm",22,48,0,28,25,40,37,53,26,100,0,100],["hand",75,46,75,36,100,28,100,100,75,100,65,58],
 ["head",55,34,8,0,99,0,89,30,56,53,36,40,8,21],["foot",44,70,27,76,51,66,51,100,23,100],["boot",59,75,50,74,69,65,79,100,50,100]],
 [["wing",37,40,0,0,31,0,42,29,36,50,0,65],["pinion",67,39,72,0,100,0,100,65,63,47,60,34],
 ["tail",50,64,0,69,54,61,100,65,100,100,0,100],["head",51,32,31,0,69,0,69,27,55,35,46,35]],
 [["foot",16,57,0,32,25,53,15,100,0,100],["boot",34,64,19,56,46,56,36,100,15,100],
 ["hind",70,64,58,57,80,52,86,100,65,100],["paw",87,57,77,42,100,36,100,100,85,100],
 ["jaw",64,74,51,65,80,68,84,88,55,91,46,78]],
 SPIRIT,
 [["arm",29,65,0,0,25,0,23,33,32,69,15,100,0,100],["hand",73,57,69,0,100,0,100,100,83,100,69,62,78,29],
 ["jaw",51,56,24,51,74,51,67,74,50,81,28,70],["head",51,37,23,0,73,0,75,52,27,49],
 ["foot",43,82,14,84,43,75,53,100,17,100],["boot",66,83,46,81,82,73,87,100,48,100]],
 BELL,HOUND]

func build(g,k):
	var big=k>=12
	var i=k-12 if big else k
	var tex=g.KEEPERS if big else g.BESTIARY
	var rect=Rect2(i%4*443.5+3,i/4*443.5+5,437,433) if big else g.CUTS[i]
	var ratio=float(tex.get_width())/(1774. if big else 1448.)
	var src=tex.get_image().get_region(Rect2i((rect.position*ratio).round(),(rect.size*ratio).round()))
	var long_side=(104 if i<3 else 92) if big else g.FOE_SIZE[i]
	var size=Vector2i((rect.size*long_side/maxf(rect.size.x,rect.size.y)).round())
	# One sample per logical pixel keeps the original silhouette and reduces
	# the high-frequency speckle of nearest sampling the source atlas.
	src.convert(Image.FORMAT_RGBA8)
	src.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
	var masks=[]
	var parts=[]
	var root=Vector2(size.x*.5,size.y)
	for spec in PATTERNS[k]:
		var points=PackedVector2Array()
		for j in range(3,spec.size(),2):points.append(Vector2(spec[j],spec[j+1])*.01*Vector2(size))
		masks.append(points)
		parts.append([spec[0],Vector2(spec[1],spec[2])*.01*Vector2(size)-root])
	parts.append(["body",Vector2(0,-size.y*.45)])
	var grips={0:Vector2(89,67),3:Vector2(91,65),6:Vector2(86,26),8:Vector2(87,62),
			9:Vector2(86,65),10:Vector2(87,70),11:Vector2(90,55),12:Vector2(92,57),
			13:Vector2(90,73),16:Vector2(83,59),18:Vector2(79,65)}
	var grip=grips.get(k,Vector2(77,61))*.01*Vector2(size)-root
	var sheet=Image.create(size.x*parts.size(),size.y,false,Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var c=src.get_pixel(x,y)
			if c.a<.45:continue
			# Keep the dark outline, but group small variations within a shade.
			c=Color(roundf(c.r*23)/23.,roundf(c.g*23)/23.,roundf(c.b*23)/23.,1.)
			var n=masks.size()
			for j in masks.size():
				if Geometry2D.is_point_in_polygon(Vector2(x+.5,y+.5),masks[j]):
					n=j
					break
			sheet.set_pixel(n*size.x+x,y,c)
			# Underpaint the socket in the costume color. Keep a little overlap
			# between the moving piece and the trunk even at full extension.
			if n<masks.size():
				var rel=Vector2(x,y)-root-parts[n][1]
				if (rel/Vector2(size)).length()<.115:
					sheet.set_pixel(masks.size()*size.x+x,y,c.darkened(.32))
	var order=[]
	for i_part in parts.size():
		var bone=parts[i_part]
		bone.append(Rect2(i_part*size.x,0,size.x,size.y))
		if bone[0] in ["wing","pinion","tail","foot","boot","hind","paw"]:order.append(bone)
	order.append(parts[-1])
	for bone in parts:
		if bone[0] in ["arm","hand","head","jaw"]:order.append(bone)
	cache[k]=[ImageTexture.create_from_image(sheet),order,root,Vector2(size),grip]

# Gait frequency (per tile), step angle, arm lift, head tilt, wing rate, lunge.
const MOTION=[
 [6.9,.34,.86,.18,0,12],[0,0,0,.28,16,15],[8.3,.29,.36,.24,0,7],[5.4,.23,1.08,.1,0,10],
 [0,0,0,.32,11,19],[9.4,.3,.45,.23,0,11],[6.2,.24,.67,.19,0,6],[6.4,.38,.64,.33,0,16],
 [6.6,.29,.49,.12,0,4],[7.3,.42,1.1,.39,0,17],[4.7,.22,1.34,.15,0,8],[0,0,1.04,.28,0,14],
 [4.8,.25,1.12,.16,0,14],[4.1,.19,.51,.19,0,12],[0,0,0,.39,7,26],[7.8,.26,.71,.12,0,14],
 [0,0,.77,.24,0,16],[5.6,.18,.56,.17,0,13],[5.2,.26,.91,.1,0,15],[5.3,.39,.74,.24,0,23]]

func draw(g,e,p,aim,wind,act,tint):
	var k=e.boss+12 if e.boss>=0 else e.kind
	if not cache.has(k):build(g,k)
	var rig=cache[k]
	var motion=MOTION[k]
	var size=rig[3]
	var face=-1. if e.facing else 1.
	var clock=g.age*(.5 if e.slow>0 else 1.)+e.id*3.
	var walk=e.get("walking",false) or e.charge>0
	var phase=e.get("stride",0.)*motion[0]
	var step=sin(phase) if walk else 0.
	if k in [5,15]:step=sin(phase*1.27) if walk else 0.
	var bob=absf(cos(phase))*size.y*.05 if walk else absf(sin(clock*2.9))*.64
	var flight=sin(clock*motion[4])
	if motion[4]:bob=9.+flight*3.5
	if k in [11,16]:bob=6.+4*sin(clock*3.6)
	var casting=e.move in g.Beasts.SHOTS
	var shock=e.move in g.Beasts.SHOCK
	var charging=e.move in g.Beasts.CHARGES
	var invoking=e.move in g.Beasts.BLASTS
	var biting=e.move=="bite"
	# Time the transfer of weight in seconds. Even during the rage phase,
	# contact falls exactly on release and the first frames hold the hit.
	var lead=.18 if shock else .1 if biting or casting else .14
	var drive=smoothstep(0.,1.,1.-e.wind/lead) if e.wind>0. else 0.
	var brace=smoothstep(.0,.62,wind)*(1.-drive)
	var release=drive
	if e.swing>0:release=1.-smoothstep(.22 if shock else .09,1.,act)
	if e.charge>0:release=maxf(release,smoothstep(0.,.12,e.charge))
	var rear=brace*(.62 if casting else 1.)
	var bite=release*(.54 if casting else .32 if charging else .65 if shock else 1.)
	var feast=k<12 and g.area=="maze" and e.id in g.maze().diners and not e.get("awake",false) and not walk
	var eat=(.5+.5*sin(4.*clock)) if feast else 0.
	var lean=.05*step-.18*rear+.19*bite+.21*eat
	var drop=3.*rear+4*eat
	if shock:
		drop+=size.y*(.1*release-.05*brace)
		lean+=.1*release
	elif charging:
		drop+=size.y*.065*brace
		lean+=.23*release
	elif invoking:
		drop-=size.y*.07*brace
	elif casting:
		lean-=.11*sin(act*PI)
	if k in [1,4,14]:
		# Spread on the upstroke, fold on a dive, then catch air again.
		flight*=1.-.76*maxf(brace,release)
		bob+=size.y*(.2*brace-.07*release+.045*sin(act*PI))
	if k in [7,19]:
		drop+=size.y*(.08*brace-.08*release)
		if e.move=="howl":lean-=.26*brace
	if e.stun>0:lean=.18+.05*sin(clock*13)
	var travel=aim*(motion[5]*bite-rear*5.)
	var base=p+travel+Vector2(0,-bob+drop)
	if e.flash>0:base+=e.hit_dir*7*sin(PI*e.flash/.22)
	# Dark joints bridge the cut between a raised limb and its shoulder.
	var pivot=Vector2(0,-size.y*.42)
	var attack_hand=base
	var pose=Transform2D(lean,Vector2.ZERO)
	var mirror=Vector2(face,1.)
	for bone in rig[1]:
		g.surface.draw_set_transform(g.shake)
		var part=bone[0]
		var at=bone[1]
		var shift=Vector2.ZERO
		var turn=0.
		var hinge=pose*(at-pivot)+pivot
		match part:
			"foot","boot","hind","paw":
				var sign_leg=-1. if part in ["foot","paw"] else 1.
				if k in [5,15] and part in ["boot","paw"]:sign_leg*=-1
				turn=motion[1]*step*sign_leg
				turn+=sign_leg*(.16*rear+.19*bite)
				shift.y=bob-drop*.75
				if walk:shift.y-=maxf(0.,sin(phase+PI*.5)*sign_leg)*size.y*.1
				shift.x=step*sign_leg*size.x*.042
				if not walk:
					# Rear foot braces, front foot steps through the strike.
					var back=part in ["foot","hind"]
					shift-=travel*mirror*(.49 if back else -.17)
					if not back:shift.y-=size.y*.075*sin(drive*PI)
				hinge=at
			"wing","pinion":
				var side=1. if part=="pinion" else -1.
				turn=side*(flight*(.52 if k!=14 else .36)-.47*brace+(.63 if charging else .41)*release)
			"head":
				turn=motion[3]*(bite-rear*.8+eat)+.055*step
				shift=aim*mirror*bite*3.
				if k==2:shift.y+=sin(clock*4)*1.4-rear*3
				elif k==19 and e.move=="howl":turn-=.26*brace
				elif k==14 and casting:turn-=.17*brace
			"jaw":
				if k==5:
					turn=-.42*brace+.29*release
				else:
					turn=motion[3]*(rear-bite)
					shift.y=(size.y*.1*rear-size.y*.05*bite)+sin(clock*4)*.7
			"tail":
				turn=.17*sin(clock*4.)-.16*rear+.18*bite
				turn+=.23*sin(PI*act) if e.swing>0 else 0.
			"arm","hand":
				var near=part=="hand"
				var side=1. if near else -1.
				turn=side*(-step*.22+.045*sin(clock*3.))
				if casting or invoking:
					turn-=side*motion[2]*(brace+release*.48)
					shift=aim*mirror*((-3 if near else 2)*brace+3*bite)
					if k==8:
						turn=side*(.35*step-.62*brace)
						shift=aim*mirror*(3 if near else -4)*brace
					elif k==6 and near:
						turn=-.58*brace+.33*release
						shift+=Vector2(-3,-2)*brace
					elif invoking:
						turn+=side*.57*release
				elif charging:
					turn-=side*(brace*.56+.22*release)
					shift=aim*mirror*(5*release-2*brace)
				elif shock:
					turn-=side*motion[2]*(1.17*brace-.36*release)
					shift=Vector2(0,size.y*(.05*release-.09*brace))
					shift+=aim*mirror*(4*release-3*brace)
				else:
					# The working arm winds back while the other counterbalances.
					turn-=side*motion[2]*(rear-.45*bite)*(1. if near else .46)
					shift=aim*mirror*(bite*(6 if near else -2)-rear*(3 if near else -2))
					if near:turn+=.21*sin(act*PI)
				if feast:turn+=side*eat*1.17
				if near:attack_hand=base+(hinge+shift+(rig[4]-at).rotated(lean+turn))*mirror
		var joint=base+(hinge+shift)*mirror
		if part!="body":
			var radius=size.x*(.084 if part in ["wing","pinion","head"] else .054)
			if shift.length()>radius:g.line(joint,base+hinge*mirror,Color("24192e",tint.a),radius*1.8)
		var angle=turn+(0. if part in ["foot","boot","hind","paw"] else lean)
		g.surface.draw_set_transform(g.shake+joint.round(),angle*face,mirror)
		g.surface.draw_texture_rect_region(rig[0],Rect2((-rig[2]-at).round(),size),bone[2],tint)
	g.surface.draw_set_transform(g.shake)
	if feast:
		var food=base+Vector2(face*(14-10*eat),-size.y*(.35+.29*eat))
		g.line(food+Vector2(-6*face,4),food,g.PAPER,3)
		g.diamond(food,6,4,Color("732e26"))
		g.diamond(food-Vector2(0,1),5,3,Color("e38338"))
		g.diamond(food-Vector2(1,2),2,1,g.GOLD)
		if eat>.84:
			for i in 3:
				var t=fposmod(clock*3.+.33*i,1.)
				g.diamond(food+Vector2((i-1)*t*9,14*t),1,1,g.GOLD)
	return [base,attack_hand,feast]
