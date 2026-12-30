extends "res://scripts/paint.gd"

const INACTIVE=Color("81849b")
const EDGE=Color("8d6549")
const COPPER=Color("624338")
const SUPPLIES=["Healing tonic","Iron ore","Lantern range","Heart container","Amber shard","Iron ore","Healing tonic"]
const GOODS=["Restore health with H. A small bottle of concentrated spring water.","Forge stronger weapons and armor at the armory.","Adds 26 pixels of light around your lantern.","Permanently adds two health and heals you.","A fossil in the light catches a fine price.","Sell spare forge material for gold.","Trade a spare tonic for gold."]
const ICONS=["potion","ore","flame1","heart","coin","ore","potion"]
const TAB_SIZE=3
const ROWS=8
var hitboxes=[]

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
	for a in [-1,1]:
		for b in [-1,1]:
			var p=Vector2(x+7 if a==1 else x+w-8,y+7 if b==1 else y+h-8)
			for j in 3:
				line(p+Vector2(a*6*j,0),p+Vector2(a*(20-j*4),0),HIGHLIGHT)
				line(p+Vector2(0,b*6*j),p+Vector2(0,b*(20-j*4)),HIGHLIGHT)
			diamond(p,5,5,COPPER)
			diamond(p,3,3,GOLD)
			diamond(p,1,2,DIAMOND)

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
	for k in range(6,0,-1):surface.draw_circle(p,k*9,Color(color,.035))
	for j in 32:
		var v=Vector2.from_angle(j*TAU/32)
		line(p+v*53,p+v*(47 if j%4==0 else 51),Color(color,.6))
	for j in [-1,1]:
		diamond(p+Vector2(j*72,0),7,8,EDGE)
		diamond(p+Vector2(j*72,0),4,5,color)
		diamond(p+Vector2(j*72,0),2,3,WHITE)
	shadow(p+Vector2(0,44),29)
	if item.type==0:spr(ICONS[id],p+Vector2(0,26),3.5)
	elif item.type==2:
		spr("suit%d_0"%id,p+Vector2(0,43),2.24)
	else:
		weapon(p+Vector2(-21,23),-.84,78,id)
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
	frame(409,273,193,26,Color("363149"),HIGHLIGHT)
	text("E    "+item_action(item),505,282,DIAMOND,1,1)
	hitboxes.append([Rect2(409,273,193,26),"act"])

func counter():
	trim_frame(12,10,616,340)
	var store=mode=="shop"
	text("Shop" if store else "Armory",33,25,GOLD,2)
	text("%d gold     %d ore     %d amber     %d tonics"%[stats.gold,stats.ore,stats.gems,stats.potions],204,30,PAPER)
	text("Esc   Close",605,30,SILVER,1,2)
	hitboxes.append([Rect2(545,22,64,24),"close"])
	rule(32,50,576)
	var titles=["Supplies","Sell arms","Sell armor"] if store else ["Weapons","Armor","Upgrades"]
	for i in TAB_SIZE:
		var y=62+i*44
		frame(26,y,94,37,Color("373249") if tab==i else PANEL,GOLD if tab==i else COPPER)
		text(titles[i],73,y+15,WHITE if tab==i else SILVER,1,1)
		if tab==i:diamond(Vector2(120,y+18),5,6,GOLD)
		hitboxes.append([Rect2(26,y,95,39),"tab"+str(i)])
	text("Equipped",73,211,GOLD,1,1)
	spr(hero_frame(int(time*4)%4),Vector2(73,277),1.23)
	text("%d ATK"%power(),73,284,WHITE,1,1)
	text("%d DEF"%defense(),73,298,DIAMOND,1,1)
	frame(129,60,254,249,PANEL,COPPER)
	frame(392,60,224,249,PANEL,COPPER)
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
			box(136,y,234,27,Color("3d3549") if hot else Color("212135") if i%2 else PANEL)
			if hot:box(136,y,3,27,GOLD)
			if item.type==0:spr(ICONS[item.id],Vector2(153,y+20))
			elif item.type==2:spr("suit%d_0"%item.id,Vector2(153,y+25),.58)
			else:weapon(Vector2(146,y+20),-.87,19,item.id)
			text(item.name,172,y+9,WHITE if hot else SILVER)
			var tag=item_action(item)
			if item.type!=0 and not store and tab!=2:tag="Worn" if item.worn else "+%d"%item.tier
			text(tag,363,y+9,DIAMOND if item.get("worn",false) else GOLD,1,2)
			hitboxes.append([Rect2(136,y,234,28),"pick"+str(i)])
		if rows.size()>ROWS:
			box(375,68,3,232,SHADOW)
			box(375,68+232*scroll/rows.size(),3,232*ROWS/rows.size(),GOLD)
	rule(32,315,576)
	text(notice if notice_for>0 else "Left / Right    Categories       Up / Down    Browse       E    Confirm",320,327,DIAMOND if notice_for>0 else SILVER,1,1)
