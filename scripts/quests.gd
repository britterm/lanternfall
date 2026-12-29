extends RefCounted
# Five local characters per district. Indices correspond to the floor's generated sites.
const NAMES=[
	"Orin the Seer","Captain Vale","Corin","Linn","Neris","Rowan",
	"Mica the Scout","Old Flint","Hobb","Pip","Selkie",
	"Lyra","Archivist Sen","Dorian","Cass","Morrow",
	"Birch","Mother Moss","Rue","Orris","Bell",
	"Page Ellis","Lady Venn","Aldric","Cook Jory","The Steward",
	"Ilex","Aunt Fern","Gale","Fenn","Wren"]
const VAULTS=["The Geode","Ivory Crypt","Hollow Heart","The Belfry","Wolf's Den"]
const RELICS=["Flint Fang","Marrow Bell","Sapstone","Royal Seal","Ash Mantle"]
const BOONS=["+1 attack","Tonics heal 2 extra health","Faster parry recovery","Ignore 1 more damage per hit","Halves wildfire damage"]
const TALES=[
	["A miner's wager","There's a seam that rings like a bell behind the quartz. I lost my pick to a beetle in there. The Flint Fang is still between its jaws."],
	["The last archivist","The court buried its dead twice. Once as bones, once as names. The Marrow Bell is in the crypt behind the skull with a gold tooth."],
	["A hungry garden","I raised a flower on the old queen's blood. Now it eats deer. Find the amber knot in the roots and take back my Sapstone."],
	["Treason in glass","When the castle fell, the bell ringer climbed into the rose window. The glass still guards the Royal Seal behind a cracked coat of arms."],
	["The old pack","There's a wolf past the tree with the three slashes. Its pelt turned aside the last forest fire. You'll need that mantle more than I do."]]
const HOARDS=[
	["Salt money","The miners hid coins below a white seam to keep the taxman out. I drew the spot on your map."],
	["Burial gold","See the empty urns? A thief already tried them. He hid his haul in a chest. I sketched the spot on your map."],
	["The cuckoo's nest","A magpie stole my brooch. Follow the scratch on your map. Take the rest of her trinkets for your trouble."],
	["Supper for one","The last king paid his cook in silver spoons. One chest holds enough of them to buy a horse. I marked it."],
	["The timber tithe","I saw the woodcutters bury their winter pay under the bracken. They won't be back for it."]]
const RESCUE=["Cave-in","No more offerings","Tangled up","The last course","Lost in the pines"]
const CAPTIVE=[
	"Those things came out of the pit when the scaffold broke. Help me clear the ledge!",
	"The cult shut me in here with its sentries. Kill them before they drag me to the altar!",
	"Don't cut the roots! Those beasts will hear. Take them down before they wake the grove.",
	"I brought supper to the watch and found two hungry monsters instead. Get them away from me!",
	"The pack has my scent. Can you clear those two off the trail?"]
const LIARS=["Give me the lantern. I can carry it for you.","Hold still. I have to count your bones.","You're warm. My roots are so cold.","A guest! Let me take your coat. And your skin.","Shh. We don't want the others to smell you."]
const GUIDES=["The air moves along the old mine tracks.","The stones are numbered if you know where to look.","Watch where the sap runs.","I still remember the servants' ways.","The moss grows thick on the safe trail."]

static func row(id,title,level,goal,where,desc):
	return {"id":id,"title":title,"level":level,"goal":goal,"where":where,"desc":desc}

static func active(g):
	var list=[]
	for id in g.stats.quests.size():
		if g.stats.quests[id]!=1:continue
		match id:
			0:list.append(row(0,"Amber light",0,g.HALL_PEOPLE[0],"Hearth Hall","Give Orin 3 amber.  %d/3"%mini(g.stats.gems,3)))
			1:list.append(row(1,"Lost patrol",0,g.HALL_PEOPLE[1],"Hearth Hall","Defeat 8 foes, then see Vale.  %d/8"%mini(8,g.stats.kills)))
			2:
				if g.stats.quests[3]==2:list.append(row(2,"A sister lost",0,g.BROTHER,"South Passage","Return to Corin for the sabre."))
				else:list.append(row(2,"A sister lost",2,g.layouts[2].people[3] if g.layouts[2] else null,g.FLOORS[2],"Find Linn among the roots."))
			4:list.append(row(4,"River lights",1,g.layouts[1].people[4],g.FLOORS[1],"Light 8 sconces for Neris.  %d/8"%mini(g.stages[1].lights.size(),8)))
			5:list.append(row(5,"Dawnplate",3,g.layouts[3].people[5],g.FLOORS[3],"Bring Rowan 5 ore.  %d/5"%mini(g.stats.ore,5)))
			_:
				if id<6:continue
				var lv=(id-6)/5
				var m=g.layouts[lv]
				match (id-6)%5:
					1:list.append(row(id,TALES[lv][0],lv,m.secret,VAULTS[lv],"Inspect the gold mark with E. Defeat the keeper for the "+RELICS[lv]+"."))
					3:list.append(row(id,RESCUE[lv],lv,m.people[id],g.FLOORS[lv],"Kill both guards and speak to "+NAMES[id]+"."))
					4:list.append(row(id,HOARDS[lv][0],lv,m.loot[-1],g.FLOORS[lv],"Find the hidden cache. "+NAMES[id]+" marked the chest."))
	return list

static func converse(g,id):
	var m=g.maze()
	var q=g.stats.quests
	var lv=g.depth
	var role=id-m.guide
	var lines=[]
	var state=g.st()
	match role:
		0:
			var options=[m.end]
			if lv==4 and not state.boss:options=[Vector2i.ZERO]
			elif state.wards.size()<3 and lv<4:
				options=[]
				for i in 3:
					if i not in state.wards:options.append(m.seals[i])
			var pos=m.people[id]
			var dist=m.distances(pos)
			options.sort_custom(func(a,b):return dist[a]<dist[b])
			var to=m.distances(options[0])
			var first=""
			g.trail.clear()
			for k in mini(to[pos],16):
				for d in m.DIRS:
					if to.get(pos+d,99999)<to[pos]:
						if first=="":first=["northeast","southeast","southwest","northwest"][m.DIRS.find(d)]
						pos+=d
						g.trail.append(pos)
						break
			var goal="the clearing" if lv==4 else "a ward" if state.wards.size()<3 else "the gate"
			lines=[GUIDES[lv]+" Head "+first+" for "+goal+". I'll light the first few turns with blue sparks."]
			g.trail_time=32
		1:
			lines=[TALES[lv][1],"I marked the entrance on your map. Stand by the gold wall rune and press E. The keeper carries the "+RELICS[lv]+"."]
			q[id]=1
		2:
			state.trick=true
			lines=[LIARS[lv]]
			g.spawn_impostor()
			g.burst(g.screen_pos(Vector2(m.people[id])),Color("f25b78"),24)
			g.sfx.play("blast")
		3:
			var remaining=0
			for guard in m.guards:
				if guard not in state.dead:remaining+=1
			if remaining>0:
				lines=[CAPTIVE[lv]+"   Guards left  "+str(remaining)]
				q[id]=1
			else:
				lines=["I can get home now. Take this ore and the gold I saved. Let me patch your wounds before you go.   +3 ore   +25 gold"]
				q[id]=2
				g.stats.gold+=25
				g.stats.ore+=3
				g.hp=g.max_hp()
				g.sfx.play("ward")
		4:
			q[id]=1
			lines=[HOARDS[lv][1]]
	if q[id]==1:g.tracked=id
	g.talk(NAMES[id],lines,id)
	g.save_game()
