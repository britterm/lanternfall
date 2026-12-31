extends "res://scripts/paint.gd"

const INACTIVE=Color("81849b")
const EDGE=Color("8d6549")
const SUPPLIES=["Healing tonic","Iron ore","Lantern range","Heart container","Amber shard","Iron ore","Healing tonic"]
const GOODS=["Restore health with H. A small bottle of concentrated spring water.","Forge stronger weapons and armor at the armory.","Adds 26 pixels of light around your lantern.","Permanently adds two health and heals you.","A fossil in the light catches a fine price.","Sell spare forge material for gold.","Trade a spare tonic for gold."]
const ICONS=["potion","ore","flame1","heart","coin","ore","potion"]
const TAB_SIZE=3
const ROWS=8
var hitboxes=[]

func key(t,x,y,hot=false):
	var w=measure(t)+8
	box(x-1,y,w+2,13,SHADOW)
	box(x,y,w,13,Color("88624a") if hot else Color("4c5069"))
	box(x+1,y+1,w-2,10,Color("492f25") if hot else Color("202336"))
	text(t,x+4,y+2,GOLD if hot else WHITE)
	return w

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

func trim_frame(x,y,w,h):
	frame(x,y,w,h,Color("101121"))
	for side in [-1,1]:
		var top=y+4 if side==1 else y+h-5
		box(x+7,top,w-14,1,Color("574052"))
		box(x+4 if side==1 else x+w-5,y+6,1,h-12,Color("574052"))
		for dir in [-1,1]:
			var p=Vector2(x+5 if dir==1 else x+w-6,top)
			for v in [Vector2(dir,0),Vector2(0,side)]:
				line(p,p+v*26,HIGHLIGHT)
				diamond(p+v*18,2,2,GOLD)
			diamond(p,6,6,COPPER)
			diamond(p,4,4,GOLD)
			diamond(p,2,3,Color("267885"))
			box(p.x-1,p.y-2,2,2,DIAMOND)

func button_at(rect,cmd,fill=PANEL,edge=EDGE):
	var hot=rect.has_point(get_viewport().get_mouse_position())
	var p=rect.position
	frame(p.x,p.y,rect.size.x,rect.size.y,fill.lightened(.11) if hot else fill,GOLD if hot else edge)
	hitboxes.append([rect,cmd])
	return hot

func close_button(x,y,cmd="close"):
	var hot=button_at(Rect2(x,y,45,20),cmd,Color("362036" if cmd=="close" else "20213b"))
	var ink=WHITE if hot else GOLD
	if cmd=="close":
		for a in [-1,1]:line(Vector2(x+8,y+10-a*4),Vector2(x+15,y+10+a*4),ink,2)
	else:
		for k in [0,1]:
			box(x+8+5*k,y+5,3,10,ink)
			box(x+8+5*k,y+5,2,2,WHITE)
	text("Esc",x+23,y+6,ink)

func gem_art(p):
	diamond(p,6,7,Color("782139"))
	diamond(p,5,6,Color("fa803a"))
	diamond(p-Vector2(1,1),3,4,GOLD)
	diamond(p-Vector2(1,2),2,2,WHITE)

func inventory_icon(type,id,p):
	if type==0:
		if id==4:gem_art(p)
		elif id==2:spr("lantern",p+Vector2(0,10))
		else:spr(ICONS[id],p+Vector2(0,7),1.23)
	elif type==2:spr("suit%d_0"%id,p+Vector2(0,12),.58)
	else:weapon(p+Vector2(-6,7),-.87,19,id)

func wardrobe(pos,scale):
	shadow(pos,round(18*scale))
	spr(hero_frame(0),pos,scale)
	weapon(pos+Vector2(11,-10)*scale,-1.05,27*scale,stats.weapon)
	spr("lantern",pos+Vector2(-11,1)*scale,.83*scale)

func rule(x,y,w):
	box(x,y,w,1,COPPER)
	diamond(Vector2(x+w/2,y),4,3,HIGHLIGHT)
	diamond(Vector2(x+w/2,y),2,2,GOLD)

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

func goods():
	var result=[]
	if mode=="shop" and tab==0:
		for i in SUPPLIES.size():
			result.append({"type":0,"id":i,"name":SUPPLIES[i],"price":[12,15,45+stats.wick*30,60+stats.life*20,10,7,6][i],
				"maxed":(i==2 and stats.wick>=3) or (i==3 and max_hp()>=20)})
		return result
	for kind in [1,2]:
		if mode=="shop" and kind!=tab:continue
		if mode=="armory" and tab!=2 and kind!=tab+1:continue
		var armor=kind==2
		var items=stats.plates if armor else stats.blades
		var equipped=stats.armor if armor else stats.weapon
		for id in items.size():
			if items[id]<0 or (mode=="shop" and (equipped==id or id==0)):continue
			var tier=items[id]
			var value=Gear.DEFENSE[id] if armor else Gear.DAMAGE[id]
			result.append({"type":kind,"id":id,"name":ARMORS[id] if armor else WEAPONS[id],"tier":tier,"worn":id==equipped,
				"price":12+value*3+tier*9 if mode=="shop" else 3+tier*3,"maxed":tier>=5,
				"rating":value+tier*(1 if armor else 2)+int((3 if armor else 0) in stats.relics)})
	return result

func item_action(item):
	if item.type==0:
		if item.maxed:return "Max"
		return ("Buy   " if item.id<4 else "Sell   +")+str(item.price)+" gold"
	if mode=="shop":return "Sell   +%d gold"%item.price
	if tab==2:return "Max" if item.maxed else "Forge   %d ore"%item.price
	return "Equipped" if item.worn else "Equip"

func transaction():
	var rows=goods()
	if selected>=rows.size():return
	var item=rows[selected]
	var id=item.id
	if item.type==0:
		if item.maxed:
			note("Fully upgraded.")
			return
		if id<4:
			if stats.gold<item.price:
				note("Not enough gold.")
				return
			stats.gold-=item.price
			match id:
				0:stats.potions+=1
				1:stats.ore+=1
				2:stats.wick+=1
				3:
					stats.life+=1
					hp=max_hp()
		else:
			var k=["gems","ore","potions"][id-4]
			if stats[k]<=0:
				note("Nothing left to sell.")
				return
			stats[k]-=1
			stats.gold+=item.price
		note("Trade complete.",1)
	else:
		var bank=stats.plates if item.type==2 else stats.blades
		if mode=="shop":
			if id==0 or item.worn:return
			bank[id]=-1
			stats.gold+=item.price
			note(item.name+" sold for %d gold."%item.price,1.6)
			selected=maxi(0,mini(selected,rows.size()-2))
		elif tab==2:
			if item.maxed:
				note("Fully upgraded.")
				return
			if stats.ore<item.price:
				note("You need more ore.")
				return
			stats.ore-=item.price
			bank[id]+=1
			note("Upgrade forged.",1.2)
		else:
			if item.type==2:stats.armor=id
			else:stats.weapon=id
			note(item.name+" equipped.",1.2)
	sfx.play("loot")
	save_game()

func browse(index):
	tab=posmod(index,TAB_SIZE)
	selected=0
	scroll=0
	sfx.play("click")

func browse_item(direction):
	selected=posmod(selected+direction,maxi(1,goods().size()))

func showcase(item):
	var id=item.id
	var color=GOLD
	if item.type==1:color=Color(Gear.EDGES[id])
	elif item.type==2:color=Color(Gear.CLOTH[id])
	var p=Vector2(505,141)
	var halo=color.lightened(.22)
	for rad in [56,59]:surface.draw_arc(p,rad,0,TAU,72,Color(halo,.27),1.)
	for k in range(6,0,-1):surface.draw_circle(p,k*9,Color(color,.035))
	for j in 32:
		var v=Vector2.from_angle(j*TAU/32+time*.16)
		line(p+v*53,p+v*(47 if j%4==0 else 51),Color(color,.6))
	for j in [-1,1]:
		diamond(p+Vector2(j*72,0),7,8,EDGE)
		diamond(p+Vector2(j*72,0),4,5,color)
		diamond(p+Vector2(j*72,0),2,3,WHITE)
	shadow(p+Vector2(0,44),29)
	if item.type==0:
		if id==4:
			surface.draw_set_transform(p,0.,Vector2.ONE*4)
			gem_art(Vector2.ZERO)
			surface.draw_set_transform(Vector2.ZERO)
		elif id==2:spr("lantern",p+Vector2(0,31),3.5)
		else:spr(ICONS[id],p+Vector2(0,26),3.5)
	elif item.type==2:
		spr("suit%d_%d"%[id,4 if fmod(time,5.)>3.1 else 0],p+Vector2(0,43),2.24)
	else:
		weapon(p+Vector2(-21,23),-.84,78,id)
		glint(p+Vector2(24,-28),3.+sin(time*3)*2,color)
	text(item.name,505,66,color,1,1)
	rule(410,201,190)
	var desc=""
	if item.type==0:
		text("Provisions" if id<4 else "Sell to merchant",505,213,GOLD,1,1)
		desc=GOODS[id]
	else:
		var armor=item.type==2
		var score=item.rating
		var delta=score-(defense() if armor else power())
		var value=("Defense " if armor else "Attack ")+str(score)
		if mode=="armory" and tab==2 and not item.maxed:value+="   >   "+str(score+(1 if armor else 2))
		elif not item.worn:value+="    ("+("+" if delta>=0 else "")+str(delta)+")"
		text(value,410,213,WHITE)
		for i in 5:diamond(Vector2(554+i*10,217),4,5,GOLD if i<item.tier else DUSK)
		desc=Gear.PERK[Gear.EFFECT[id]] if armor else Gear.TECH[Gear.STYLE[id]]+". "+Gear.SPELL[Gear.MAGIC[id]]
	wrap_text(desc,410,230,191,1,PAPER,12)
	var selling=mode=="shop" and (item.type!=0 or id>=4)
	var hot=button_at(Rect2(409,273,193,26),"act",Color("532e37" if selling else "194044"),HIGHLIGHT)
	var ink=GOLD if selling else DIAMOND
	box(411,275,189,2,Color(ink,.35))
	key("E",418,280,hot)
	text(item_action(item),511,282,WHITE if hot else ink,1,1)
	diamond(Vector2(590,286),4,6,ink)

func counter():
	trim_frame(12,10,616,340)
	var store=mode=="shop"
	var accent=GOLD if store else DIAMOND
	var bg=Color("442534" if store else "203553")
	var dark=Color("1d1424" if store else "131b30")
	for j in 32:box(24,19+j,592,1,bg.lerp(dark,j/31.))
	diamond(Vector2(46,35),16,17,COPPER)
	diamond(Vector2(46,35),14,15,SHADOW)
	if store:spr("coin",Vector2(46,46),1.7)
	else:
		for u in [-1,1]:weapon(Vector2(46+u*6,42),-PI*.5-u*.76,19,0)
	text("Shop" if store else "Armory",72,27,accent,2)
	var left=195
	for info in [[0,stats.gold,"gold"],[1,stats.ore,"ore"],[4,stats.gems,"amber"],[6,stats.potions,"tonics"]]:
		if info[0]:inventory_icon(0,info[0],Vector2(left,35))
		else:spr("coin",Vector2(left,43),1.2)
		text(str(info[1])+" "+info[2],left+12,31,PAPER)
		left+=87
	close_button(564,24)
	rule(32,52,576)
	var titles=["Supplies","Sell arms","Sell armor"] if store else ["Weapons","Armor","Upgrades"]
	for i in TAB_SIZE:
		var y=62+i*40
		var hot=button_at(Rect2(26,y,94,34),"tab"+str(i),bg if i==tab else dark,accent if tab==i else COPPER)
		diamond(Vector2(44,y+17),12,13,SHADOW)
		if store and not i:spr("pack",Vector2(44,y+29),.77)
		elif not store and i==2:inventory_icon(1,11,Vector2(44,y+17))
		else:inventory_icon(1 if i==int(store) else 2,0,Vector2(44,y+17))
		text(titles[i],84,y+13,WHITE if tab==i or hot else SILVER,1,1)
		if tab==i:
			box(28,y+2,2,30,accent)
			diamond(Vector2(120,y+17),4,6,accent)
	frame(26,186,94,123,dark,COPPER)
	text("Equipped",73,195,GOLD,1,1)
	for k in range(4,0,-1):surface.draw_circle(Vector2(73,239),k*8,Color(accent,.035))
	wardrobe(Vector2(72,265),1.41)
	rule(35,274,76)
	text("%d ATK"%power(),73,282,WHITE,1,1)
	text("%d DEF"%defense(),73,295,DIAMOND,1,1)
	frame(129,60,254,249,dark,COPPER)
	frame(392,60,224,249,dark,COPPER)
	var rows=goods()
	scroll=clampi(scroll,mini(rows.size(),maxi(0,selected-ROWS+1)),mini(selected,maxi(0,rows.size()-ROWS)))
	if rows.is_empty():
		wrap_text("No spare gear. Your starting and equipped items are protected.",148,90,195)
		spr("chest1",Vector2(505,202),2.3)
	else:
		showcase(rows[selected])
		for i in range(scroll,mini(scroll+ROWS,rows.size())):
			var item=rows[i]
			var y=69+(i-scroll)*29
			var hot=selected==i
			var hover=Rect2(136,y,234,28).has_point(get_viewport().get_mouse_position())
			box(136,y,234,27,bg if hot else DUSK if hover else Color("ffffff09") if i%2 else dark)
			if hot:
				for v in [0,26]:box(136,y+v,234,1,Color(accent,.43))
				box(136,y,3,27,accent)
			box(142,y+2,24,23,Color("090915b3"))
			inventory_icon(item.type,item.id,Vector2(154,y+13))
			text(item.name,172,y+9,WHITE if hot else SILVER)
			var tag=item_action(item)
			if item.type!=0 and not store and tab!=2:tag="Worn" if item.worn else "+%d"%item.tier
			text(tag,363,y+9,DIAMOND if item.get("worn",false) else GOLD,1,2)
			if item.type!=0 and not store and tab!=2:
				for j in 5:diamond(Vector2(278+7*j,y+13),3,4,GOLD if j<item.tier else DUSK)
			hitboxes.append([Rect2(136,y,234,28),"pick"+str(i)])
		if rows.size()>ROWS:
			box(375,68,3,232,SHADOW)
			box(375,68+232*scroll/rows.size(),3,232*ROWS/rows.size(),GOLD)
	rule(32,315,576)
	text(notice if notice_for>0 else "Left / Right    Categories       Up / Down    Browse       E    Confirm",320,327,DIAMOND if notice_for>0 else SILVER,1,1)
