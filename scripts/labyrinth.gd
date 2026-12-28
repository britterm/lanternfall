extends RefCounted
## One unit is the width of a diagonal corridor. All simulation uses unprojected tiles.
const DIRS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const RADII = [26,28,30,32,22]
var level: int
var radius: int
var tiles := {}
var start: Vector2i
var end: Vector2i
var seals := []
var people := {}
var loot := []
var mobs := []
# Solid tile -> adjacent walkable tile. The shared edge is the mount, never a floor center.
var torches := {}
var revealed := {}
var seen := {}
var last: Vector2i
var rng := RandomNumberGenerator.new()
var forest_distance := {}
var decorations := {}

func _init(index: int, seed_value: int = 5401):
	level = index
	radius = RADII[index]
	rng.seed = seed_value + level*128
	# Carve from the northern rim, in a disk. Mix depth-first runs and forks.
	var nodes = []
	for x in range(-radius, radius+1, 2):
		for y in range(-radius, radius+1, 2):
			var p = Vector2i(x,y)
			if p.length() <= radius:
				nodes.append(p)
	var tip = 2 * floori(radius/sqrt(8.0))
	start = Vector2i(-tip,-tip)
	end = -start
	if index == 4:
		start = -start
		end = -end
	var todo = [start]
	tiles[start] = true
	while todo.size():
		var i = todo.size()-1 if rng.randf() < 0.977 else rng.randi_range(0,todo.size()-1)
		var here = todo[i]
		var next = []
		for dir in DIRS:
			var t = here+dir*2
			if t.length() <= radius and not tiles.has(t):
				next.append(t)
		if next.is_empty():
			todo.remove_at(i)
		else:
			var there = next[rng.randi_range(0,next.size()-1)]
			tiles[there] = true
			tiles[(here+there)/2] = true
			todo.append(there)
	# Sparse loops keep long branches while offering alternate paths.
	for node in nodes:
		if rng.randf() < (0.08 if index==4 else 0.06):
			var dir = DIRS[rng.randi_range(0,3)]
			if tiles.has(node+dir*2):
				tiles[node+dir] = true
		if rng.randf() < 0.022 and node.length()<radius-2:
			clear_square(node,1)
	clear_square(start,1)
	clear_square(end,1)
	last = start
	if index==4:
		clear_square(Vector2i.ZERO,3)
		forest_distance = distances(Vector2i.ZERO)
	# Place the wards on separated branches. Reserve the ends of the walk first.
	var reserved = [start,end]
	if index != 4:
		var dist = distances(start)
		for k in 3:
			var best = -1.0
			var site = Vector2i.ZERO
			for n in nodes:
				if n.length()>radius-2 or n.length()<radius*0.42: continue
				var score = separation(n,reserved)*2.0 + minf(175,dist[n])*0.06
				if score>best:
					best=score
					site=n
			reserved.append(site)
			seals.append(site)
			clear_square(site,1)
		if level>0:
			var contact = [0,4,3,5][level]
			var closest = 1000.0
			for node in nodes:
				if node.length() < closest and separation(node,reserved)>6:
					closest=node.length()
					people[contact]=node
			reserved.append(people[contact])
	else:
		reserved.append(Vector2i.ZERO)
	# A seeded shuffle, independent of combat and animation randomness.
	for i in range(nodes.size()-1,0,-1):
		var a = rng.randi_range(0,i)
		var n = nodes[a]
		nodes[a]=nodes[i]
		nodes[i]=n
	for n in nodes:
		if separation(n,reserved)<(4.0 if index==4 else 6.0): continue
		if loot.size() < (6 if index==4 else 15+index):
			loot.append(n)
			reserved.append(n)
		else: break
	# Determine the fixture positions only after all rooms have been carved.
	light(start)
	if level==4:light(Vector2i.ZERO)
	for site in people.values():light(site)
	for i in mini(3,loot.size()):light(loot[i])
	for n in nodes:
		if mobs.size() >= (10 if index==4 else 42+level*6): break
		if separation(n,reserved)<3.0 or n.distance_to(start)<6 or (index==4 and n.length()<6): continue
		mobs.append(n)
		reserved.append(n)
	for n in nodes:
		if rng.randf()<0.1 and separation(n,reserved)>1:
			decorations[n]=rng.randi_range(0,1)

func clear_square(p: Vector2i, bounds: int):
	for i in range(-bounds,bounds+1):
		for j in range(-bounds,bounds+1):
			tiles[p+Vector2i(i,j)] = true

func separation(n: Vector2i, points: Array) -> float:
	var nearest = 10000.0
	for p in points:
		nearest=minf(nearest,n.distance_squared_to(p))
	return sqrt(nearest)

func distances(origin: Vector2i, limit: int = 10000) -> Dictionary:
	var distance = {origin:0}
	var frontier = [origin]
	var cursor=0
	while cursor<frontier.size():
		var here=frontier[cursor]
		cursor+=1
		if distance[here]>=limit: continue
		for dir in DIRS:
			var n=here+dir
			if tiles.has(n) and not distance.has(n):
				distance[n]=distance[here]+1
				frontier.append(n)
	return distance

func find_mount(pos: Vector2, reach: float, facing=Vector2.ZERO) -> Array:
	var best=INF
	var choice=[]
	var span=ceili(reach)
	for i in range(-span,span+1):
		for j in range(-span,span+1):
			var floor_cell=Vector2i(pos.round())+Vector2i(i,j)
			if floor_cell not in tiles:continue
			for side in DIRS:
				var wall=floor_cell+side
				if wall in tiles:continue
				var midpoint=Vector2(floor_cell)+Vector2(side)*.5
				var dist=pos.distance_to(midpoint)
				if dist>reach:continue
				var surface_point=midpoint-Vector2(side)*.04
				if not clear_path(pos,surface_point):continue
				var score=dist-.18*facing.normalized().dot(Vector2(side))
				if side.x+side.y<0:score-=.09
				if score<best:
					best=score
					choice=[wall,floor_cell]
	return choice

func light(p: Vector2i):
	var pair=find_mount(Vector2(p),5.0)
	if not pair.is_empty():mount(pair[0],pair[1])

func mount(wall: Vector2i, p: Vector2i) -> bool:
	if wall in tiles or wall in torches or p not in tiles or wall.distance_squared_to(p)!=1:return false
	torches[wall]=p
	var point=mount_center(wall)
	for i in range(-5,6):
		for j in range(-5,6):
			var n=p+Vector2i(i,j)
			if point.distance_squared_to(Vector2(n))<=24:
				seen[n]=true
				if n in tiles: revealed[n]=true
	return true

func mount_center(wall: Vector2i) -> Vector2:
	return (Vector2(wall)+Vector2(torches[wall]))*.5

func can_stand(pos: Vector2) -> bool:
	for x in [-0.13,0.13]:
		for y in [-0.13,0.13]:
			if not tiles.has(Vector2i((pos+Vector2(x,y)).round())): return false
	return true

func clear_path(a: Vector2, b: Vector2) -> bool:
	var samples=ceili(a.distance_to(b)*5)
	for i in range(1,samples):
		if not tiles.has(Vector2i(a.lerp(b,float(i)/samples).round())): return false
	return true

func variant(n: Vector2i) -> String:
	return str(absi(hash(Vector3i(n.x,n.y,level)))%5)

func shortest_tour() -> int:
	var table = [distances(start)]
	for s in seals: table.append(distances(s))
	var best = 100000
	for v in [[1,2,3],[1,3,2],[2,1,3],[2,3,1],[3,1,2],[3,2,1]]:
		var pos=0
		var length=0
		for i in v:
			length+=table[pos][seals[i-1]]
			pos=i
		best=mini(best,length+table[pos][end])
	return best

func suitable() -> bool:
	if level==4:
		return forest_distance[end]>=44 and forest_distance[end]<=76 and forest_distance[start]>=32
	var length=shortest_tour()
	return length>=305+level*29 and length<=510+level*20
