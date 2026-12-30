extends "res://scripts/paint.gd"
var hitboxes=[]
var row_labels=[]
var panel_title=""
var panel_sub=""
var panel_hint=""
var menu_size=0
var journal_page=0
var preview=0
const INACTIVE=Color("81849b")
const EDGE=Color("8d6549")
const COPPER=Color("624338")

func frame(x,y,w,h,fill=PANEL,border=EDGE):
	box(x-2,y+2,w+4,h+1,Color("060713bb"))
	box(x-1,y-1,w+2,h+2,SHADOW)
	box(x,y,w,h,border)
	box(x+1,y+1,w-2,h-2,fill)
	box(x+3,y+2,w-6,1,Color("ffffff11"))
	for u in [x,x+w-3]:
		for v in [y,y+h-3]:
			box(u,v,3,3,COPPER)
			box(u,v,2,2,GOLD)

func rule(x,y,w):
	box(x,y,w,1,COPPER)
	diamond(Vector2(x+w/2,y),4,3,HIGHLIGHT)
	diamond(Vector2(x+w/2,y),2,2,GOLD)

func key(t,x,y,hot=false):
	var w=measure(t)+8
	box(x-1,y,w+2,13,SHADOW)
	box(x,y,w,13,Color("88624a") if hot else Color("4c5069"))
	box(x+1,y+1,w-2,10,Color("492f25") if hot else Color("202336"))
	text(t,x+4,y+2,GOLD if hot else WHITE)
	return w

func clock_text(t):
	var n=ceili(maxf(0,t))
	return "%d:%02d"%[n/60,n%60]

func wrap_text(t,x,y,w,sz=1,col=PAPER,spacing=13):
	var row=""
	for word in t.split(" "):
		if measure(row+" "+word,sz)>w and row!="":
			text(row,x,y,col,sz)
			row=""
			y+=spacing
		row+=(" " if row else "")+word
	text(row,x,y,col,sz)
	return y+spacing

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
	if area=="maze" and depth!=4:
		for i in 3:
			var p=Vector2(23+i*14,62)
			diamond(p,6,7,SHADOW)
			diamond(p,4,5,DIAMOND if i in st().wards else Color("655a7b"))
			diamond(p,2,3,WHITE if i in st().wards else DUSK)
		text("Wards",58,59,SILVER)
	var where=FLOORS[depth]
	match area:
		"hall":where="Hearth Hall"
		"passage":where="South Passage"
		"arena":where="Guardian's Keep"
		"vault":where=QuestBook.VAULTS[depth]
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
	var list=[["WASD","Move"],["E","Use"],["J","Slash"],["K","Heavy"],["Space","Parry"],["T","Torch"],["H","Tonic"]]
	var width=-13
	for z in list:width+=measure(z[0])+measure(z[1])+26
	var offset=320-width/2
	box(offset-11,331,width+23,23,Color("090a18e6"))
	for z in list:
		var size=key(z[0],offset,336,z[0]=="E" and not nearest().is_empty())
		text(z[1],offset+size+5,339,SILVER)
		offset+=size+measure(z[1])+18
	var o=nearest()
	if not o.is_empty() and mode=="":
		var p=screen_pos(hero)
		var bw=measure(o[1])+34
		var x=clampf(p.x-bw/2,5,635-bw)
		var y=p.y-68 if p.y>127 else p.y+12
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
			frame(200,12,240,27)
			text(BOSSES[e.boss],320,17,GOLD,1,1)
			box(207,28,226,6,SHADOW)
			box(208,29,224*e.hp/e.max,4,Color("e64843"))
			if e.wind>0 or e.stun>0:
				var direct=e.move not in Beasts.SHOTS and e.move not in Beasts.CHARGES
				var cue=DIAMOND if e.stun>0 or (direct and e.wind<=PARRY) else GOLD
				var label="Stunned" if e.stun>0 else e.move.capitalize()
				box(258,39,124,14,SHADOW)
				text(label,264,41,cue)
				box(320,44,57,4,EDGE)
				if e.stun>0:box(320,44,57*e.stun/1.08,4,DIAMOND)
				else:
					box(320,44,57*(1.-e.wind/e.wind_time),4,cue)
					if direct:box(377-57*PARRY/e.wind_time,44,57*PARRY/e.wind_time,4,DIAMOND)
	if burn>=0:
		frame(218,10,204,27,Color("391824"),FIRE)
		text("North gate",232,20,GOLD)
		text(clock_text(BURN_TIME-burn),409,16,WHITE,2,2)
		box(221,39,198*(1-burn/BURN_TIME),2,FIRE)
	if not fallen.is_empty():
		frame(11,78,100,20)
		text("Pack  "+clock_text(fallen.left),18,84,DIAMOND)
		if area=="maze" and not bag_path.is_empty():
			var pos=Vector2i(hero.round())
			for dir in Maze.DIRS:
				if bag_path.get(pos+dir,100000)<bag_path.get(pos,0):
					var p=screen_pos(hero)+screen_delta(Vector2(dir))*.87
					diamond(p,4,3,DIAMOND)
					break

func toast(y):
	var w=measure(notice)+20
	box(320-w/2,y-4,w,17,Color("090b1bef"))
	text(notice,320,y,GOLD,1,1)

func dialogue():
	box(0,0,640,360,Color("07081848"))
	frame(72,231,496,108)
	var x=91
	if portrait>=0:
		frame(88,248,72,74,DUSK)
		spr("npc"+str(portrait),Vector2(124,317),1.9)
		x=177
	text(speaker,x,249,GOLD,2)
	wrap_text(dialog[0],x,274,547-x)
	text("E   "+("Continue" if dialog.size()>1 else "Close")+"  >",551,321,DIAMOND,1,2)
	hitboxes.append([Rect2(72,231,496,108),"advance"])

func objective():
	if stats.won:return "You escaped the Dark Woods."
	if burn>=0:return "Reach the north gate before the forest burns."
	if area=="vault":return "Defeat the keeper for the "+QuestBook.RELICS[depth]+"." if depth not in stats.relics else "Return through the south door."
	if depth==4:return "Slay Cinderheart in the central clearing."
	if stats.key:return "Use the Warden's key on the north gate."
	if area=="arena":return "Open the reward chest." if st().boss else "Parry the guardian when the warning turns teal."
	if area=="hall":
		if stats.north:return "Climb through the north gate or travel on your map."
		return "Take the southern door. Search for the Warden's key."
	if st().wards.size()<3:return "Light the three crystal wards, then find the far gate."
	return "The far gate is open. Seek the southern rim."

func journal():
	frame(53,15,534,330)
	text("Journal",74,31,GOLD,2)
	text(DEPTH[depth]+"   /   "+FLOORS[depth],565,37,DIAMOND,1,2)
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
	text("M   Map     Q   Close",565,321,DIAMOND,1,2)

func map_pos(m,n):
	var v=Vector2(n)
	return Vector2(433,166)+(Vector2(v.x-v.y,v.x+v.y)*92.0/m.radius).round()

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
	map_index=depth
	for q in QuestBook.active(self):
		if q.id==tracked and q.level<=stats.top:map_index=q.level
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
		text("R   Return to Hearth Hall",433,223,WHITE,1,1)
	else:pulse(map_pos(layouts[map_index],q.goal))

func map_page():
	frame(10,9,620,342,Color("101121"))
	frame(20,18,218,323,Color("19192c"),COPPER)
	text("Torch map",35,29,GOLD,2)
	text("M  Close",225,34,SILVER,1,2)
	rule(34,51,189)
	for i in 5:
		var id=4-i
		var y=62+i*16
		if map_index==id:
			box(27,y-3,204,14,Color("393146"))
			box(27,y-3,2,14,GOLD)
		text(DEPTH[id],36,y,DIAMOND if id==depth else SILVER)
		text(FLOORS[id] if id<=stats.top else "Undiscovered",69,y,WHITE if id<=stats.top else INACTIVE)
		if id<=stats.top:
			hitboxes.append([Rect2(27,y-3,204,15),"floor"+str(id)])
			if stages[id].done:text("*",219,y,GOLD)
	rule(34,144,189)
	text("Quests",35,155,GOLD)
	text("Left / Right",222,155,SILVER,1,2)
	hitboxes.append([Rect2(146,150,35,17),"prev"])
	hitboxes.append([Rect2(182,150,46,17),"next"])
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
	if burn>=0:text("Travel sealed by fire",35,319,FIRE)
	else:
		text("Enter   Travel      R   Hearth Hall",35,319,GOLD)
		hitboxes.append([Rect2(29,313,82,18),"travel"])
		hitboxes.append([Rect2(114,313,108,18),"home"])
	var m=layouts[map_index]
	var state=stages[map_index]
	var wide=137./m.radius
	var ctr=Vector2(433,166)
	for r in [47,94,136,140]:overlay.draw_arc(ctr,r,0,TAU,120,EDGE if r>=136 else Color("1f2034"),1)
	for i in 48:
		var dir=Vector2.from_angle(i*TAU/48)
		line(ctr+dir*135,ctr+dir*(126 if i%3==0 else 132),EDGE)
	text("N",433,16,GOLD,1,1)
	text("W",282,162,GOLD,1,1)
	text("E",584,162,GOLD,1,1)
	text("S",433,309,GOLD,1,1)
	for p in m.revealed:
		diamond(map_pos(m,p),wide*.96,wide*.96,Color("b48756") if p in m.bridges else Color("647391"))
	for wall in m.torches:
		var pt=map_pos(m,m.mount_center(wall))
		box(pt.x-1,pt.y-1,3,3,GOLD)
	for i in m.loot.size():
		if i not in state.chests and m.loot[i] in m.seen:map_icon(m,m.loot[i],"cache0")
	for i in m.seals.size():map_icon(m,m.seals[i],"crystal1" if i in state.wards else "crystal0")
	map_icon(m,m.start,"doorpin1")
	map_icon(m,m.end,"doorpin0")
	if map_index==4 and not state.boss:spr("flame1",map_pos(m,Vector2i.ZERO)+Vector2(0,7),.7)
	for pack in packs():
		if pack.level==map_index:spr("pack",map_pos(m,pack.pos)+Vector2(0,7),.52)
	if depth==map_index:
		var n=hero if area=="maze" else (m.end if area=="arena" else (m.secret if area=="vault" else m.start))
		var p=map_pos(m,n)
		overlay.draw_arc(p,7+sin(time*4),0,TAU,24,DIAMOND,2)
		overlay.draw_circle(p,3,WHITE)
	quest_marker(focus)
	for item in [[263,"cache0","Chest"],[321,"crystal0","Ward"],[377,"doorpin1","Entry"],[433,"doorpin0","Exit"]]:
		spr(item[1],Vector2(item[0],336))
		text(item[2],item[0]+11,326,SILVER)
	overlay.draw_circle(Vector2(485,329),4,Color("ff648e"))
	text("Goal",496,326,SILVER)
	overlay.draw_arc(Vector2(545,329),5,0,TAU,24,DIAMOND,2)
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
			row_labels=["Hearth Hall","B4    Deep Caverns","B3    Ancient Ruins","B2    The Rootbound","B1    Ancient Castle","Sky   Dark Woods","Boss   /   Iron Warden","Boss   /   Briar King","Boss   /   Cinderheart","Forest escape"]
		"shop":
			panel_title="Shop"
			panel_sub="%d gold     %d ore     %d amber     %d tonics"%[stats.gold,stats.ore,stats.gems,stats.potions]
			row_labels=["Buy tonic   /   Restore 6 health|12 gold","Buy ore   /   Forge material|15 gold",
				"Lantern range +1|"+("Max" if stats.wick>=3 else str(45+stats.wick*30)+" gold"),
				"Heart container +1|"+("Max" if max_hp()>=20 else str(60+stats.life*20)+" gold"),
				"Sell amber|+10 gold","Sell ore|+7 gold","Sell tonic|+6 gold","Leave shop"]
		"armory":
			panel_title="Armory"
			panel_sub="Attack %d     Armor %d     Ore %d"%[power(),defense(),stats.ore]
			for i in 6:
				var k=i%3
				var tier=stats.blades[k] if i<3 else stats.plates[k]
				var worn=stats.weapon==k if i<3 else stats.armor==k
				var name_text=WEAPONS[k] if i<3 else ARMORS[k]
				var prop=str([3,5,6][k]+tier*2+int(0 in stats.relics))+" ATK" if i<3 else str(k+tier+int(3 in stats.relics))+" DEF"
				if tier>=0:name_text+="   +"+str(tier)+"    "+prop
				row_labels.append(name_text+"|"+("Equipped" if worn else ("Equip" if tier>=0 else ["","Neris","Corin","","Vale","Rowan"][i]+" quest")))
			for i in [stats.blades[stats.weapon],stats.plates[stats.armor]]:
				row_labels.append(("Forge equipped blade" if row_labels.size()==6 else "Forge equipped armor")+"|"+("Max" if i>=5 else str(3+i*3)+" ore"))
			row_labels.append("Leave armory")
		"pause":
			panel_title="Lanternfall"
			panel_sub="Run %d    /    %s    /    %s"%[stats.seed,FLOORS[depth],clock_text(age)]
			row_labels=["Resume","Torch map","Journal","Controls","Sound effects|"+("Off" if sfx.muted else "On"),"Music   /   "+sfx.TITLES[maxi(0,sfx.current)]+"|"+sfx.VOLUME_LABEL[sfx.music_level],"Soundtrack|"+sfx.style_name(),"New run"]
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

func draw_menu():
	menus()
	var h=126+menu_size*21
	var y=180-h/2
	frame(123,y,394,h)
	if mode=="pause":
		surface.draw_texture_rect(preload("res://art/logo.png"),Rect2(228,y-22,184,58),false)
	else:text(panel_title,320,y+16,GOLD,2,1)
	text(panel_sub,320,y+41,PAPER,1,1)
	rule(144,y+60,352)
	for i in menu_size:
		var a=y+73+i*21
		var parts=row_labels[i].split("|")
		if i==selected:
			box(141,a-5,358,19,Color("3b3243"))
			diamond(Vector2(151,a+4),4,4,GOLD)
		hitboxes.append([Rect2(141,a-5,358,20),i])
		text(parts[0],165,a,WHITE if i==selected else SILVER)
		if parts.size()>1:text(parts[1],486,a,DIAMOND if parts[1]=="Equipped" else GOLD,1,2)
	text(panel_hint,320,y+h-22,SILVER,1,1)
	if notice_for>0:toast(340)

func exchange(i):
	if mode=="shop":
		if i<4:
			if (i==2 and stats.wick>=3) or (i==3 and max_hp()>=20):
				note("Fully upgraded.")
				return
			var cost=[12,15,45+stats.wick*30,60+stats.life*20][i]
			if stats.gold<cost:
				note("Not enough gold.")
				return
			stats.gold-=cost
			match i:
				0:stats.potions+=1
				1:stats.ore+=1
				2:stats.wick+=1
				3:
					stats.life+=1
					hp=max_hp()
		elif i<7:
			var prop=["gems","ore","potions"][i-4]
			if stats[prop]<=0:
				note("Nothing left to sell.")
				return
			stats[prop]-=1
			stats.gold+=[10,7,6][i-4]
		else:
			set_mode("")
			return
		note("Trade complete.",1)
	else:
		if i<6:
			var index=i%3
			var tiers=stats.blades if i<3 else stats.plates
			if tiers[index]<0:
				note("Complete the listed quest to unlock this gear.")
				return
			if i<3:stats.weapon=index
			else:stats.armor=index
			note("Gear equipped.",1.2)
		elif i<8:
			var index=stats.weapon if i==6 else stats.armor
			var tiers=stats.blades if i==6 else stats.plates
			var price=3+3*tiers[index]
			if tiers[index]>=5:
				note("Fully upgraded.")
				return
			if price>stats.ore:
				note("You need more ore.")
				return
			stats.ore-=price
			tiers[index]+=1
			note("Upgrade forged.",1.2)
		else:
			set_mode("")
			return
	sfx.play("loot")
	save_game()

func confirm_item():
	match mode:
		"talk":
			dialog.pop_front()
			if dialog.is_empty():set_mode("")
		"shop","armory":exchange(selected)
		"map":travel(map_index)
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
				7:set_mode("confirm")
				8:set_mode("debug")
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
				_:seed_debug(selected-1)
		"dead","journal","controls":set_mode("")
		"win":new_run()

func controls():
	frame(95,31,450,298)
	text("Controls",320,49,GOLD,2,1)
	rule(118,75,404)
	var rows=[
		["WASD / Arrows","Move. Use pairs of keys for diagonal paths."],
		["E / Enter","Talk, open a chest, use a door or confirm."],
		["J / Left click","Quick slash toward a nearby foe."],
		["K / Right click","Heavy sweep. Extra damage after a parry."],
		["Space","Tap as the attack cue turns teal. Early or"],
		["","late blocks let the full hit through."],
		["H","Drink a tonic to restore health."],
		["T","Mount a torch on a wall or tree. Unlimited."],
		["M","Up/Down floors, Left/Right quests, R hall."],
		["Q","Quests, objectives and equipment."],
		["Esc","Pause and save. Close a menu."]]
	for i in rows.size():
		text(rows[i][0],117,90+18*i,GOLD)
		text(rows[i][1],235,90+18*i,WHITE)
	text("E   Close",320,304,DIAMOND,1,1)

func draw_ui():
	surface=overlay
	hitboxes.clear()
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
	if mode in ["","talk"]:hud()
	if mode=="talk":dialogue()
	elif mode!="":
		box(0,0,640,360,Color("060718b4"))
		match mode:
			"map":map_page()
			"journal":journal()
			"controls":controls()
			"listen":sound_test()
			_:draw_menu()

func open_map():
	set_mode("map")
	map_index=depth

func navigate(key_code):
	if mode=="debug" and debug and key_code==KEY_M:
		open_sound_test(maxi(0,sfx.current))
		return
	if mode=="listen":
		match key_code:
			KEY_ESCAPE,KEY_M:set_mode("debug")
			KEY_W,KEY_UP:selected=posmod(selected-1,Sound.RETRO.size())
			KEY_S,KEY_DOWN:selected=(selected+1)%Sound.RETRO.size()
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
			KEY_UP,KEY_W:map_index=mini(stats.top,map_index+1)
			KEY_DOWN,KEY_S:map_index=maxi(0,map_index-1)
			KEY_M:set_mode("")
			KEY_LEFT,KEY_A:cycle_quest(-1)
			KEY_RIGHT,KEY_D,KEY_TAB:cycle_quest(1)
			KEY_R:travel(0,true)
			KEY_E,KEY_ENTER,KEY_KP_ENTER:travel(map_index)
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
		KEY_SPACE:parry()
		KEY_T:place_light()
		KEY_H:potion()
		KEY_M:open_map()
		KEY_Q:
			journal_page=0
			set_mode("journal")
		KEY_F1:
			if debug:set_mode("debug")

func mouse_input(event):
	var click=event is InputEventMouseButton and event.pressed
	for b in hitboxes:
		if not b[0].has_point(event.position):continue
		var cmd=b[1]
		if cmd is int:
			selected=cmd
			if click:confirm_item()
		elif click:
			if cmd=="seek" and sfx.active_key in sfx.players:
				var ratio=clampf((event.position.x-325.)/252.,0.,.999)
				sfx.players[sfx.active_key].seek(ratio*Sound.RETRO[preview].get_length())
			elif cmd.begins_with("listen"):
				selected=int(cmd.substr(6))
				play_preview(selected)
			elif cmd=="style":sfx.toggle_style()
			elif cmd=="back":set_mode("debug")
			elif cmd.begins_with("floor"):map_index=int(cmd.right(1))
			elif cmd.begins_with("quest"):choose_quest(int(cmd.substr(5)))
			elif cmd=="prev":cycle_quest(-1)
			elif cmd=="next":cycle_quest(1)
			elif cmd=="travel":travel(map_index)
			elif cmd=="home":travel(0,true)
			elif cmd=="advance":confirm_item()
			elif mode=="":
				if cmd=="map":open_map()
				elif cmd=="journal":set_mode("journal")
		return
	if click and mode=="":
		if event.button_index==MOUSE_BUTTON_LEFT:attack(false)
		if event.button_index==MOUSE_BUTTON_RIGHT:attack(true)

# A/B the same passage without having to keep an encounter alive.
func open_sound_test(track):
	set_mode("listen")
	selected=track
	preview=track
	if sfx.music_level==0:sfx.music_level=2

func play_preview(track):
	if track==preview and sfx.active_key in sfx.players:sfx.players[sfx.active_key].seek(0.)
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
	var dur=Sound.RETRO[preview].get_length()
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
