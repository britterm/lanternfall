extends SceneTree
const Maze=preload("res://scripts/labyrinth.gd")
func _init():
	var checked=0
	for i in 5:
		var routes=[]
		var sizes=[]
		var max_tries=0
		for j in 24:
			var m
			for retry in 14:
				m=Maze.new(i,33017+j*6547+i*1634+retry)
				max_tries=maxi(max_tries,retry+1)
				if m.suitable():break
			assert(m.secret in m.tiles and m.wall_mark not in m.tiles and m.wall_mark not in m.terrain)
			assert(m.bridges.size()>0 and m.guards.size()==2 and m.people.size()>=5)
			assert(m.start in m.revealed)
			if i==1:
				assert(Maze.VEIL in m.distances(m.start))
				assert(m.can_stand(Vector2(Maze.VEIL)+Vector2.LEFT*1.3))
			assert(m.doorways.size()==2)
			for step in [m.start,m.end]:
				var arch=m.doorways[step]
				assert(not m.can_stand(Vector2(arch)) and arch in m.blocked)
			if i==4:
				var safe=[m.start]
				var visits={m.start:true}
				while safe:
					var p=safe.pop_back()
					for dir in m.DIRS:
						var n=p+dir
						if n.length()>6.5 and n in m.tiles and n not in visits:
							visits[n]=true
							safe.append(n)
				assert(m.secret in visits)
			if i==3:
				assert(m.diners.size()>=m.room_names.count("Dining Hall")*4)
				assert("Dining Hall" in m.room_names and "Throne Room" in m.room_names)
			for wall in m.torches:
				assert(wall not in m.tiles and m.torches[wall] in m.tiles)
				assert(wall.distance_squared_to(m.torches[wall])==1)
			for chest in m.loot.slice(0,3):assert(chest in m.revealed)
			var orientations={}
			for cell in m.tiles:
				for dir in m.DIRS:
					var wall=cell+dir
					if wall in m.tiles:continue
					var approach=Vector2(cell)+Vector2(dir)*.3
					assert(m.can_stand(approach))
					assert(not m.can_stand(approach+Vector2(dir)*.15))
					assert(not m.can_stand(Vector2(wall)))
					if wall in m.terrain or wall in m.blocked or wall==m.wall_mark:
						assert(not m.mount(wall,cell))
					elif dir not in orientations:
						assert(m.find_mount(approach,1.08,Vector2(dir))==[wall,cell])
						orientations[dir]=true
					checked+=1
			assert(orientations.size()==4)
			if m.distances(m.start).size()!=m.tiles.size():
				printerr("Unreachable path in floor ",i)
				quit(1)
				return
			routes.append(m.shortest_tour() if i!=4 else m.forest_distance[m.end])
			sizes.append(m.tiles.size())
		print("Floor ",i+1,": ",sizes.min(),"-",sizes.max()," walkable cells. Minimum route ",routes.min(),"-",routes.max()," steps. Max retries ",max_tries-1)
	print("PASS: all 120 mazes connected. Checked ",checked," solid wall edges in all four directions.")
	quit()
