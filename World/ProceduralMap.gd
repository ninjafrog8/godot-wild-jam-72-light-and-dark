extends Node2D


func _ready():
	pass
#	for v in _get_polygon_vertices():
#		get_node("NavigationRegions").add_child(_new_nav(v))

func _new_nav(vertices):
	var nav_region = NavigationRegion2D.new()

	var new_navigation_mesh = NavigationPolygon.new()

	new_navigation_mesh.agent_radius = 0

	new_navigation_mesh.add_outline(vertices)

	var mesh_source = NavigationMeshSourceGeometryData2D.new()
	#mesh_source.set_obstruction
	NavigationServer2D.bake_from_source_geometry_data(new_navigation_mesh, mesh_source)

	#new_navigation_mesh.vertices = vertices
	#var new_polygon_indices = PackedInt32Array([range(len(vertices))])
	#new_navigation_mesh.add_polygon(new_polygon_indices)

	nav_region.navigation_polygon = new_navigation_mesh

	return nav_region

func _get_polygon_vertices():
	var polygon_vertices = []
	for p in get_node("Art Polygons").get_children():
		polygon_vertices.append(p.polygon)
	return polygon_vertices
