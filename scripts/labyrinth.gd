extends RefCounted
## One unit is the width of a diagonal corridor. All simulation uses unprojected tiles.
const VEIL=Vector2i(-36,0)
const DIRS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const RADII = [37,39,38,43,26]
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

var terrain={} # Uncrossable cuts through the rock, with explicit bridges.
var bridges={}
var rooms={}
var furniture={}
var secret:Vector2i
var wall_mark:Vector2i
var guards=[]
var diners={}
var doorways={}
var safe_woods={}
var spacing:int
var forks=[]
var blocked={}
var chamber_centers=[]
var room_names=[]
var guide:int

func _init(index: int, seed_value: int = 5401):
	level=index
	radius=RADII[index]
	spacing=[9,9,9,10,7][level]
	rng.seed=seed_value+level*128
	guide=6+level*5
	var tip=Vector2i(2,2)
	if index==4:tip=-tip
	start=-tip*spacing
	end=-start
	last=start
	var cells={}
	var reach=radius-spacing*.47
	for x in range(-5,6):
		for y in range(-5,6):
			var cell=Vector2i(x,y)
			if level==3:
				if abs(x)>3 or abs(y)>3 or (abs(x)==3 and abs(y)==3):continue
			elif cell.length()*spacing>reach:continue
			var center=cell*spacing
			if level in [0,2,4] and cell not in [tip,-tip,Vector2i.ZERO]:
				center+=Vector2i(rng.randi_range(-1,1),rng.randi_range(-1,1))
			cells[cell]=center
			chamber_centers.append(center)
	var network={}
	var stack=[-tip]
	network[-tip]=[]
	while not stack.is_empty():
		var i=stack.size()-1
		if rng.randf() < [.06,.11,.02,.10,.04][level]:i=rng.randi_range(0,i)
		var here=stack[i]
		var choices=[]
		for d in DIRS:
			if here+d in cells and not network.has(here+d):choices.append(here+d)
		if choices.is_empty():
			stack.remove_at(i)
			continue
		var dest=pick(choices)
		network[here].append(dest)
		network[dest]=[here]
		stack.append(dest)
	for cell in cells:
		for d in [Vector2i.DOWN,Vector2i.RIGHT]:
			if cell+d not in cells:continue
			if cell+d not in network[cell] and rng.randf()<[.085,.105,.035,.095,.11][index]:
				network[cell].append(cell+d)
				network[cell+d].append(cell)
			if cell+d in network[cell]:link_rooms(cells[cell],cells[cell+d])
		if network[cell].size()>=3:forks.append(cells[cell])
	# Room identities vary separately from the network of doors.
	var order=cells.values()
	shuffle(order)
	for i in order.size():build_room(order[i],i)
	clear_square(start,1)
	clear_square(end,1)
	if index==4:
		clear_square(Vector2i.ZERO,3)
	cut_valley()
	solid_props()
	if index==4:safe_woods=distances(start,10000,6.5)
	populate(order)
	seat_diners()
	place_arch(start)
	place_arch(end)
	if index==4:forest_distance=distances(Vector2i.ZERO)
	# Carve after population so the fixed annex never moves seeded quest sites.
	if level==1:
		var row=0
		for y in [0,1,-1,2,-2]:
			var free=true
			for x in range(-32,-26):
				var tile=Vector2i(x,y)
				if tile==wall_mark or tile in torches:free=false
			if free and Vector2i(-27,y) in tiles:
				row=y
				break
		for x in range(-38,-26):
			open_annex(Vector2i(x,0 if x< -32 else row))
		for y in range(mini(0,row),maxi(0,row)+1):open_annex(Vector2i(-32,y))

func seat_diners():
	if level!=3:return
	for center in rooms:
		if rooms[center]!="Dining Hall":continue
		for side in [-1,1]:
			for x in [-2,0,2]:
				var seat=center+Vector2i(x,side)
				if seat not in tiles or seat in people.values() or seat in loot or seat in seals or seat in [start,end,secret]:continue
				furniture.erase(seat)
				if seat not in mobs:mobs.append(seat)
				diners[mobs.find(seat)]=Vector2i(0,side)

# Keep the original approach tile walkable. Reserve a whole adjacent footprint
# for each gate only if walking around it preserves all existing connections.
func place_arch(at):
	for side in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
		var n=at+side
		if n in mobs or n in people.values() or n in loot or n in seals or n in [secret,wall_mark] or n in torches.values() or n in bridges:continue
		if n not in tiles:continue
		tiles.erase(n)
		if distances(at,5).size()<4 or distances(at).size()!=tiles.size() or (level==4 and secret not in distances(start,10000,6.5)):
			tiles[n]=true
			continue
		furniture.erase(n)
		blocked[n]=true
		revealed.erase(n)
		doorways[at]=n
		return

func open_annex(n):
	tiles[n]=true
	terrain.erase(n)
	blocked.erase(n)
	furniture.erase(n)

func pick(items):
	return items[rng.randi_range(0,items.size()-1)]

func shuffle(items):
	for i in range(items.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var a=items[i]
		items[i]=items[j]
		items[j]=a

func disk(center:Vector2i,rx:float,ry:float):
	for x in range(-ceili(rx),ceili(rx)+1):
		for y in range(-ceili(ry),ceili(ry)+1):
			if Vector2(x/rx,y/ry).length_squared()<=1.03:
				tiles[center+Vector2i(x,y)]=true

func link_rooms(a:Vector2i,b:Vector2i):
	var horizontal=abs(b.x-a.x)>abs(b.y-a.y)
	var side=Vector2i.DOWN if horizontal else Vector2i.RIGHT
	var bend=0
	if level in [0,2,4]:bend=pick([-2,-1,1,2])
	var p=a
	for i in range(1,spacing+1):
		var t=float(i)/spacing
		var next=Vector2i(Vector2(a).lerp(Vector2(b),t).round())+side*roundi(sin(PI*t)*bend)
		while p!=next:
			if p.x!=next.x:p.x+=signi(next.x-p.x)
			else:p.y+=signi(next.y-p.y)
			tiles[p]=true
			if level==3 or (level in [0,4] and rng.randf()<.76):tiles[p+side]=true
			if level==2 and i%3==0:tiles[p-side]=true

func build_room(p:Vector2i,i:int):
	var label=""
	match level:
		0:
			# Overlapping lobes form scalloped cavern walls around a clear core.
			disk(p,rng.randf_range(2.1,3.4),rng.randf_range(2.2,3.2))
			for k in rng.randi_range(2,5):
				disk(p+Vector2i(rng.randi_range(-2,2),rng.randi_range(-2,2)),rng.randf_range(1.3,2.3),rng.randf_range(1.3,2.3))
			label=["Echo Chamber","Quartz Grotto","Sinkhole","Blind Hollow","Salt Cathedral"][i%5]
			furniture[p+Vector2i(-1,1)]=["shards","geode","bones","shrooms","stalagmite"][i%5]
		1:
			var w=pick([2,3])
			var h=pick([2,3])
			for x in range(-w,w+1):
				for y in range(-h,h+1):
					if abs(x)==w and abs(y)==h and rng.randf()<.66:continue
					tiles[p+Vector2i(x,y)]=true
			label=["Ossuary","Sunken Forum","Temple Court","Hall of Urns","Old Baths"][i%5]
			for x in [-1,1]:
				for y in [-1,1]:
					var col=p+Vector2i(x*(w-1),y*(h-1))
					furniture[col]=pick(["pillar","bones","urn","bones"] if i%5==0 else ["pillar","pillar","urn","rubble"])
		2:
			# Elliptical hollows branch into side pockets inside the root mass.
			var axis=pick(DIRS)
			disk(p,3 if axis.x else 2,3 if axis.y else 2)
			for a in [-1,1]:disk(p+axis*a*2+pick(DIRS),1.6,1.6)
			label=["Sap Well","The Heartwood","Spore Nursery","Fox Den","The Root Cellar"][i%5]
			furniture[p+Vector2i(-1,-1)]=pick(["shrooms","geode","fern"])
		3:
			var role=[0,2,3,4,5,7,8,9,10,11][i%10]
			if p==start:role=6
			if p==Vector2i.ZERO:role=1
			label=["Dining Hall","Throne Room","Royal Library","Guard Barracks","Chapel","Wine Cellar","Gatehouse","Training Court","Banquet Kitchen","Watch Chapel","West Gallery","Royal Treasury"][role]
			var w=[4,3,3,4,2,3,3,4,3,3,4,3][role]
			var h=[3,4,3,2,4,2,3,3,3,3,2,3][role]
			for x in range(-w,w+1):
				for y in range(-h,h+1):
					var n=p+Vector2i(x,y)
					tiles[n]=true
					if role in [1,4,6] and x==0:decorations[n]="runner"
			for a in [-1,1]:
				match role:
					0:
						for k in [-2,-1,0,1,2]:
							furniture[p+Vector2i(k,a*2)]="table" if k%2==0 else "feast"
					1:
						furniture[p+Vector2i(2*a,-2)]="banner"
						furniture[p+Vector2i(2*a,2)]="pillar"
						furniture[p+Vector2i(0,-2)]="throne"
						furniture[p+Vector2i(a,-2)]="candles"
					2:
						for k in [-2,0,2]:furniture[p+Vector2i(2*a,k)]="books"
					3:
						furniture[p+Vector2i(3*a,-1)]="rack"
						furniture[p+Vector2i(2*a,1)]="bed"
					4:
						furniture[p+Vector2i(a,-3)]="candles"
						for k in [-1,1,3]:furniture[p+Vector2i(a,k)]="bench"
					5:
						for k in [-2,0,2]:furniture[p+Vector2i(k,a*2)]="barrel"
					6:furniture[p+Vector2i(2*a,-1)]="banner"
					7:
						furniture[p+Vector2i(2*a,-1)]="rack"
						furniture[p+Vector2i(3*a,1)]="banner"
					8:
						for k in range(-1,2):furniture[p+Vector2i(k,a*2)]="feast"
						furniture[p+Vector2i(2*a,1)]="barrel"
					9:
						furniture[p+Vector2i(a,-2)]="candles"
						furniture[p+Vector2i(a,2)]="bench"
					10:
						for k in [-2,0,2]:furniture[p+Vector2i(k,2*a)]="pillar" if k else "banner"
					11:
						for k in [-2,2]:furniture[p+Vector2i(k,a*2)]="treasure"
		4:
			disk(p,rng.randf_range(1.75,3.2),rng.randf_range(2,3.1))
			if p!=Vector2i.ZERO:
				furniture[p+Vector2i(1,-1)]=pick(["fern","boulder","shrooms","flowers","stump"])
			label=["Wildflower Glade","Moonlit Grove","Mushroom Ring","Wolf Run"][i%4]
	rooms[p]=label
	if label not in room_names:room_names.append(label)
	tiles[p]=true

func cut_valley():
	# The banks separate whole districts. Only carved connections cross the void.
	for y in range(-radius-2,radius+3):
		var center=roundi(spacing*.5+sin(y*.32)*(0.5 if level in [1,3] else 1.4))
		for x in range(center-1,center+1):
			var n=Vector2i(x,y)
			if n in tiles:
				if n not in chamber_centers:
					bridges[n]=true
					furniture.erase(n)
			else:terrain[n]="chasm" if level in [0,2,3] else "river"
	# Side pools and fissures occupy solid pockets, never sever an existing path.
	for n in chamber_centers:
		if rng.randf()>.38:continue
		var pool=n+pick(DIRS)*4
		for x in range(-2,3):
			for y in range(-2,3):
				var at=pool+Vector2i(x,y)
				if at not in tiles and x*x+y*y<5:terrain[at]="river" if level in [1,2,4] else "chasm"

func solid_props():
	# Only replace a walkable tile when its neighbours still connect locally.
	# Thus a randomly placed object can never seal a corridor or strand a quest.
	for cell in furniture.keys():
		if cell not in tiles or cell in chamber_centers or cell.distance_to(start)<1.5:continue
		if furniture[cell] not in ["table","feast","pillar","throne","rack","books","bed","boulder","stalagmite","stump"]:continue
		var sides=[]
		for d in DIRS:
			if cell+d in tiles:sides.append(cell+d)
		if sides.size()<2:continue
		tiles.erase(cell)
		var local=distances(sides[0],6)
		if sides.all(func(n):return n in local):blocked[cell]=true
		else:tiles[cell]=true

func populate(order):
	var reserved=[start,end]
	if level==4:reserved.append(Vector2i.ZERO)
	else:
		var dist=distances(start)
		for k in 3:
			var best=-1.0
			var site
			for n in order:
				var score=separation(n,reserved)+minf(190,dist[n])*.067
				if n not in reserved and score>best:
					best=score
					site=n
			reserved.append(site)
			seals.append(site)
	var sorted=order.duplicate()
	sorted.sort_custom(func(a,b):return a.distance_squared_to(start)<b.distance_squared_to(start))
	if level in [1,2,3]:
		var contact=[0,4,3,5][level]
		people[contact]=Vector2i.ZERO
		if Vector2i.ZERO in reserved:
			for n in order:
				if n not in reserved:
					people[contact]=n
					break
		reserved.append(people[contact])
	# A guide at the first junction, a storyteller nearby, then three encounters off the main trail.
	for role in 5:
		var candidates=sorted if role in [0,1] else order
		var site
		for p in candidates:
			if p in reserved or (level==4 and p.length()<6):continue
			if role==0 and p not in forks:continue
			site=p
			break
		if site==null:
			for p in order:
				if p not in reserved:
					site=p
					break
		people[guide+role]=site
		reserved.append(site)
	var choices=tiles.keys()
	shuffle(choices)
	for n in choices:
		if level==4 and (n not in safe_woods or safe_woods[n]<6):continue
		if separation(n,reserved)<4 or n in bridges or n in furniture:continue
		for d in [Vector2i.UP,Vector2i.LEFT]:
			var wall=n+d
			if wall not in tiles and wall not in terrain and wall not in blocked:
				secret=n
				wall_mark=wall
				break
		if wall_mark!=Vector2i.ZERO:break
	reserved.append(secret)
	for n in choices:
		if separation(n,reserved)<(4 if level==4 else 5) or n in bridges or n in furniture:continue
		loot.append(n)
		reserved.append(n)
		if loot.size()>=(8 if level==4 else 15+level):break
	# Two dedicated guards protect each captive.
	for n in choices:
		if n.distance_to(people[guide+3])>2.4 or n in reserved or n in furniture:continue
		if not clear_path(Vector2(n),Vector2(people[guide+3])):continue
		guards.append(mobs.size())
		mobs.append(n)
		reserved.append(n)
		if guards.size()==2:break
	for n in choices:
		if n in furniture or n.distance_to(start)<6 or (level==4 and n.length()<6):continue
		if separation(n,reserved)<3:continue
		mobs.append(n)
		reserved.append(n)
		if mobs.size()>=(19 if level==4 else 42+level*6):break
	for n in reserved:furniture.erase(n)
	# Never display an obstacle as solid when the maze needed that tile open.
	for cell in furniture.keys():
		if cell in tiles and furniture[cell] in ["table","feast","pillar","throne","rack","books","bed","boulder","stalagmite","stump"]:
			furniture.erase(cell)
	for n in choices:
		if n in furniture or n in reserved or n in bridges or n in decorations or rng.randf()>.094:continue
		furniture[n]=pick([["shards","geode","bones"],["bones","rubble","urn"],["shrooms","fern","flowers"],["crate","rubble","candles"],["flowers","fern","shrooms"]][level])
	light(start)
	if level==4:light(Vector2i.ZERO)
	if level==3:
		for site in rooms:
			if rooms[site] in ["Dining Hall","Throne Room","Royal Library","Chapel","Gatehouse"]:
				light(site+Vector2i(1,0))
				light(site-Vector2i(1,0))
	for site in people.values():light(site)
	for i in mini(3,loot.size()):light(loot[i])

func location(n):
	var closest=INF
	var title=""
	for p in rooms:
		var d=p.distance_squared_to(n)
		if d<closest:
			closest=d
			title=rooms[p]
	return title if closest<=13 else ""

func clear_square(p: Vector2i, bounds: int):
	for i in range(-bounds,bounds+1):
		for j in range(-bounds,bounds+1):
			tiles[p+Vector2i(i,j)] = true

func separation(n: Vector2i, points: Array) -> float:
	var nearest = 10000.0
	for p in points:
		nearest=minf(nearest,n.distance_squared_to(p))
	return sqrt(nearest)

func distances(origin: Vector2i, limit: int = 10000, exclude: float = 0.) -> Dictionary:
	var distance = {origin:0}
	var frontier = [origin]
	var cursor=0
	while cursor<frontier.size():
		var here=frontier[cursor]
		cursor+=1
		if distance[here]>=limit: continue
		for dir in DIRS:
			var n=here+dir
			if tiles.has(n) and not distance.has(n) and (exclude<=0. or n.length()>exclude):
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
				if wall in tiles or wall in terrain or wall in blocked or wall==wall_mark:continue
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
	if p not in revealed:
		for d in DIRS:
			for k in range(1,5):
				var nearby=p+d*k
				if nearby not in tiles:break
				pair=find_mount(Vector2(nearby),2.0)
				if not pair.is_empty():mount(pair[0],pair[1])
				if p in revealed:return

		# Deep rooms and pillars can hide every wall from the exact tile.
		# Preset lights may use a reachable side wall around a corner.
		for cell in distances(p,4):
			if cell not in tiles:continue
			for side in DIRS:
				var wall=cell+side
				if (Vector2(cell)+Vector2(side)*.5).distance_squared_to(Vector2(p))<=24 and mount(wall,cell):return

func mount(wall: Vector2i, p: Vector2i) -> bool:
	if wall in terrain or wall in blocked or wall==wall_mark or wall in tiles or wall in torches or p not in tiles or wall.distance_squared_to(p)!=1:return false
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

# Supercover grid traversal in tile space. Touching two corners simultaneously
# must test both side cells, even between frames at high projectile speeds.
func ray_length(a: Vector2, b: Vector2) -> float:
	var cell=Vector2i(a.round())
	if cell not in tiles:return 0.
	var distance=a.distance_to(b)
	if distance<.00001:return distance
	var v=(b-a)/distance
	var step=Vector2i(v.sign())
	var period=Vector2(absf(1./v.x) if v.x else INF,absf(1./v.y) if v.y else INF)
	var next=(Vector2(.5,.5)+(Vector2(cell)-a)*v.sign())*period
	while minf(next.x,next.y)<=distance:
		var at=minf(next.x,next.y)
		var cross_x=next.x<=at+.00001
		var cross_y=next.y<=at+.00001
		if cross_x and cross_y:
			if cell+Vector2i(step.x,0) not in tiles or cell+Vector2i(0,step.y) not in tiles:return maxf(0.,at-.001)
		if cross_x:
			cell.x+=step.x
			next.x+=period.x
		if cross_y:
			cell.y+=step.y
			next.y+=period.y
		if cell not in tiles:return maxf(0.,at-.001)
	return distance

# Cast the full projectile footprint against expanded solid tiles. A center
# ray alone can clear a corner even when the arrow visibly clips the stone.
func shot_length(a:Vector2,b:Vector2) -> float:
	var delta=b-a
	var length=delta.length()
	if length<.00001:return 0.
	var v=delta/length
	var inset=.5+.135
	var lo=Vector2i((a.min(b)-Vector2.ONE*inset).ceil())
	var hi=Vector2i((a.max(b)+Vector2.ONE*inset).floor())
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			if Vector2i(x,y) in tiles:continue
			var near=0.
			var far=length
			for axis in 2:
				var d=(x if axis==0 else y)-a[axis]
				if absf(v[axis])<.000001:
					if absf(d)>inset:far=-1.
					continue
				var first=(d-inset)/v[axis]
				var last=(d+inset)/v[axis]
				near=maxf(near,minf(first,last))
				far=minf(far,maxf(first,last))
			if far>=near:length=maxf(0.,near-.002)
	return length

func shot_clear(a:Vector2,b:Vector2) -> bool:
	return shot_length(a,b)+.00001>=a.distance_to(b)

func clear_path(a: Vector2, b: Vector2) -> bool:
	return ray_length(a,b)>=a.distance_to(b) and Vector2i(b.round()) in tiles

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
		return forest_distance[end]>=40 and forest_distance[end]<=75 and forest_distance[start]>=29
	var length=shortest_tour()
	return length>=[276,280,332,320][level] and length<=515+level*15
