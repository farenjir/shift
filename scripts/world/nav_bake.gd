extends Node

## Bakes a walkable navmesh from world colliders so enemies can round corners.


func _ready() -> void:
	add_to_group("nav_bake")
	call_deferred("rebake")


func rebake() -> void:
	call_deferred("_bake")


func _bake() -> void:
	var root := get_parent()
	if root == null:
		return
	var region := root.get_node_or_null("NavRegion") as NavigationRegion3D
	if region == null:
		region = NavigationRegion3D.new()
		region.name = "NavRegion"
		root.add_child(region)
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = 1
	mesh.agent_radius = 0.4
	mesh.agent_height = 1.5
	mesh.agent_max_climb = 0.2
	mesh.agent_max_slope = 40.0
	mesh.cell_size = 0.25
	mesh.cell_height = 0.2
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, root)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	region.navigation_mesh = mesh
