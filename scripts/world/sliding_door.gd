extends CSGBox3D

@export var start_open: bool = false
@export var slide_axis: Vector3 = Vector3.UP
@export var slide_distance: float = 2.55
@export var slide_time: float = 1.0
@export var auto_open: bool = true
@export var trigger_size: Vector3 = Vector3(4.5, 3.0, 4.5)

var _closed: Vector3
var _open: bool = false
var _busy: bool = false


func _ready() -> void:
	_closed = position
	use_collision = true
	collision_layer = 1
	collision_mask = 0
	if start_open:
		position = _closed + slide_axis.normalized() * slide_distance
		_open = true
	if auto_open:
		var area := Area3D.new()
		area.collision_layer = 0
		area.collision_mask = 2
		area.monitoring = true
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = trigger_size
		col.shape = box
		area.add_child(col)
		add_child(area)
		area.body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if body.is_in_group("player"):
		open()


func open() -> void:
	if _open or _busy:
		return
	_busy = true
	_open = true
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(&"door")
	var tween := create_tween()
	tween.tween_property(self, "position", _closed + slide_axis.normalized() * slide_distance, slide_time)
	tween.finished.connect(func() -> void:
		_busy = false
		var baker := get_tree().get_first_node_in_group("nav_bake")
		if baker != null and baker.has_method("rebake"):
			baker.rebake()
	)
