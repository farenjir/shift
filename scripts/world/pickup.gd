extends Area3D

enum Kind { HEALTH, ARMOR, AMMO, WEAPON }

@export var kind: Kind = Kind.HEALTH
@export var amount: int = 25
@export var ammo_type: StringName = &"bullets"
@export var weapon_slot: int = 1
@export var is_secret: bool = false
@export var banner: String = ""
@export var blink: bool = true

var _taken: bool = false
var _mesh: MeshInstance3D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	if get_node_or_null("CollisionShape3D") == null:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.55, 0.45, 0.55)
		col.shape = shape
		col.position.y = 0.25
		add_child(col)
	_mesh = get_node_or_null("Mesh") as MeshInstance3D
	if _mesh == null:
		_mesh = MeshInstance3D.new()
		_mesh.name = "Mesh"
		var box := BoxMesh.new()
		box.size = _mesh_size()
		_mesh.mesh = box
		_mesh.position.y = 0.22
		add_child(_mesh)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _color()
	mat.emission_enabled = true
	mat.emission = _color()
	mat.emission_energy_multiplier = 0.35
	_mesh.material_override = mat


func _process(delta: float) -> void:
	if _mesh == null:
		return
	_mesh.rotate_y(delta * 1.4)
	if blink:
		var pulse := 0.28 + 0.22 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008))
		var mat := _mesh.material_override as StandardMaterial3D
		if mat != null:
			mat.emission_energy_multiplier = pulse


func _on_body_entered(body: Node) -> void:
	if _taken or not body.is_in_group("player"):
		return
	var ok := _apply(body)
	if is_secret:
		ok = true
	if not ok:
		return
	_taken = true
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(&"pickup")
	var game := get_node_or_null("/root/Game")
	if game != null:
		game.show_banner(_banner_text())
		if is_secret and game.has_method("found_secret"):
			game.found_secret()
		if is_secret and banner == "":
			game.show_banner("SECRET")
	queue_free()


func _apply(player: Node) -> bool:
	match kind:
		Kind.HEALTH:
			if player.has_node("Health"):
				return (player.get_node("Health") as Health).heal(amount) > 0
		Kind.ARMOR:
			if player.has_node("Health"):
				return (player.get_node("Health") as Health).add_armor(amount) > 0
		Kind.AMMO:
			if player.has_node("Loadout"):
				return (player.get_node("Loadout") as Loadout).add_ammo(ammo_type, amount) > 0
		Kind.WEAPON:
			if player.has_node("Loadout"):
				var loadout: Loadout = player.get_node("Loadout")
				loadout.unlock(weapon_slot, true)
				if ammo_type != &"" and amount > 0:
					loadout.add_ammo(ammo_type, amount)
				return true
	return false


func _banner_text() -> String:
	if banner != "":
		return banner
	match kind:
		Kind.HEALTH:
			return "+%d" % amount
		Kind.ARMOR:
			return "AR +%d" % amount
		Kind.AMMO:
			return _ammo_word()
		Kind.WEAPON:
			return "SHOTGUN" if weapon_slot == 1 else "NAILER"
	return "OK"


func _ammo_word() -> String:
	match ammo_type:
		&"shells":
			return "SHELLS"
		&"nails":
			return "NAILS"
		_:
			return "BULLETS"


func _color() -> Color:
	match kind:
		Kind.HEALTH:
			return Color(0.72, 0.18, 0.16)
		Kind.ARMOR:
			return Color(0.28, 0.42, 0.3)
		Kind.WEAPON:
			return Color(0.22, 0.18, 0.14) if weapon_slot == 1 else Color(0.4, 0.48, 0.28)
		_:
			match ammo_type:
				&"shells":
					return Color(0.62, 0.22, 0.12)
				&"nails":
					return Color(0.45, 0.5, 0.32)
				_:
					return Color(0.72, 0.58, 0.22)


func _mesh_size() -> Vector3:
	if kind == Kind.WEAPON:
		return Vector3(0.34, 0.12, 0.7)
	return Vector3(0.32, 0.22, 0.32)
