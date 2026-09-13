class_name LiminalSkin
extends RefCounted


static func apply(root: Node) -> void:
	var carpet := _mat(_noise_image(128, Color(0.4, 0.34, 0.16), Color(0.22, 0.18, 0.08), 0.18), 0.88)
	carpet.uv1_scale = Vector3(6, 6, 6)
	var wall := _mat(_stripe_image(128, Color(0.78, 0.7, 0.34), Color(0.58, 0.5, 0.22)), 0.94)
	wall.uv1_scale = Vector3(3, 2, 3)
	var ceil := _mat(_tile_image(128, Color(0.68, 0.64, 0.48), Color(0.42, 0.4, 0.3)), 0.9)
	ceil.uv1_scale = Vector3(4, 4, 4)
	for node in root.find_children("*", "CSGShape3D", true, false):
		if node.is_in_group("no_skin"):
			continue
		var nm := String(node.name).to_lower()
		if nm.find("floor") >= 0 or nm.find("stain") >= 0:
			node.material = carpet
		elif nm.find("ceil") >= 0:
			node.material = ceil
		elif nm.find("wall") >= 0 or _is_room_wall(nm):
			node.material = wall


static func _is_room_wall(nm: String) -> bool:
	for token in ["south", "north", "west", "east", "pillar"]:
		if nm.find(token) >= 0:
			return true
	return false


static func _mat(img: Image, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.roughness = roughness
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return mat


static func _noise_image(size: int, a: Color, b: Color, jitter: float) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			var n := _hash(x, y)
			var t := clampf(n + randf_range(-jitter, jitter), 0.0, 1.0)
			img.set_pixel(x, y, a.lerp(b, t))
	return img


static func _stripe_image(size: int, a: Color, b: Color) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			var stripe := 1 if (y % 16) < 2 else 0
			var stain := 1 if _hash(x, y) > 0.86 else 0
			var c := a.lerp(b, 0.35 * stripe + 0.4 * stain + _hash(x + 3, y) * 0.15)
			img.set_pixel(x, y, c)
	return img


static func _tile_image(size: int, a: Color, b: Color) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			var grout := 1 if x % 32 < 2 or y % 32 < 2 else 0
			var drip := 1 if (x + y * 2) % 47 < 3 else 0
			img.set_pixel(x, y, a.lerp(b, float(grout) * 0.7 + float(drip) * 0.35))
	return img


static func _hash(x: int, y: int) -> float:
	var n := (x * 374761393 + y * 668265263) % 2147483647
	return float(absi(n) % 1000) / 1000.0
