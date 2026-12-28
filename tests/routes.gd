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
			for retry in 36:
				m=Maze.new(i,33017+j*6547+i*1634+retry)
				max_tries=maxi(max_tries,retry+1)
				if m.suitable():break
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
					if dir not in orientations:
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
