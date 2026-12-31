extends RefCounted

# First three ids match the original save format and the NPC quest rewards.
const WEAPONS=["Wayfarer blade","Cave axe","Sunsteel sabre","Pike of Rime","Cinder cleaver","Adder fang","Storm fork","Vigil spear","Frostbrand","Coalheart","Thorn hook","Thunder maul","Lantern glaive","Wasp stiletto"]
const ARMORS=["Travel coat","Iron mail","Dawnplate","Windrunner","Ash mantle","Mirror mail","Mosscloak","Gale plate","Vault guard","Salamander","Moonweave","Silverthorn"]
const DAMAGE=[3,5,6,4,5,4,5,6,5,6,5,7,6,5]
const STYLE=["blade","axe","sabre","spear","axe","knife","fork","spear","blade","sabre","hook","maul","glaive","knife"]
const MAGIC=["","","","frost","fire","poison","lightning","","frost","fire","poison","lightning","fire","lightning"]
const EDGES=["cce6ff","e9b878","fff5a0","85e6ff","ff783d","a3f76d","eeb3ff","ffe3a0","68c9ff","ffac37","7ee39c","cb95ff","ff6446","ceadff"]
const DEFENSE=[0,1,2,0,1,1,1,2,3,2,1,2]
const CLOTH=["26b8bb","5986b5","df9944","73eac6","ef6848","92deff","86bd51","aa8df3","b6bace","ff9137","e99ae1","62cf9c"]
const EFFECT=["plain","plain","plain","haste","fire","missile","mend","haste","guard","fire","roll","thorns"]
const PERK={"plain":"Reliable protection against direct hits.","haste":"Run and walk 18% faster.","fire":"Halves fire damage, including the burning woods.","missile":"Halves damage from enemy projectiles.","mend":"Tonics restore two extra health.","guard":"Extra point of defense against melee hits.","roll":"Roll recharges 35% sooner.","thorns":"Reflect three damage on melee hits."}
const SPELL={"":"Physical damage.","frost":"Frost slows movement for 2 seconds.","fire":"Burns for 6 damage over 1.5 seconds.","poison":"Venom deals 10 damage over 4 seconds.","lightning":"Arcs to a nearby foe for half damage."}
const TECH={"spear":"Long thrust","fork":"Long thrust","glaive":"Sweeping thrust","knife":"Rapid cut","sabre":"Quick arc","hook":"Reaping arc","axe":"Wide chop","maul":"Overhead slam","blade":"Balanced slash"}

static func reach(id):
	match STYLE[id]:
		"spear","fork","glaive":return .71
		"axe","hook","maul":return .14
		"knife":return -.09
	return 0.

static func delay(id):
	match STYLE[id]:
		"knife":return .72
		"sabre":return .87
		"axe","maul":return 1.16
		"fork","spear","glaive":return 1.08
	return 1.

static func expand(stats):
	while stats.blades.size()<WEAPONS.size():stats.blades.append(-1)
	while stats.plates.size()<ARMORS.size():stats.plates.append(-1)
	if not stats.has("portal"):stats.portal={}
	if not stats.has("bone_key"):stats.bone_key=false
	if not stats.has("archive"):stats.archive=false

# A distinct regular pool per floor. Missed items can still drop on later
# floors after the local collection is complete. Keep relic gear exclusive.
const ARM_POOLS=[[4,5],[7,8],[6],[9],[12,13]]
const SUIT_POOLS=[[3],[4],[6,7],[8],[9,10]]
const TROPHIES=[[false,3,2],[true,5,2],[false,10,2],[false,11,2],[true,11,3]]

static func trophy(g):
	var award=TROPHIES[g.depth]
	var bank=g.stats.plates if award[0] else g.stats.blades
	var title=ARMORS[award[1]] if award[0] else WEAPONS[award[1]]
	bank[award[1]]=maxi(bank[award[1]],award[2])
	return title+" +"+str(bank[award[1]])

static func offer(g,source,armed=false,chest=false):
	var value=absi(hash(Vector3i(g.stats.seed+int(chest)*900,g.depth,source)))
	if value%100>=(67 if armed else 40 if chest else 13):return ""
	var armor=(value/100)%100<(28 if armed else 61)
	var stock=g.stats.plates if armor else g.stats.blades
	var titles=ARMORS if armor else WEAPONS
	# Prefer discoveries over duplicates. Excess gear becomes forge material.
	var available=[]
	var pools=SUIT_POOLS if armor else ARM_POOLS
	for floor_id in range(g.depth,-1,-1):
		for id in pools[floor_id]:
			if stock[id]<0:available.append(id)
		if available:break
	for i in g.stats.relics:
		var reward=TROPHIES[i]
		if reward[0]==armor and stock[reward[1]]<0:available.append(reward[1])
	# Quest rewards can drop again after their owner sells them.
	for id in [1,2]:
		if g.stats.quests[([0,1,5] if armor else [0,4,2])[id]]==2:available.append(id)
	for offset in available.size():
		var id=available[(value/10000+offset)%available.size()]
		if stock[id]<0:
			stock[id]=0
			g.sfx.play("loot")
			return titles[id]+" sent to armory"
	g.stats.ore+=1
	return "Spare gear   +1 ore"

static func enchant(g,enemy,dmg):
	match MAGIC[g.stats.weapon]:
		"frost":enemy.slow=2.
		"fire","poison":
			enemy.venom=MAGIC[g.stats.weapon]=="poison"
			enemy.dot=4. if enemy.venom else 1.5
			if enemy.pulse<=0:enemy.pulse=.8 if enemy.venom else .5
		"lightning":
			var near=null
			var closest=2.65
			for other in g.enemies:
				if other==enemy:continue
				var gap=g.planar(other.p-enemy.p).length()
				if gap>=closest or (g.area=="maze" and not g.maze().clear_path(enemy.p,other.p)):continue
				near=other
				closest=gap
			if near:
				g.bolts.append([enemy.p,near.p,.22])
				hit(g,near,maxi(1,dmg/2),Color("dfadff"))

static func hit(g,enemy,amount,color):
	enemy.hp-=amount
	enemy.flash=.14
	g.popups.append([g.screen_pos(enemy.p)+Vector2(0,-44),str(amount),.45,color])
	if enemy.hp<=0:g.kill(enemy)

static func affliction(g,enemy,dt):
	if enemy.dot<=0:return
	enemy.dot-=dt
	enemy.pulse-=dt
	if enemy.pulse<=.0001:
		enemy.pulse+=.8 if enemy.venom else .5
		hit(g,enemy,2,Color("a3f76d" if enemy.venom else "ff7841"))
	if enemy.dot<=0:enemy.pulse=0.
