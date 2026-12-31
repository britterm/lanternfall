extends RefCounted
## Poses sample the same swing clock that applies damage. The contact frame
## is 70 ms into a quick attack and 280 ms into a committed heavy attack.
const GEAR=preload("res://scripts/gear.gd")
# Sweep before / after impact, vertical projection, blade length, lead step.
const CUTS={
	"blade":[1.75,1.94,.72,37.,8.],
	"sabre":[2.27,2.53,.54,42.,11.],
	"axe":[1.89,1.03,.93,42.,7.],
	"knife":[1.32,1.58,.77,23.,14.],
	"hook":[1.32,2.17,.81,36.,10.],
	"glaive":[1.55,1.98,.57,57.,11.],
	"maul":[1.72,0.,1.,46.,7.],
	"spear":[0.,0.,.76,59.,14.],
	"fork":[0.,0.,.76,58.,12.]}

# The tip and its wake occupy one tilted ellipse. Build separate strips for
# the hot leading edge and the fading, torn ribbon visible just behind it.
static func blade_path(g,origin,axis,theta,spin,scale_y,radius,travel,alpha,edge,big,id):
	if alpha<.025 or travel<.1:return
	var magic=GEAR.MAGIC[id]
	var curve=Vector2(1,scale_y)
	var length=minf(travel,2.86 if big else 2.18)
	var width=minf(radius*.33,16. if big else 11.)
	var crest=PackedVector2Array()
	var core=PackedVector2Array()
	var tail=PackedVector2Array()
	var fringe=PackedVector2Array()
	var embers=PackedColorArray()
	var colors=PackedColorArray()
	var sheen=PackedColorArray()
	var fade=PackedColorArray()
	for i in 21:
		var f=i*.05
		var radial=Vector2.from_angle(axis+theta-spin*length*(1.-f))*curve
		var taper=sin(f*PI)
		var w=width*(.035+taper*(.5+f))
		var r=radius-11.*pow(1.-f,3.)+3.*taper
		var chip=.73+.12*((i*13)%5) if magic in ["lightning","fire","frost"] else .94
		crest.append(origin+radial*(r+w*.38))
		core.append(origin+radial*r)
		tail.append(origin+radial*(r-w*chip))
		fringe.append(origin+radial*(r-w*1.45-2.))
		colors.append(Color(edge,alpha*(.19+.81*f)))
		sheen.append(Color(g.WHITE,alpha*smoothstep(.16,.77,f)))
		embers.append(Color(edge.darkened(.28),alpha*taper*.24))
		fade.append(Color(edge,0.))
		if i in [3,8,12,17]:
			var p=origin+radial*(r+5.+i%4)
			g.diamond(p,1.,2.,Color(g.WHITE,alpha))
			if magic=="fire":
				g.diamond(p-Vector2(0,3),2,4,Color(edge,alpha*.7))
			elif magic=="poison":
				g.surface.draw_circle(p+radial*6,2,Color(edge,alpha*.82))
			elif magic=="frost":
				g.glint(p,2.3,Color(edge,alpha))
	var band=core.duplicate()
	var shades=colors.duplicate()
	crest.reverse()
	band.append_array(crest)
	shades.append_array(fade)
	g.surface.draw_polygon(band,shades)
	tail.reverse()
	embers.reverse()
	band=core.duplicate()
	band.append_array(tail)
	shades=colors.duplicate()
	shades.append_array(embers)
	g.surface.draw_polygon(band,shades)
	g.surface.draw_polyline_colors(core,sheen,2. if big else 1.45)
	g.surface.draw_polyline_colors(fringe,colors,1)
	if big:
		g.surface.draw_polyline_colors(tail,embers,2)
		colors.reverse()
		g.surface.draw_polyline_colors(crest,colors,1.)

static func point_path(g,base,dir,tip,alpha,edge,big):
	if alpha<.025:return
	var normal=dir.orthogonal()
	for side in [-1,1]:
		var off=normal*side
		var trail=PackedVector2Array()
		for j in 7:
			var f=j/6.
			trail.append(base.lerp(tip,f)+off*(1.+11.*(1.-f*f)))
		g.surface.draw_polyline(trail,Color(edge,alpha*.2),8)
		g.surface.draw_polyline(trail,Color(edge,alpha),3)
		g.line(trail[2],tip+off,Color(g.WHITE,alpha))
		g.line(base+dir*8+off*17,base+dir*26+off*15,Color(edge,alpha*.75),1.5)
	# A spear's pressure ring runs towards the point and collapses on release.
	var spot=base.lerp(tip,.63)
	g.surface.draw_set_transform(spot+g.shake,dir.angle(),Vector2(.38,1.))
	g.surface.draw_arc(Vector2.ZERO,(16. if big else 12.)*alpha+1.,-1.9,1.9,16,Color(g.WHITE,alpha),2)
	g.surface.draw_set_transform(g.shake)

# Stable trajectories tied to the swing, with a different material at each tip.
static func discharge(g,tip,dir,id,edge,t,alpha,big):
	if alpha<.04:return
	var magic=GEAR.MAGIC[id]
	var size=1.22 if big else .96
	var n=dir.orthogonal()
	if magic=="lightning":
		for side in [-1,1]:
			var path=PackedVector2Array([tip])
			for j in range(1,8):
				var drift=sin(j*7.9+side*2+t*13)
				path.append(tip-dir*j*6+n*(drift*6+j*1.4*side))
			g.surface.draw_polyline(path,Color(edge,.53*alpha),5)
			g.surface.draw_polyline(path,Color(g.WHITE,alpha),1.5)
	for i in (10 if big else 7):
		var k=clampf(t*1.34-i*.041,0.,1.)
		if k<=0. or k>=1.:continue
		var v=dir.rotated(sin(i*7.45)*1.6)
		var p=tip+(v*(19+i%4*5)-dir*14)*size*k
		var c=Color(edge,(1.-k*k)*alpha)
		match magic:
			"fire":
				p.y-=k*k*39
				g.diamond(p,2.+i%3,4.+i%5,Color("f13a18",c.a))
				g.diamond(p+Vector2(0,2),1.5,3.,Color(g.GOLD,c.a))
			"poison":
				p.y+=k*k*22
				g.surface.draw_circle(p,1.5+i%3,c)
				g.box(p.x-1,p.y-1,1,1,Color(g.WHITE,c.a))
			"frost":
				p+=n*9*sin(i*12.)
				g.surface.draw_colored_polygon([p+v*6,p+v.orthogonal()*2,p-v*4,p-v.orthogonal()*2],c)
				g.line(p-v*3,p+v*3,Color(g.WHITE,c.a))
			_:
				p+=v*9*k
				g.line(p,p-v*(3+i%6),c,2)
				g.diamond(p,1,1,Color(g.WHITE,c.a))
	if alpha>.38:
		g.glint(tip,(3.+3.*sin(t*PI))*alpha*size,Color(edge,alpha))

# The neck is a separate pivot. Keep the visor trained on the target while
# the ribcage turns and the hips drive the blade. Both views use the worn set.
static func armor(g,root,lean,turn,side,back,col):
	var region=g.S["body%d_%d"%[g.stats.armor,int(back)]]
	var neck=root+Vector2(0,-5).rotated(lean)
	var mirror=Vector2(side,1.)
	g.surface.draw_set_transform(root.round()+g.shake,lean,mirror)
	g.surface.draw_texture_rect_region(g.ATLAS,Rect2(-19,-5,38,19),Rect2(region.position+Vector2(0,21),Vector2(38,19)),col)
	g.surface.draw_set_transform(neck.round()+g.shake,turn,mirror)
	g.surface.draw_texture_rect_region(g.ATLAS,Rect2(-19,-21,38,22),Rect2(region.position,Vector2(38,22)),col)
	g.surface.draw_set_transform(g.shake)

static func stance(g,p,hip,aim,side,advance,set_down,load,metal):
	for boot in [-1,1]:
		var lead=boot==1
		var plant=advance if lead else -load*3.
		var foot=p+Vector2(side*boot*5.,-2)+aim*plant*Vector2(1.,.57)
		var lift=sin(PI*set_down)*3.6 if lead else advance*.17
		if g.walking:
			var stride=sin(g.walk_clock*1.7)
			foot+=Vector2(side*4.,2.)*boot*stride*(1.-set_down)
			lift+=maxf(0.,boot*cos(g.walk_clock*1.7))*4.*(1.-set_down)
		var start=hip+Vector2(boot*side*3,0)
		var knee=Vector2(side*boot*(2.+load*2.),-1.5-lift*.31)
		g.diamond(foot+Vector2(1,2),6,2,Color(g.SHADOW,.65))
		foot.y-=lift
		g.limb(start,foot,metal,knee)
		var toe=foot+Vector2(side*1.5,0)
		g.box(toe.x-5,toe.y-3,10,6,g.SHADOW)
		g.box(toe.x-4,toe.y-2,8,3,metal.darkened(.47))
		g.box(toe.x-3,toe.y-2,5,1,g.SILVER)
		if lead and set_down>.8:
			for j in 3:
				var dust=foot-aim*(j*4+sin(PI*set_down)*19)+Vector2(0,-j-1)
				g.diamond(dust,1+j%2,1,Color(g.PAPER,.52))

static func scarf(g,neck,side,drive,load,t,metal):
	var tail=neck-Vector2(7*side,0)
	for i in 6:
		var f=(i+1)/6.
		var v=Vector2(-side*(2.+drive*2.),.9+load*1.2-drive*1.7+sin(t*9-f*4)*1.8)
		var width=6.-f*4.
		g.line(tail,tail+v,g.SHADOW,width+2)
		g.line(tail,tail+v,metal.darkened(.37),width)
		g.line(tail-Vector2(0,1),tail+v-Vector2(0,1),metal.lightened(.2),1)
		tail+=v

static func draw(g,p,body,aim,col):
	var id=g.stats.weapon
	var style=GEAR.STYLE[id]
	var edge=Color(GEAR.EDGES[id])
	var metal=Color(GEAR.CLOTH[g.stats.armor])
	var spec=CUTS[style]
	var big=g.heavy
	var back=aim.y<-.16
	var side=-1. if aim.x<0 else 1.
	if aim==Vector2.ZERO:aim=Vector2.RIGHT
	var thrust=style in ["fork","spear"] or (id==13 and big)
	var maul=style=="maul"
	var two_hands=maul or style in ["fork","spear","glaive"] or (style=="axe" and big)
	var spin=-side if style=="hook" or (big and style in ["knife","blade"]) else side

	# Let the arm load first. Snap the back heel up just before contact.
	var t=clampf(1.-g.swing/(.5 if big else .28),0.,1.)
	var contact=.56 if big else .25
	var release=.325 if big else .055
	var finish=.83 if big else .635
	var wind=smoothstep(0.,release+.02,t)
	var strike=smoothstep(release,contact,t)
	var rest=smoothstep(finish,1.,t)
	var load=wind*(1.-strike)
	var drive=strike*(1.-smoothstep(contact+(.16 if maul else .06),1.,t))
	var follow=smoothstep(contact,finish,t)*(1.-rest)
	var step=smoothstep(release*.65,contact,t)*(1.-smoothstep(finish-.08,1.,t))
	var ready=wind*(1.-rest)
	var pulse=smoothstep(release,contact,t)*(1.-smoothstep(contact+.04,finish+.07,t))
	var heat=smoothstep(release,contact-.02,t)*(1.-smoothstep(contact+.045,finish+.04,t))
	var phase=clampf((t-release)/(finish+.11-release),0.,1.)
	var kick=spec[4]*(1.2 if big else 1.)*step
	var sway=Vector2(side*1.25*(follow-load),0.)
	var down=drive*(5. if maul else 3. if thrust else 1.8)
	var lift=load*(-2. if maul or style=="axe" else 2.)
	var hip=body-Vector2(0,9)+aim*(kick*.52-load*3.)+sway+Vector2(0,down+lift)
	var root=hip-Vector2(0,5)
	if g.walking:root.y-=absf(sin(g.walk_clock*1.7))*2*(1.-ready)
	var lean=side*((.41 if thrust else .4 if maul else .31)*drive-.28*load+.08*follow)
	var head=side*(.19*drive-.14*load+.06*follow)
	var shoulder=root+Vector2(side*7,-1).rotated(lean)
	var offhand=root+Vector2(-side*7,-1).rotated(lean)
	var center=root+aim*(3.*drive)-Vector2(0,1.)
	var grip=shoulder+Vector2(side*5,3)
	var idle=-PI*.5+side*(.52 if back else .59)
	var a=idle
	var size=spec[3]+(5 if big else 0)
	var idle_size=54. if style in ["spear","fork","glaive"] else 18. if style=="knife" else 26.
	var length=lerpf(idle_size,size,ready)
	var dir=aim
	var support=offhand+Vector2(-side*5,2)
	var tip=grip
	var y_scale=spec[2]
	var axis=Vector2(aim.x,aim.y/y_scale).angle()
	var theta=0.
	var travel=0.
	var reach=0.
	var live=0.

	if thrust:
		# Slide the haft along one axis. Both hands close on the same line.
		var forward=aim.angle()+side*(-.24*load+.07*follow)
		a=lerp_angle(idle,forward,ready)
		dir=Vector2.from_angle(a)
		var spear_stride=strike*(1.-smoothstep(contact+.025,finish+.04,t))
		var slide=(5.+18.*spear_stride-7.*load)*(1.-.19*absf(dir.y))
		grip=grip.lerp(center+dir*slide+Vector2(0,4.-4.*drive),ready)
		length*=1.-.22*absf(dir.y)*ready
		support=grip-dir*16.
		tip=grip+dir*length
	elif maul:
		# The hammerhead follows a high arc, hits a fixed point in world
		# space, then dwells against the stone until the recovery lift.
		var target=g.screen_pos(g.hammer_impact if g.strike_done else g.maul_point())
		var peak=center+Vector2(-side*17,-45)
		var raised=grip+Vector2.from_angle(idle)*22.
		var blow=peak.lerp(target,strike)+Vector2(side*33,-18)*sin(PI*strike)
		tip=raised.lerp(blow,ready)
		dir=(tip-center).normalized()
		if dir.is_zero_approx():dir=aim
		a=dir.angle()
		grip=grip.lerp(center+dir*minf(15.,center.distance_to(tip)*.33),ready)
		length=maxf(14.,grip.distance_to(tip)*1.26)
		support=grip-dir*8.
	else:
		# Rotate in the chosen attack plane. The weapon, wrist and light
		# trail share one projected path through the damage frame.
		var before=spec[0]+(.29 if big else 0.)
		var after=spec[1]+(.24 if big else 0.)
		var phase_cut=.5*(t-release)/(contact-release) if t<=contact else .5+.5*(t-contact)/(finish-contact)
		var curved=smoothstep(0.,1.,phase_cut)
		theta=spin*((curved*2.-1.)*(before if curved<.5 else after))
		travel=before+theta*spin
		var projected=Vector2.from_angle(axis+theta)*Vector2(1.,y_scale)
		var extent=13.+drive*5.+(2. if two_hands else 0.)
		if style=="hook":extent+=3.*drive-7.*follow
		grip=grip.lerp(center+projected*extent,ready)
		a=lerp_angle(idle,projected.angle(),ready)
		dir=Vector2.from_angle(a)
		length*=lerpf(1.,projected.length(),ready)
		reach=extent+size
		support=grip-dir*(12. if style=="glaive" else 8.)
		tip=grip+dir*length
		live=smoothstep(release,contact,t)*(1.-smoothstep(contact+.055,finish+.04,t))

	stance(g,p,hip,aim,side,kick,step,load,metal)
	scarf(g,root-Vector2(0,6),side,drive,load,t,metal)
	# A hanging lantern counter-swings on the loose arm. With both hands
	# gripping the shaft it clips to the belt without a third arm.
	var wrist=offhand+Vector2(side*(-6.-drive*5.+load*3.),3.-load*6.+follow*4.)
	if two_hands:wrist=hip-Vector2(side*11,1)
	else:g.limb(offhand,wrist,metal,Vector2(-side*3,-2))
	var hook=wrist+Vector2(-side*(4.*drive-3.*load),12-4.*drive)
	g.line(wrist,hook-Vector2(0,7),g.HIGHLIGHT,2)
	g.spr("lantern",hook,.91)
	if maul and strike>.04 and strike<.99:
		var streak=tip+Vector2(-side*5,-21*(1.-strike))
		g.line(tip,streak,Color(edge,.42),13)
		g.line(tip,streak,g.WHITE,2)
	elif thrust:
		point_path(g,center+dir*7.,dir,tip,pulse,edge,big)
	elif live>.02:
		blade_path(g,center,axis,theta,spin,y_scale,reach,travel,live,edge,big,id)

	# Occlude the weapon with the helmet when the hands move behind it.
	var obscured=dir.y<-.28 and (back or absf(grip.x-root.x)<11.)
	if not obscured:armor(g,root,lean,head,side,back,col)
	var steel=metal.lightened(.32)
	if two_hands:
		g.limb(offhand,support,steel,Vector2(-side*3,5))
		if style in ["glaive","spear","fork"]:
			g.line(support-dir*6,grip,g.SHADOW,5)
			g.line(support-dir*6,grip,g.HIGHLIGHT,3)
	g.limb(shoulder,grip,steel,Vector2(2*side,4.-3.*drive))
	g.weapon(grip,a,length,id,side<0.)
	if two_hands:g.gauntlet(support,steel)
	g.gauntlet(grip,steel)
	if big and load>.14:
		var star=grip+dir*length*(.47+.42*wind)
		g.glint(star,load*4.,edge)
		for j in 3:
			var u=Vector2.from_angle(j*TAU/3.+wind*2.)
			g.diamond(tip+u*(19.-14.*wind),1,2,Color(edge,load))
	var hit=tip
	if not thrust and not maul:
		var projected=Vector2.from_angle(axis)*Vector2(1.,y_scale)
		hit=tip.lerp(center+projected*reach,smoothstep(contact,finish,t))
	discharge(g,hit,dir,id,edge,phase,heat,big)
	if obscured:armor(g,root,lean,head,side,back,col)
