extends "res://scripts/paint.gd"
var hitboxes=[]
var row_labels=[]
var panel_title=""
var panel_sub=""
var panel_hint=""
var menu_size=0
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
	if debug:text("F1  Playtest",625,57,DIAMOND,1,2)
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
		box(p.x-12,p.y+4,24*(1-guard_cd/.54),2,DIAMOND)
	for e in enemies:
		if e.boss>=0 and planar(hero-e.p).length()<5.8:
			frame(200,12,240,27)
			text(BOSSES[e.boss],320,17,GOLD,1,1)
			box(207,28,226,6,SHADOW)
			box(208,29,224*e.hp/e.max,4,Color("e64843"))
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
	if depth==4:return "Slay Cinderheart in the central clearing."
	if stats.key:return "Use the Warden's key on the north gate."
	if area=="arena":return "Open the reward chest." if st().boss else "Parry the guardian when the warning turns green."
	if area=="hall":
		if stats.north:return "Climb through the north gate or travel on your map."
		return "Take the southern door. Search for the Warden's key."
	if st().wards.size()<3:return "Light the three crystal wards, then find the far gate."
	return "The far gate is open. Seek the southern rim."

func journal():
	frame(67,23,506,314)
	text("Journal",88,41,GOLD,2)
	text(DEPTH[depth]+"   /   "+FLOORS[depth],552,46,DIAMOND,1,2)
	rule(87,66,466)
	text("The ascent",89,80,GOLD)
	wrap_text(objective(),89,95,452)
	var q=stats.quests
	var quests=[
		["Amber light","Bring 3 amber to Orin in the hall.   %d / 3"%stats.gems],
		["Lost patrol","Defeat 8 monsters for Vale.   %d / 8"%mini(8,stats.kills)],
		["A sister lost","Return to Corin in the south passage." if q[3]==2 else "Find Linn in the mossy vaults."],
		[],["River lights","Set 8 torches in the Drowned Halls.   %d / 8"%mini(8,stages[1].lights.size())],
		["Dawnplate","Bring Rowan 5 ore in the ruins.   %d / 5"%stats.ore]]
	var y=125
	for i in quests.size():
		if not q[i] or i==3:continue
		text(quests[i][0],89,y,SILVER if q[i]==2 else GOLD)
		text("Complete" if q[i]==2 else quests[i][1],203,y,DIAMOND if q[i]==2 else WHITE)
		y+=21
	if y==125:text("Speak to travelers with a gold ! to find side quests.",89,125,SILVER)
	rule(87,239,466)
	text(WEAPONS[stats.weapon]+"    /    "+ARMORS[stats.armor],89,254,GOLD)
	text("%d attack    %d armor    %d ore    %d amber    %d tonics"%[power(),defense(),stats.ore,stats.gems,stats.potions],89,274)
	text("Run %d     /     Floor time  %s"%[stats.seed,clock_text(st().get("elapsed",0.0))],89,310,SILVER)
	text("Q   Close",551,310,DIAMOND,1,2)

func map_pos(m,n):
	var v=Vector2(n)
	return Vector2(409,177)+(Vector2(v.x-v.y,v.x+v.y)*95.5/m.radius).round()

func map_pin(m,n,label,c):
	var p=map_pos(m,n)
	diamond(p,8,8,SHADOW)
	diamond(p,6,6,c)
	if label!="":text(label,p.x,p.y-3,SHADOW,1,1,false)

func map_page():
	frame(13,12,614,336)
	text("Torch map",32,29,GOLD,2)
	text("Choose a discovered floor",32,56,SILVER)
	for i in 5:
		var id=4-i
		var y=76+i*26
		if map_index==id:frame(31,y-5,190,21,DUSK)
		text(DEPTH[id],41,y+2,DIAMOND if id==depth else SILVER)
		text(FLOORS[id] if id<=stats.top else "Undiscovered",77,y+2,WHITE if id<=stats.top else INACTIVE)
		if id<=stats.top:
			hitboxes.append([Rect2(31,y-5,190,21),"floor"+str(id)])
			if stages[id].done:text("*",207,y+2,GOLD)
	rule(32,214,188)
	var m=layouts[map_index]
	var state=stages[map_index]
	var wide=136.0/m.radius
	for p in m.revealed:
		diamond(map_pos(m,p),wide*.75,wide*.75,Color("616582"))
	for wall in m.torches:
		var pt=map_pos(m,m.mount_center(wall))
		box(pt.x-1,pt.y-1,3,3,GOLD)
	for i in m.loot.size():
		if i not in state.chests and m.loot[i] in m.seen:map_pin(m,m.loot[i],"C",GOLD)
	for i in m.people:
		if stats.quests[i]!=2:map_pin(m,m.people[i],"!",WHITE)
	for i in m.seals.size():
		map_pin(m,m.seals[i],"*",DIAMOND if i in state.wards else Color("c492f5"))
	map_pin(m,m.start,"S",SILVER)
	map_pin(m,m.end,"E",FIRE)
	if map_index==4 and not state.boss:map_pin(m,Vector2i.ZERO,"!",FIRE)
	for pack in packs():
		if pack.level==map_index:map_pin(m,pack.pos,"P",DIAMOND)
	if depth==map_index and area!="hall":
		var p=map_pos(m,hero if area=="maze" else (m.end if area=="arena" else m.start))
		overlay.draw_arc(p,8+sin(time*4)*2,0,TAU,24,DIAMOND,1)
		diamond(p,4,4,WHITE)
		diamond(p,3,3,DIAMOND)
	overlay.draw_arc(Vector2(409,177),143,0,TAU,100,EDGE,1)
	text("N",409,20,GOLD,1,1)
	text("W",253,174,GOLD,1,1)
	text("E",565,174,GOLD,1,1)
	text("S",409,327,GOLD,1,1)
	text("S   Entry      E   Exit      C   Chest",34,227,PAPER)
	text("*   Ward      !   Traveler or boss",34,243,PAPER)
	text("P   Pack      +   You",34,259,DIAMOND)
	text("T   Mount a torch on a wall" if map_index!=4 else "T   Mount a torch on a tree",34,279,GOLD)
	if burn>=0:text("Travel sealed by fire",34,303,FIRE)
	else:
		text("Enter   Travel      R   Hearth Hall",34,303,WHITE)
		hitboxes.append([Rect2(29,295,83,20),"travel"])
		hitboxes.append([Rect2(115,295,100,20),"home"])
	text("Up / Down   Browse     M   Close",34,322,SILVER)

func menus():
	panel_hint="Up / Down   Choose      E   Confirm      Esc   Back"
	panel_sub=""
	row_labels=[]
	match mode:
		"debug":
			panel_title="Playtest"
			panel_sub="Temporary run   /   Your normal save stays safe"
			row_labels=["Hearth Hall","B4    The Underkeep","B3    Drowned Halls","B2    Rootbound Vault","B1    Twilight Ruins","Sky   Dark Woods","Boss   /   Iron Warden","Boss   /   Briar King","Boss   /   Cinderheart","Forest escape"]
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
				var prop=str([3,5,6][k]+tier*2)+" ATK" if i<3 else str(k+tier)+" DEF"
				if tier>=0:name_text+="   +"+str(tier)+"    "+prop
				row_labels.append(name_text+"|"+("Equipped" if worn else ("Equip" if tier>=0 else ["","Neris","Corin","","Vale","Rowan"][i]+" quest")))
			for i in [stats.blades[stats.weapon],stats.plates[stats.armor]]:
				row_labels.append(("Forge equipped blade" if row_labels.size()==6 else "Forge equipped armor")+"|"+("Max" if i>=5 else str(3+i*3)+" ore"))
			row_labels.append("Leave armory")
		"pause":
			panel_title="Emberward"
			panel_sub="Run %d    /    %s    /    %s"%[stats.seed,FLOORS[depth],clock_text(age)]
			row_labels=["Resume","Torch map","Journal","Controls","Sound|"+("Off" if sfx.muted else "On"),"New run"]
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
	text(panel_title,320,y+16,GOLD,2,1)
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
				5:set_mode("confirm")
				6:set_mode("debug")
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
		["H","Use a tonic to heal 6 health."],
		["T","Mount a torch on a wall or tree. Unlimited."],
		["M","Map and travel. R returns to Hearth Hall."],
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
			_:draw_menu()

func open_map():
	set_mode("map")
	map_index=depth

func navigate(key_code):
	if key_code==KEY_ESCAPE:
		if mode=="": 
			save_game()
			set_mode("pause")
		elif mode not in ["win","dead"]:set_mode("")
		return
	if mode=="map":
		match key_code:
			KEY_UP,KEY_W,KEY_LEFT,KEY_A:map_index=mini(stats.top,map_index+1)
			KEY_DOWN,KEY_S,KEY_D,KEY_RIGHT:map_index=maxi(0,map_index-1)
			KEY_M:set_mode("")
			KEY_R:travel(0,true)
			KEY_E,KEY_ENTER,KEY_KP_ENTER:travel(map_index)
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
		KEY_Q:set_mode("journal")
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
			if cmd.begins_with("floor"):map_index=int(cmd.right(1))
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
