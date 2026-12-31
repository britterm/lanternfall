extends "res://scripts/outfitter.gd"
var row_labels=[]
var panel_title=""
var panel_sub=""
var panel_hint=""
var menu_size=0
var journal_page=0
var preview=0
var map_zoom=1
var map_focus=Vector2.ZERO
var dragging=false
const ATLAS_CENTER=Vector2(433,166)

func clock_text(t):
	var n=ceili(maxf(0,t))
	return "%d:%02d"%[n/60,n%60]

func relic_card():
	var loot=Gear.TROPHIES[relic_shown]
	var title=ARMORS[loot[1]] if loot[0] else WEAPONS[loot[1]]
	box(0,0,640,360,Color("060514bc"))
	trim_frame(99,49,442,264)
	text("Miniboss defeated",320,64,GOLD,2,1)
	rule(124,87,392)
	for i in 16:
		var a=Vector2.from_angle(i*PI/8+time*.25)
		line(Vector2(320,138)+a*22,Vector2(320,138)+a*(41+7*sin(i+time*3)),Color("e4a15669"),2)
	spr("relic"+str(relic_shown),Vector2(320,174+2*sin(time*3)),1.6)
	text(QuestBook.RELICS[relic_shown],320,192,WHITE,2,1)
	text(QuestBook.BOONS[relic_shown]+"    /    Permanent",320,215,DIAMOND,1,1)
	rule(124,232,392)
	text("Rare gear sent to the armory",319,243,SILVER,1,1)
	text(title+"  +"+str(loot[2]),320,260,GOLD,1,1)
	if loot[0]:spr("suit%d_0"%loot[1],Vector2(155,276),1.)
	else:weapon(Vector2(146,272),-.83,43,loot[1])
	text("E   Continue",320,289,PAPER,1,1)
	hitboxes.append([Rect2(99,49,442,264),"advance"])

func fallen_screen():
	var elapsed=time-death_at
	box(0,0,640,360,Color("070410ea"))
	var c=Color("e75754")
	var p=Vector2(320,130)
	for j in range(12,0,-1):surface.draw_circle(p,10*j,Color(c,.025))
	for i in 53:
		var k=fposmod(elapsed*.17+i*.236,1.)
		var u=Vector2(sin(i*17.+time*.4)*k*190,-k*164+38)
		diamond(p+u,1,2.7,Color(c,(1.-k)*.9))
	surface.draw_set_transform(p+Vector2(-2,minf(elapsed*70,12)),1.24)
	spr("body%d_0"%stats.armor,Vector2(0,18),1.55,Color("aaa3af"))
	surface.draw_set_transform(Vector2.ZERO)
	weapon(p+Vector2(33,11),.34,52,stats.weapon)
	spr("lantern",p+Vector2(-44,25),1.6)
	if elapsed<1.2:flame(p+Vector2(-44,13),1.7-elapsed)
	text(death_site,320,45,GOLD,1,1)
	text("Lantern extinguished",320,70,Color("ff8471"),2,1)
	for a in [-1,1]:
		var gem=p+Vector2(91*a,20)
		line(gem,gem+Vector2(a*104,0),Color("843740"))
		diamond(gem,6,5,c)
		diamond(gem,2,3,WHITE)
	text(fail_reason,320,175,PAPER,1,1)
	text("Recover your pack",320,200,WHITE,1,1)
	text(clock_text(fallen.left),320,216,DIAMOND,2,1)
	text("Follow the blue sparks. Your wall torches still burn.",320,248,SILVER,1,1)
	frame(220,274,200,30,Color("4b1d30"),c)
	text("E   Rise again",320,285,WHITE,1,1)
	hitboxes.append([Rect2(220,274,200,30),"advance"])
	box(0,0,640,360,Color(c,.61*maxf(0,1.-elapsed*2.6)))

func hud():
	var n=max_hp()/2
	var span=maxi(122,45+n*15)
	frame(10,10,span,40,Color("151526e8"))
	diamond(Vector2(30,30),17,18,DUSK)
	spr(hero_frame(0),Vector2(30,47),.82)
	for i in n:
		var p=Vector2(57+i*15,29)
		spr("heart",p,1,Color.WHITE if hp>2*i+1 else (Color(.98,.52,.32) if hp==2*i+1 else Color(.26,.27,.42)))
		if hp==i*2+1:box(p.x,p.y-10,5,7,Color("16172abe"))
	spr("coin",Vector2(57,45))
	text(str(stats.gold),66,35,GOLD)
	spr("potion",Vector2(99,45))
	text(str(stats.potions),109,35,WHITE)
	box(12,52,span-4,14,Color("111325e8"))
	text("Space",17,55,DIAMOND if roll_cd<=0 else SILVER)
	var width_roll=span-59
	box(61,56,width_roll,6,DUSK)
	var filled=clampf(1.-roll_cd/roll_delay(),0,1)
	box(61,56,width_roll*filled,6,Color("42b6b4"))
	box(61,56,width_roll*filled,2,DIAMOND)
	for i in range(1,5):box(61+width_roll*i/5.,56,1,6,SHADOW)
	if area=="maze" and depth!=4:
		for i in 3:
			var p=Vector2(23+i*14,77)
			diamond(p,6,7,SHADOW)
			diamond(p,4,5,DIAMOND if i in st().wards else Color("655a7b"))
			diamond(p,2,3,WHITE if i in st().wards else DUSK)
		text("Wards",58,74,SILVER)
	var where=FLOORS[depth]
	match area:
		"hall":where="Hearth Hall"
		"passage":where="South Passage"
		"arena":where="Guardian's Keep"
		"vault":where=QuestBook.VAULTS[depth]
		"ante":where="Antechamber"
		"memorial":where="Archive"
	var w= maxi(123,measure(where)+48)
	frame(630-w,10,w,40,Color("151526e8"))
	text(DEPTH[depth],640-w,18,GOLD)
	text(where,621,18,WHITE,1,2)
	box(637-w,29,w-14,1,DUSK)
	spr("map",Vector2(646-w,46))
	text("M  Map",656-w,35,GOLD)
	text("Q  Journal",620,35,PAPER,1,2)
	hitboxes.append([Rect2(630-w,10,w/2,41),"map"])
	hitboxes.append([Rect2(630-w/2,10,w/2,41),"journal"])
	if area=="maze":
		var title=maze().location(Vector2i(hero.round()))
		if title!="":text(title,625,57,GOLD,1,2)
	if debug:text("F1  Playtest",625,71,DIAMOND,1,2)
	var list=[["E","Use"],["LMB","Attack"],["F+LMB","Heavy"],["RMB","Parry"],["Space","Roll"],["MMB","Torch"],["P","Portal"],["H","Tonic"]]
	var width=-13
	for z in list:width+=measure(z[0])+measure(z[1])+26
	var offset=320-width/2
	box(offset-11,331,width+23,23,Color("090a18e6"))
	var o=nearest()
	for z in list:
		var size=key(z[0],offset,336,z[0]=="E" and not o.is_empty())
		text(z[1],offset+size+5,339,SILVER)
		offset+=size+measure(z[1])+18
	if mode=="":
		close_button(583,304,"pause")
	if incoming<1.3 and mode=="":
		var p=screen_pos(hero)
		var at=p+Vector2(0,23 if p.y<260 else -63)
		var color=DIAMOND if incoming<=PARRY else GOLD if incoming<.56 else Color("ff795b")
		frame(at.x-65,at.y-6,130,25,Color("100d1ff5"),color)
		text("RMB   PARRY!" if incoming<=PARRY else "Incoming shot",at.x,at.y,color,1,1)
		box(at.x-56,at.y+11,112,4,DUSK)
		box(at.x-56,at.y+11,112*(1.-incoming/1.3),4,color.darkened(.22))
		box(at.x+56-112*PARRY/1.3,at.y+11,112*PARRY/1.3,4,DIAMOND)
		diamond(Vector2(at.x-56+112*(1.-incoming/1.3),at.y+13),3,5,WHITE)
		for side in [-1,1]:diamond(at+Vector2(55*side,3),4,4,color)
	elif not o.is_empty() and mode=="":
		var p=screen_pos(hero)
		var bw=measure(o[1])+34
		var x=clampf(p.x-bw/2,5,635-bw)
		var y=p.y-83 if p.y>142 else p.y+12
		frame(x,y,bw,20,Color("191523f5"))
		key("E",x+5,y+4,true)
		text(o[1],x+24,y+6,WHITE)
	if notice_for>0:toast(311)
	if guard_cd>0:
		var p=screen_pos(hero)
		box(p.x-12,p.y+4,24,3,SHADOW)
		box(p.x-12,p.y+4,24*(1-guard_cd/(.39 if 2 in stats.relics else .54)),2,DIAMOND)
	for e in enemies:
		if e.boss>=0 and planar(hero-e.p).length()<5.8:
			frame(216,5,208,38,Color("190f22"),HIGHLIGHT)
			var hue=DIAMOND if e.boss>=3 else Color("ff9878")
			for side in [-1,1]:
				var tip=Vector2(320+39*side,13)
				line(tip,tip+Vector2(side*50,0),Color(hue,.66))
				diamond(tip,4,4,hue)
				diamond(tip+Vector2(7*side,0),2,2,GOLD)
			text("MINIBOSS" if e.boss>=3 else "MAIN BOSS",320,9,hue,1,1)
			text(BOSSES[e.boss],320,20,GOLD,1,1)
			var fill=184.*e.hp/e.max
			box(227,28,186,10,SHADOW)
			box(228,29,184,8,Color("55253a"))
			box(228,29,fill,8,Color("c63743"))
			box(228,30,fill,3,Color("ff8056"))
			for i in range(1,8):box(228+i*23,29,1,8,Color("682538"))
			for sign_x in [-1,1]:
				var gem=Vector2(320+sign_x*102,32)
				for j in 3:
					var pt=gem+Vector2(5*j*sign_x,-j*4)
					line(pt,pt+Vector2(8*sign_x,-3),GOLD,2)
				diamond(gem,9,10,COPPER)
				diamond(gem,7,8,GOLD)
				diamond(gem,5,6,Color("ce3452") if not e.stun else DIAMOND)
				diamond(gem-Vector2(1,2),2,2,WHITE)
			if (e.wind>0 and e.move not in Beasts.SHOTS) or e.stun>0:
				var direct=e.move not in Beasts.SHOTS and e.move not in Beasts.CHARGES
				var cue=DIAMOND if e.stun>0 or (direct and e.wind<=PARRY) else GOLD
				var label="Stunned" if e.stun>0 else e.move.capitalize()
				frame(258,43,124,15,SHADOW)
				text(label,264,46,cue)
				box(320,49,57,4,EDGE)
				if e.stun>0:box(320,49,57*e.stun/1.08,4,DIAMOND)
				else:
					box(320,49,57*(1.-e.wind/e.wind_time),4,cue)
					if direct:box(377-57*PARRY/e.wind_time,49,57*PARRY/e.wind_time,4,DIAMOND)
	if burn>=0:
		frame(218,10,204,27,Color("391824"),FIRE)
		text("North gate",232,20,GOLD)
		text(clock_text(BURN_TIME-burn),409,16,WHITE,2,2)
		box(221,39,198*(1-burn/BURN_TIME),2,FIRE)
	if not fallen.is_empty():
		frame(11,90,100,20)
		text("Pack  "+clock_text(fallen.left),18,96,DIAMOND)

func toast(y):
	var w=measure(notice)+20
	box(320-w/2,y-4,w,17,Color("090b1bef"))
	text(notice,320,y,GOLD,1,1)

func dialogue():
	box(0,0,640,360,Color("07081848"))
	trim_frame(72,231,496,108)
	var x=91
	if portrait>=0:
		frame(88,248,72,74,DUSK)
		spr("npc"+str(portrait),Vector2(124,317),1.9)
		x=177
	text(speaker,x,249,GOLD,2)
	wrap_text(dialog[0],x,274,547-x)
	text("E   "+("Continue" if dialog.size()>1 else "Close")+"  >",545,318,DIAMOND,1,2)
	hitboxes.append([Rect2(72,231,496,108),"advance"])

func objective():
	if stats.won:return "You escaped the Dark Woods."
	if burn>=0:return "Reach the north gate before the forest burns."
	if area=="ante":return "Try the northern lock with the skeleton key."
	if area=="memorial":return "Inspect the tapestry on the north wall."
	if area=="vault" and depth==1 and 1 in stats.relics and not stats.bone_key:return "Pick up the skeleton key in the center."
	if area=="vault":return "Defeat the keeper for the "+QuestBook.RELICS[depth]+"." if depth not in stats.relics else "Return through the south door."
	if depth==4:return "Slay Cinderheart in the central clearing."
	if stats.key:return "Use the Warden's key on the north gate."
	if area=="arena":return "Open the reward chest." if st().boss else "Parry the guardian when the warning turns teal."
	if area=="hall":
		if stats.north:return "Take the north gate or a lit doorway to a known floor."
		return "Take the southern door. Search for the Warden's key."
	if st().wards.size()<3:return "Light the three crystal wards, then find the far gate."
	return "The far gate is open. Seek the southern rim."

func journal():
	trim_frame(53,15,534,330)
	spr("map",Vector2(82,49),1.65)
	close_button(521,28)
	text("Journal",105,31,GOLD,2)
	text(DEPTH[depth]+"   /   "+FLOORS[depth],506,36,DIAMOND,1,2)
	rule(73,56,494)
	text("The ascent",75,69,GOLD)
	wrap_text(objective(),75,84,480)
	var quests=QuestBook.active(self)
	var y=108
	if quests.is_empty():text("Talk to a traveler with a gold ! to discover a quest.",75,y,SILVER)
	journal_page=mini(journal_page,maxi(0,(quests.size()-1)/5))
	var offset=journal_page*5
	for i in range(offset,mini(quests.size(),offset+5)):
		var q=quests[i]
		box(68,y-2,502,22,Color("20323f" if tracked==q.id else "1b1d30" if i%2 else "151629"))
		hitboxes.append([Rect2(68,y-2,502,22),"track"+str(q.id)])
		text(q.title,75,y,DIAMOND if tracked==q.id else GOLD)
		text(DEPTH[q.level]+"  /  "+q.where,235,y,PAPER)
		text(q.desc,75,y+11,SILVER)
		y+=24
	if quests.size()>5:text("Left / Right    %d of %d"%( [journal_page+1,ceili(quests.size()/5.)] ),565,228,GOLD,1,2)
	rule(72,242,494)
	text(WEAPONS[stats.weapon]+"    /    "+ARMORS[stats.armor],75,255,GOLD)
	text("%d attack    %d armor    %d ore    %d amber    %d tonics"%[power(),defense(),stats.ore,stats.gems,stats.potions],75,271)
	var charms=[]
	for id in stats.relics:charms.append(QuestBook.RELICS[id])
	text("Relics   "+(",  ".join(charms) if charms else "None yet"),75,287,DIAMOND)
	text("Run %d     /     Floor time  %s"%[stats.seed,clock_text(st().get("elapsed",0.0))],75,321,SILVER)
	text("Click a quest to locate it     M   Map     Q   Close",565,321,DIAMOND,1,2)

func map_player(m):
	if map_index!=depth:return Vector2(m.start)
	if area in ["ante","memorial"]:return Vector2(Maze.VEIL)
	if area=="maze":return hero
	if area=="arena":return Vector2(m.end)
	if area=="vault":return Vector2(m.secret)
	return Vector2(m.start)

func set_floor_map(id):
	map_index=id
	map_zoom=1
	map_focus=Vector2.ZERO
	dragging=false

func zoom_by(step):
	var m=layouts[map_index]
	if map_zoom==1 and step>0:
		map_focus=map_player(m)
		for q in QuestBook.active(self):
			if q.id==tracked and q.level==map_index and q.goal!=null and q.where not in ["Hearth Hall","South Passage"]:
				map_focus=Vector2(q.goal)
	map_zoom=clampi(map_zoom+step,1,4)
	if map_zoom==1:map_focus=Vector2.ZERO

func map_pos(m,n):
	var v=Vector2(n)-map_focus
	var offset=(Vector2(v.x-v.y,v.x+v.y)*92.0*map_zoom/m.radius).round()
	if map_zoom>1 and offset.length_squared()>124*124:return Vector2(-500,-500)
	return ATLAS_CENTER+offset

func map_icon(m,n,icon):
	var p=map_pos(m,n)
	overlay.draw_circle(p,7,SHADOW)
	spr(icon,p+Vector2(0,7))

func pulse(p):
	var wave=.5+.5*sin(time*4)
	for i in range(4,0,-1):
		overlay.draw_circle(p,i*3.1+wave*2,Color(1,.24,.45,.15))
	overlay.draw_arc(p,9+wave*3,0,TAU,32,Color("ff92ad"),1)
	overlay.draw_circle(p,5,Color("ff437c"))
	overlay.draw_circle(p,2.5,WHITE)

func choose_quest(id):
	tracked=-1 if tracked==id else id
	set_floor_map(depth)
	for q in QuestBook.active(self):
		if q.id==tracked and q.level<=stats.top:set_floor_map(q.level)
	sfx.play("click")

func cycle_quest(dir):
	var ids=[-1]
	for q in QuestBook.active(self):ids.append(q.id)
	if ids.size()==1:return
	choose_quest(ids[posmod(maxi(0,ids.find(tracked))+dir,ids.size())])

func quest_marker(q):
	if q.is_empty() or q.level!=map_index or q.goal==null:return
	if q.where in ["South Passage","Hearth Hall"]:
		# Zoom the hall or passage into the floor map for precise hand-ins.
		frame(321,83,224,155,Color("101122"))
		text(q.where,433,95,GOLD,1,1)
		if q.where=="Hearth Hall":
			overlay.draw_texture_rect(HALL,Rect2(333,108,200,113),false)
			overlay.draw_texture_rect(preload("res://art/hall_front.png"),Rect2(333,108,200,113),false)
			var p=Vector2(333,108)+q.goal*.3125
			spr("npc"+str(q.id),p,.55)
			pulse(p)
		else:
			overlay.draw_texture_rect(preload("res://art/passage.png"),Rect2(333,108,200,113),false)
			var p=Vector2(333,108)+q.goal*.3125
			spr("npc2",p,.55)
			pulse(p)
		text("P   Open a portal from the maze",433,223,WHITE,1,1)
	else:
		var m=layouts[map_index]
		var pin=map_pos(m,q.goal)
		var player=map_pos(m,map_player(m))
		if map_index==depth and pin.x>0 and area not in ["hall","passage"] and player.distance_to(pin)<15:
			var offset=Vector2(18 if pin.x<433 else -18,10 if pin.y<166 else -10)
			line(pin,player+offset,Color("ff648e"),1)
			pin=player+offset
		pulse(pin)

func map_page():
	trim_frame(10,9,620,342)
	frame(20,18,218,323,Color("19192c"),COPPER)
	spr("map",Vector2(43,47),1.75)
	text("Torch map",63,29,GOLD,2)
	close_button(183,26)
	rule(34,51,189)
	for i in 5:
		var id=4-i
		var y=62+i*16
		if id<=stats.top and Rect2(27,y-3,204,15).has_point(get_viewport().get_mouse_position()):box(27,y-3,204,15,DUSK)
		if map_index==id:
			box(27,y-3,204,14,Color("393146"))
			box(27,y-3,2,14,GOLD)
			diamond(Vector2(205,y+4),4,4,DIAMOND)
		if id<=stats.top:
			spr(["geode","bones","fern","throne","shrooms"][id],Vector2(41,y+10),.31)
		else:diamond(Vector2(41,y+4),3,4,EDGE)
		text(DEPTH[id],56,y,DIAMOND if id==depth else SILVER)
		text(FLOORS[id] if id<=stats.top else "Undiscovered",85,y,WHITE if id<=stats.top else INACTIVE)
		if id<=stats.top:
			hitboxes.append([Rect2(27,y-3,204,15),"floor"+str(id)])
			if stages[id].done:text("*",219,y,GOLD)
	rule(34,144,189)
	text("Quests",35,155,GOLD)
	for sign_x in [-1,1]:
		var x=192+19*sign_x
		var hot=button_at(Rect2(x-13,151,26,15),"prev" if sign_x<0 else "next")
		for j in [-1,1]:line(Vector2(x+3*sign_x,158),Vector2(x-2*sign_x,158+j*4),WHITE if hot else GOLD,2)
	var list=QuestBook.active(self)
	var idx=-1
	var focus={}
	for i in list.size():
		if tracked==list[i].id:
			focus=list[i]
			idx=i
	var base=clampi(idx-1,0,maxi(0,list.size()-4))
	if not list.size():wrap_text("Talk to travelers to discover side quests.",35,177,176,1,SILVER)
	for i in range(base,mini(base+4,list.size())):
		var q=list[i]
		var y=174+(i-base)*14
		if Rect2(27,y-3,204,14).has_point(get_viewport().get_mouse_position()):box(27,y-3,204,13,DUSK)
		if i==idx:
			box(27,y-3,204,13,Color("42283d"))
			overlay.draw_circle(Vector2(34,y+3),3,Color("ff648e"))
		text(q.title,42,y,WHITE if idx==i else SILVER)
		text(DEPTH[q.level],222,y,GOLD,1,2)
		hitboxes.append([Rect2(27,y-3,204,14),"quest"+str(q.id)])
	rule(34,233,189)
	if focus.is_empty():wrap_text("Click a quest or use Left and Right to track its goal.",35,246,185,1,SILVER)
	else:
		text(DEPTH[focus.level]+"   /   "+focus.where,35,243,Color("ff94ad"))
		wrap_text(focus.desc,35,257,187,1,WHITE,11)
	text("Up / Down   Browse floors",35,300,SILVER)
	text("Portals sealed by fire" if burn>=0 else "P   Portal from the maze",35,319,FIRE if burn>=0 else GOLD)
	var m=layouts[map_index]
	var state=stages[map_index]
	var wide=137.*map_zoom/m.radius
	var ctr=Vector2(433,166)
	var palette=[Color("a68fc5"),Color("d0af75"),Color("8bba89"),Color("c9897e"),Color("95c891")]
	var tint=palette[map_index]
	text(DEPTH[map_index],257,27,tint,2)
	var progress=float(m.revealed.size())/m.tiles.size()
	box(555,54,53,4,SHADOW)
	box(555,54,53*progress,3,tint)
	for sign_x in [-1,1]:
		var x=sign_x*16+283
		var hot=button_at(Rect2(x-12,273,24,20),"in" if sign_x>0 else "out")
		box(x-5,282,10,2,WHITE if hot else GOLD)
		if sign_x>0:box(x-1,278,2,10,WHITE if hot else GOLD)
	text(str(map_zoom)+"x",283,300,DIAMOND,1,1)
	if button_at(Rect2(546,275,61,19),"center"):text("Recenter",576,281,WHITE,1,1)
	else:text("Recenter",576,281,GOLD,1,1)
	text("Drag to pan" if map_zoom>1 else "Wheel zoom",577,300,SILVER,1,1)
	text("%d torches"%m.torches.size(),606,27,GOLD,1,2)
	text("%d%% charted"%roundi(100.*m.revealed.size()/m.tiles.size()),606,41,SILVER,1,2)
	overlay.draw_circle(ctr,139,tint.darkened(.89))
	for i in range(-5,6):
		var rad=sqrt(132*132-i*i*576)
		line(ctr+Vector2(-rad,24*i),ctr+Vector2(rad,24*i),Color(tint,.085))
		line(ctr+Vector2(24*i,-rad),ctr+Vector2(24*i,rad),Color(tint,.085))
	for i in 8:
		var v=Vector2.from_angle(i*PI/4)
		var tip=ctr+v*(125 if i%2==0 else 91)
		overlay.draw_colored_polygon([ctr+v.orthogonal()*11,tip,ctr],Color(tint,.1))
		overlay.draw_colored_polygon([ctr-v.orthogonal()*11,tip,ctr],Color(tint,.05))
		diamond(ctr+v*138,4,4,GOLD)
	for r in [47,94,136,140]:overlay.draw_arc(ctr,r,0,TAU,120,EDGE if r>=136 else Color("1f2034"),1)
	for side in [-1,1]:
		var star=ctr+Vector2(136*side,-89)
		glint(star,5,tint)
		for i in 4:diamond(star+Vector2(side*(i%2*6+11),6*i),1,2 if i==1 else 1,Color(tint,.55))
	for i in 48:
		var dir=Vector2.from_angle(i*TAU/48)
		line(ctr+dir*135,ctr+dir*(126 if i%3==0 else 132),EDGE)
	text("N",433,16,GOLD,1,1)
	text("W",282,162,GOLD,1,1)
	text("E",584,162,GOLD,1,1)
	text("S",433,309,GOLD,1,1)
	for p in m.seen:
		if p in m.tiles:continue
		var pt=map_pos(m,p)
		if pt.x<0:continue
		if p in m.terrain:diamond(pt,wide,wide,Color("316085") if m.terrain[p]=="river" else SHADOW)
		else:diamond(pt,wide,wide,tint.darkened(.72))
	for p in m.revealed:
		if map_index==1 and p.x<=Maze.VEIL.x and not stats.archive:continue
		var pt=map_pos(m,p)
		if pt.x<0:continue
		var tile_color=tint.darkened(.23+.04*(absi(hash(p))%4))
		diamond(pt,wide,wide,tile_color if p not in m.bridges else GOLD)
		if p in m.bridges:box(pt.x-1,pt.y-2,2,4,COPPER)
		if map_zoom>1:
			box(pt.x-1,pt.y-1,2,2,Color("ffffff38"))
			if p in m.furniture:diamond(pt,2,2,tint.darkened(.5))
		for dir in [Vector2i.UP,Vector2i.LEFT]:
			if p+dir not in m.tiles:line(pt+Vector2(0,-wide),pt+Vector2(wide*(-dir.y+dir.x),0),tint)
	for wall in m.torches:
		var pt=map_pos(m,m.mount_center(wall))
		if map_zoom>1:spr("flame1",pt+Vector2(0,3),.43)
		else:diamond(pt,3,3,Color("a24b2e"))
		box(pt.x-1,pt.y-1,3,3,GOLD)
	for i in m.loot.size():
		if i not in state.chests and m.loot[i] in m.seen:map_icon(m,m.loot[i],"cache0")
	for i in m.seals.size():map_icon(m,m.seals[i],"crystal1" if i in state.wards else "crystal0")
	map_icon(m,m.start,"doorpin1")
	map_icon(m,m.end,"doorpin0")
	if map_index==4 and not state.boss:spr("flame1",map_pos(m,Vector2i.ZERO)+Vector2(0,7),.7)
	for pack in packs():
		if pack.level==map_index:spr("pack",map_pos(m,pack.pos)+Vector2(0,7),.52)
	if not stats.portal.is_empty() and stats.portal.level==map_index:
		var portal_point=map_pos(m,stats.portal.pos)
		overlay.draw_arc(portal_point,9,0,TAU,24,DIAMOND,2)
		text("P",portal_point.x,portal_point.y-4,DIAMOND,1,1)
	if depth==map_index and area not in ["hall","passage"]:
		var p=map_pos(m,map_player(m))
		overlay.draw_circle(p,11,SHADOW)
		overlay.draw_arc(p,12+sin(time*4),0,TAU,24,DIAMOND,2)
		spr(hero_frame(0),p+Vector2(0,11),.58)
	elif area in ["hall","passage"] and map_index==0:
		spr(hero_frame(0),Vector2(267,73),.6)
		text("Hall" if area=="hall" else "Passage",282,58,DIAMOND)
	quest_marker(focus)
	for item in [[263,"cache0","Chest"],[321,"crystal0","Ward"],[377,"doorpin1","Entry"],[433,"doorpin0","Exit"]]:
		spr(item[1],Vector2(item[0],336))
		text(item[2],item[0]+11,326,SILVER)
	overlay.draw_circle(Vector2(485,329),4,Color("ff648e"))
	text("Goal",496,326,SILVER)
	spr(hero_frame(0),Vector2(545,339),.46)
	text("You",557,326,SILVER)

func menus():
	panel_hint="Up / Down   Choose      E   Confirm      Esc   Back"
	panel_sub=""
	row_labels=[]
	match mode:
		"debug":
			panel_title="Playtest"
			panel_hint="M  Sound test     1-5  Secret rooms      E  Start"
			panel_sub="Temporary run   /   Your normal save stays safe"
			row_labels=["Hearth Hall","B4    Deep Caverns","B3    Ancient Ruins","B2    The Rootbound","B1    Ancient Castle","Sky   Dark Woods","Boss   /   Iron Warden","Boss   /   Briar King","Boss   /   Cinderheart","Forest escape","Secret tapestry"]
		"pause":
			panel_title="Lanternfall"
			panel_sub="Run %d    /    %s    /    %s"%[stats.seed,FLOORS[depth],clock_text(age)]
			row_labels=["Resume","Torch map","Journal","Controls","Sound effects|"+("Off" if sfx.muted else "On"),"Music   /   "+sfx.TITLES[maxi(0,sfx.current)]+"|"+sfx.VOLUME_LABEL[sfx.music_level],"Soundtrack|"+sfx.style_name(),"Light audio|"+("On" if sfx.light_audio else "Off"),"New run"]
			if debug:row_labels.append("Playtest menu")
		"confirm":
			panel_title="Begin again?"
			panel_sub="A new maze will replace this run and its progress."
			row_labels=["Keep playing","Start new run"]
		"dead":
			panel_title="Fallen"
			panel_sub=fail_reason
			row_labels=["Restart floor|"+clock_text(fallen.left)+" to recover"]
			panel_hint="Follow the teal marker to your pack.   E   Restart"
	menu_size=row_labels.size()

func stage_selector():
	trim_frame(20,12,600,336)
	text("Playtest",45,29,GOLD,2)
	text("Temporary run   /   Your normal save stays safe",592,34,SILVER,1,2)
	rule(44,56,552)
	frame(40,67,238,233,PANEL,COPPER)
	for i in menu_size:
		var y=75+20*i
		if i==selected:
			box(46,y-3,226,18,Color("40334a"))
			box(46,y-3,3,18,GOLD)
			diamond(Vector2(59,y+5),4,4,GOLD)
		text(row_labels[i],72,y+1,WHITE if i==selected else SILVER)
		hitboxes.append([Rect2(46,y-3,226,20),i])
	frame(290,67,308,233,PANEL,COPPER)
	var art=HALL if not selected else VAULT_ART[mini(4,selected-1)]
	var rect=Rect2(303,80,282,159)
	overlay.draw_texture_rect(art,rect,false)
	if selected==10:
		overlay.draw_texture_rect(ARCHIVE,rect,false)
		spr("tapestry",Vector2(444,160),.6)
	elif selected==0:
		overlay.draw_texture_rect(preload("res://art/hall_front.png"),rect,false)
		spr(hero_frame(0),Vector2(444,175),.92)
	elif selected>=6 and selected<9:
		spr("keeper"+str(selected-6),Vector2(444,215),1.18)
	elif selected==9:
		for i in range(-3,4):flame(Vector2(444+25*i,202-abs(i)*9),2.,i)
	else:
		for i in 4:
			spr("mob"+str(Beasts.GROUPS[selected-1][i])+"0",Vector2(349+63*i,189+9*(i%2)),1.)
	var label="Hearth Hall" if selected==0 else FLOORS[selected-1] if selected<=5 else BOSSES[selected-6] if selected<=8 else "Secret tapestry" if selected==10 else "North gate"
	text(label,444,251,GOLD,2,1)
	text("E   Start     /     M   Sound test",444,280,DIAMOND,1,1)
	hitboxes.append([Rect2(290,67,308,233),"advance"])
	rule(44,310,552)
	text("1-5   Minibosses      G   Gear      R   Ranged practice      T   Tapestry",320,323,PAPER,1,1)

func pause_page():
	trim_frame(36,14,568,332)
	for i in 35:box(46,24+i,548,1,Color("273454").lerp(Color("101121"),i/34.))
	surface.draw_texture_rect(preload("res://art/logo.png"),Rect2(55,13,155,49),false)
	text("Paused",240,33,GOLD,2)
	text("Run %d    /    %s"%[stats.seed,clock_text(age)],522,37,SILVER,1,2)
	close_button(538,30)
	rule(54,60,532)
	frame(51,71,207,236,Color("19192b"),COPPER)
	var art=HALL if area=="hall" else ARCHIVE if area=="memorial" else ANTE if area=="ante" else VAULT_ART[depth]
	surface.draw_texture_rect(art,Rect2(55,75,199,113),false,Color("938fa8"))
	box(55,75,199,18,Color("090a18df"))
	text(DEPTH[depth]+"   /   "+("Hearth Hall" if area=="hall" else FLOORS[depth]),154,80,GOLD,1,1)
	wardrobe(Vector2(151,176),1.93)
	box(55,187,199,2,COPPER)
	text(WEAPONS[stats.weapon],63,197,PAPER)
	text("%d ATK"%power(),246,197,GOLD,1,2)
	text(ARMORS[stats.armor],63,211,PAPER)
	text("%d DEF"%defense(),246,211,DIAMOND,1,2)
	rule(64,228,181)
	for i in 5:
		var p=Vector2(83+i*36,248)
		diamond(p,15,16,COPPER)
		diamond(p,14,15,SHADOW)
		spr("relic%d"%i,p+Vector2(0,12),.48,Color.WHITE if i in stats.relics else Color("534558"))
	wrap_text(objective(),64,268,183,1,WHITE,11)
	frame(268,71,321,236,Color("161626"),COPPER)
	for i in menu_size:
		var y=78+22*i
		var entry=row_labels[i].split("|")
		var hot=i==selected
		var ink=FIRE if i==8 else DIAMOND if i in [4,5,6,7] else GOLD
		if hot:
			box(275,y,307,21,Color("323452"))
			box(275,y,3,21,ink)
			for j in [0,20]:box(278,y+j,304,1,Color(ink,.42))
		elif i%2==1:box(275,y,307,21,Color("1d1d32"))
		var at=Vector2(291,y+10)
		if i in [4,5,6,7]:
			for j in 5:
				var h=2+absi(roundi(sin(time*5+j+i)*4)) if hot else [2,4,6,3,2][j]
				box(at.x-7+3*j,at.y-h,2,2*h,ink if hot else INACTIVE)
		elif i==1:spr("map",at+Vector2(0,7))
		elif i==2:spr("pack",at+Vector2(0,8),.55)
		else:
			diamond(at,6,7,COPPER)
			diamond(at,4,5,ink if hot else INACTIVE)
			diamond(at,2,3,WHITE if hot else SHADOW)
		text(entry[0],307,y+6,WHITE if hot else FIRE if i==8 else PAPER)
		if entry.size()>1:text(entry[1],571,y+6,ink,1,2)
		elif hot:text(">",571,y+6,ink,1,2)
		hitboxes.append([Rect2(275,y,307,22),i])
	rule(54,315,532)
	text("Click or press E to choose      /      Esc to resume",320,325,SILVER,1,1)

func draw_menu():
	menus()
	if mode=="pause":
		pause_page()
		return
	if mode=="debug":
		stage_selector()
		return
	var h=126+menu_size*21
	var y=180-h/2
	trim_frame(123,y,394,h)
	for i in range(0,menu_size,2):box(141,y+68+i*21,358,19,Color("1b1b31"))
	text(panel_title,320,y+16,GOLD,2,1)
	text(panel_sub,320,y+41,PAPER,1,1)
	rule(144,y+60,352)
	for i in menu_size:
		var a=y+73+i*21
		var parts=row_labels[i].split("|")
		if i==selected:
			box(141,a-5,358,19,Color("3b3243"))
			box(141,a-5,2,19,HIGHLIGHT)
			diamond(Vector2(151,a+4),5,6,GOLD)
			diamond(Vector2(151,a+4),2,3,DIAMOND)
			for j in [0,1]:box(143,a-5+j*18,352,1,COPPER)
		hitboxes.append([Rect2(141,a-5,358,20),i])
		text(parts[0],165,a,WHITE if i==selected else SILVER)
		if parts.size()>1:text(parts[1],486,a,DIAMOND if parts[1]=="Equipped" else GOLD,1,2)
	text(panel_hint,320,y+h-22,SILVER,1,1)
	if notice_for>0:toast(340)

func confirm_item():
	match mode:
		"talk":
			dialog.pop_front()
			if dialog.is_empty():set_mode("")
			else:relic_shown=-1
		"shop","armory":transaction()
		"pause":
			match selected:
				0:set_mode("")
				1:open_map()
				2:set_mode("journal")
				3:set_mode("controls")
				4:
					sfx.muted=not sfx.muted
					save_game()
				5:
					sfx.music_level=(sfx.music_level+1)%sfx.MIX.size()
					save_game()
				6:
					sfx.toggle_style()
					save_game()
				7:
					sfx.light_audio=not sfx.light_audio
					save_game()
				8:set_mode("confirm")
				9:set_mode("debug")
		"confirm":
			if selected==1:new_run()
			else:set_mode("pause")
		"debug":
			match selected:
				0:seed_debug(0,"hall")
				6:seed_debug(0,"boss")
				7:seed_debug(2,"boss")
				8:seed_debug(4,"boss")
				9:seed_debug(4,"fire")
				10:seed_debug(1,"tribute")
				_:seed_debug(selected-1)
		"dead","journal","controls":set_mode("")
		"win":new_run()

func controls():
	trim_frame(95,31,450,298)
	close_button(479,45)
	text("Controls",320,49,GOLD,2,1)
	rule(118,75,404)
	var rows=[
		["WASD / Arrows","Move. Use pairs of keys for diagonal paths."],
		["E / Enter","Talk, open a chest, use a door or confirm."],
		["Left click","Slash toward the cursor. J auto-aims."],
		["F + left click","Heavy attack. K auto-aims."],
		["Right click / I","Parry when the cue turns teal."],
		["Space","Roll in your direction of movement."],
		["H","Drink a tonic to restore health."],
		["Middle click / L","Mount a torch on a wall or tree."],
		["Shift","Hold to sprint."],
		["P","Portal to hall. E at the center returns."],
		["M","Arrows browse. Wheel zooms. Drag to pan."],
		["Q","Quests, objectives and equipment."],
		["Esc","Pause and save. Close a menu."]]
	for i in rows.size():
		if i%2==0:box(109,83+16*i,422,15,Color("1c1f35"))
		text(rows[i][0],117,86+16*i,GOLD)
		text(rows[i][1],235,86+16*i,WHITE)
	button_at(Rect2(270,298,100,20),"close")
	text("E   Close",320,304,DIAMOND,1,1)

func draw_ui():
	surface=overlay
	if burn>=0:draw_ash()
	hitboxes.clear()
	if mode=="dead":
		fallen_screen()
		return
	var shade=smoothstep(0.,.6,transition)
	if area=="maze" and depth==1 and hero.x<Maze.VEIL.x:shade=maxf(shade,smoothstep(0.,1.15,Maze.VEIL.x-hero.x))
	if shade>0:box(0,0,640,360,Color("070817",shade))
	if changing>0 and mode=="":
		var pulse=sin(PI*changing/1.45)
		box(0,0,640,40*pulse,SHADOW)
		box(0,360-40*pulse,640,40*pulse,SHADOW)
		text("The disguise breaks",320,307,Color("ff9ccc"),2,1)
		return
	if mode=="win":
		surface.draw_texture(preload("res://art/dawn.png"),Vector2.ZERO)
		for i in 7:
			var p=Vector2(fmod(120+i*63+time*9,640),85+i*6+sin(i+time)*5)
			var wing=Vector2(4,round(sin(time*5+i)*2))
			line(p,p+wing,PANEL)
			line(p,p+Vector2(-wing.x,wing.y),PANEL)
		spr(hero_frame(4),Vector2(320,248),1.5)
		text("Dawn at last",320,265,GOLD,2,1)
		text("%d monsters    /    %d chests    /    %s"%[stats.kills,stats.chests,clock_text(age)],320,294,PAPER,1,1)
		text("Enter   New journey",320,326,DIAMOND,1,1)
		hitboxes.append([Rect2(239,316,162,26),"advance"])
		return
	if mode=="":hud()
	if mode=="talk":
		if relic_shown>=0:relic_card()
		else:dialogue()
	elif mode!="":
		box(0,0,640,360,Color("060718b4"))
		match mode:
			"shop","armory":counter()
			"map":map_page()
			"journal":journal()
			"controls":controls()
			"listen":sound_test()
			_:draw_menu()

func open_map():
	set_mode("map")
	set_floor_map(depth)

func navigate(key_code):
	if changing>0 and mode=="":return
	if mode=="debug" and debug and key_code==KEY_T:
		seed_debug(1,"tribute")
		return
	if mode=="debug" and debug and key_code in [KEY_G,KEY_R]:
		if key_code==KEY_G:seed_debug(4,"armory")
		else:seed_debug(0,"range")
		return
	if mode=="debug" and debug and key_code==KEY_M:
		open_sound_test(maxi(0,sfx.current))
		return
	if mode=="listen":
		match key_code:
			KEY_ESCAPE,KEY_M:set_mode("debug")
			KEY_W,KEY_UP:selected=posmod(selected-1,Sound.TITLES.size())
			KEY_S,KEY_DOWN:selected=(selected+1)%Sound.TITLES.size()
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D:sfx.toggle_style()
			KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:play_preview(selected)
		return
	if mode=="debug" and debug and key_code>=KEY_1 and key_code<=KEY_5:
		seed_debug(key_code-KEY_1,"secret")
		return
	if key_code==KEY_ESCAPE:
		if mode=="": 
			save_game()
			set_mode("pause")
		elif mode not in ["win","dead"]:set_mode("")
		return
	if mode=="map":
		match key_code:
			KEY_UP,KEY_W:set_floor_map(mini(stats.top,map_index+1))
			KEY_EQUAL,KEY_PLUS:zoom_by(1)
			KEY_MINUS:zoom_by(-1)
			KEY_DOWN,KEY_S:set_floor_map(maxi(0,map_index-1))
			KEY_M:set_mode("")
			KEY_LEFT,KEY_A:cycle_quest(-1)
			KEY_RIGHT,KEY_D,KEY_TAB:cycle_quest(1)
			KEY_E,KEY_ENTER,KEY_KP_ENTER:set_mode("")
		return
	if mode in ["shop","armory"]:
		match key_code:
			KEY_W,KEY_UP:browse_item(-1)
			KEY_S,KEY_DOWN:browse_item(1)
			KEY_LEFT,KEY_A:browse(tab-1)
			KEY_RIGHT,KEY_D,KEY_TAB:browse(tab+1)
			KEY_ENTER,KEY_E,KEY_KP_ENTER,KEY_SPACE:transaction()
		return
	if mode=="journal" and key_code in [KEY_LEFT,KEY_RIGHT,KEY_M]:
		if key_code==KEY_M:open_map()
		else:journal_page=posmod(journal_page+(1 if key_code==KEY_RIGHT else -1),maxi(1,ceili(QuestBook.active(self).size()/5.)))
		return
	if mode=="journal" and key_code==KEY_Q:
		set_mode("")
		return
	if mode!="":
		menus()
		if key_code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			sfx.play("click")
			confirm_item()
		elif menu_size>0:
			if key_code in [KEY_W,KEY_UP]:selected=posmod(selected-1,menu_size)
			if key_code in [KEY_S,KEY_DOWN]:selected=(selected+1)%menu_size
		return
	match key_code:
		KEY_E,KEY_ENTER,KEY_KP_ENTER:interact()
		KEY_J:attack(false)
		KEY_K:attack(true)
		KEY_SPACE:dodge()
		KEY_I:parry()
		KEY_L:place_light()
		KEY_P:portal()
		KEY_H:potion()
		KEY_M:open_map()
		KEY_Q:
			journal_page=0
			set_mode("journal")
		KEY_F1:
			if debug:set_mode("debug")

func mouse_input(event):
	if changing>0 and mode=="":return
	var click=event is InputEventMouseButton and event.pressed
	if mode=="map":
		if event is InputEventMouseMotion and dragging:
			var dp=event.relative
			var m=layouts[map_index]
			map_focus=(map_focus-Vector2(dp.x+dp.y,dp.y-dp.x)*m.radius/(184.*map_zoom)).limit_length(m.radius)
			return
		if event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_LEFT:
				dragging=click and map_zoom>1 and event.position.distance_to(ATLAS_CENTER)<137
			if click and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				zoom_by(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
				return
	if click and mode in ["shop","armory"] and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		browse_item(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		return
	if click and event.button_index!=MOUSE_BUTTON_LEFT:
		if mode=="":
			if event.button_index==MOUSE_BUTTON_RIGHT:parry()
			if event.button_index==MOUSE_BUTTON_MIDDLE:place_light()
		return
	for b in hitboxes:
		if not b[0].has_point(event.position):continue
		var cmd=b[1]
		if cmd is int:
			selected=cmd
			if click:confirm_item()
		elif click:
			if cmd=="pause":navigate(KEY_ESCAPE)
			elif cmd=="close":set_mode("")
			elif cmd.begins_with("tab"):browse(int(cmd.right(1)))
			elif cmd.begins_with("pick"):selected=int(cmd.substr(4))
			elif cmd=="act":transaction()
			elif cmd=="seek":
				var ratio=clampf((event.position.x-325.)/252.,0.,.999)
				sfx.seek(ratio*sfx.duration(preview))
			elif cmd.begins_with("listen"):
				selected=int(cmd.substr(6))
				play_preview(selected)
			elif cmd=="style":sfx.toggle_style()
			elif cmd=="back":set_mode("debug")
			elif cmd.begins_with("floor"):set_floor_map(int(cmd.right(1)))
			elif cmd=="in":zoom_by(1)
			elif cmd=="out":zoom_by(-1)
			elif cmd=="center":
				if map_zoom==1:map_zoom=2
				map_focus=map_player(layouts[map_index])
			elif cmd.begins_with("track"):
				open_map()
				tracked=-1
				choose_quest(int(cmd.substr(5)))
			elif cmd.begins_with("quest"):choose_quest(int(cmd.substr(5)))
			elif cmd=="prev":cycle_quest(-1)
			elif cmd=="next":cycle_quest(1)
			elif cmd=="advance":confirm_item()
			elif mode=="":
				if cmd=="map":open_map()
				elif cmd=="journal":set_mode("journal")
		return
	if click and mode=="":
		attack(Input.is_key_pressed(KEY_F),event.position)

# A/B the same passage without having to keep an encounter alive.
func open_sound_test(track):
	set_mode("listen")
	selected=track
	preview=track
	if sfx.music_level==0:sfx.music_level=2

func play_preview(track):
	if track==preview:sfx.seek(0.)
	preview=track

func sound_test():
	frame(20,12,600,335,Color("101121"))
	text("Sound test",42,27,GOLD,2)
	text("Esc   Back",596,32,SILVER,1,2)
	hitboxes.append([Rect2(524,20,81,25),"back"])
	rule(41,54,556)
	for i in Sound.TITLES.size():
		var y=67+17*i
		if i==selected:
			box(35,y-4,254,16,Color("3f3044"))
			box(35,y-4,2,16,GOLD)
		text("%02d"%(i+1),45,y,GOLD if selected==i else INACTIVE)
		text(Sound.TITLES[i],72,y,WHITE if selected==i else SILVER)
		if i==preview:
			for b in 4:
				var h=6+round(4*sin(time*9+b*2))
				box(265+4*b,y+9-h,2,h,DIAMOND)
		hitboxes.append([Rect2(35,y-4,254,16),"listen"+str(i)])
	frame(302,63,298,239,Color("19192c"),COPPER)
	var label=""
	if preview<5:
		label=FLOORS[preview]
		var picture=VAULT_ART[preview]
		overlay.draw_texture_rect(picture,Rect2(350,90,202,114),false)
		spr(hero_frame(0),Vector2(451,170),1.12)
	elif preview<Sound.ESCAPE:
		label=BOSSES[preview-5]
		shadow(Vector2(451,193),42)
		spr("keeper"+str(preview-5),Vector2(451,193+round(2*sin(time*3))),1.07)
	else:
		label="Forest escape"
		for j in range(-3,4):flame(Vector2(451+24*j,192-abs(j)*4),2.6-.3*abs(j),j)
		spr(hero_frame(int(time*8)%4),Vector2(451,193),1.65)
	text(label,451,76,GOLD,1,1)
	text(Sound.TITLES[preview],451,211,WHITE,2 if measure(Sound.TITLES[preview],2)<270 else 1,1)
	var dur=sfx.duration(preview)
	var pos=sfx.position()
	box(325,241,252,4,EDGE)
	box(325,241,252*pos/dur,4,DIAMOND)
	diamond(Vector2(325+252*pos/dur,243),4,5,WHITE)
	hitboxes.append([Rect2(322,233,258,18),"seek"])
	text(clock_text(floor(pos)),325,251,SILVER)
	text(clock_text(dur),576,251,SILVER,1,2)
	frame(360,268,183,24,Color("30283e"),GOLD)
	text("<    "+sfx.style_name()+"    >",451,276,DIAMOND,1,1)
	hitboxes.append([Rect2(355,262,190,34),"style"])
	rule(41,311,556)
	text("Up / Down   Select       Enter   Play or restart       Left / Right   Change mix",320,324,SILVER,1,1)
