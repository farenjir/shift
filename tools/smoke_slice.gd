extends SceneTree

## Headless smoke: load the slice, poke loadout / Shift / Game menus.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var failed := 0
	change_scene_to_file("res://scenes/level_01.tscn")
	await process_frame
	await process_frame
	await process_frame

	var player := root.get_tree().get_first_node_in_group("player")
	failed += _expect(player != null, "player exists")
	if player == null:
		_finish(failed)
		return

	var health: Health = player.get_node("Health")
	failed += _expect(health.current == 100, "start HP 100")
	failed += _expect(health.uses_armor and health.armor == 0, "start AR 0")

	var loadout: Loadout = player.get_node("Loadout")
	failed += _expect(loadout.is_unlocked(0), "pistol unlocked")
	failed += _expect(not loadout.is_unlocked(1), "shotgun locked")
	failed += _expect(not loadout.is_unlocked(2), "nailer locked")
	failed += _expect(loadout.ammo_of(&"bullets") == 40, "start 40 bullets")
	failed += _expect(loadout.get_active() != null and loadout.get_active().display_name == "PISTOL", "active pistol")

	health.take_damage(20)
	failed += _expect(health.current < 100, "damage hits health with no armor")
	health.add_armor(50)
	var hp_before := health.current
	health.take_damage(20)
	failed += _expect(health.armor < 50, "armor absorbs")
	failed += _expect(health.current < hp_before or health.armor < 50, "split damage")

	loadout.unlock(1, true)
	loadout.add_ammo(&"shells", 8)
	failed += _expect(loadout.is_unlocked(1), "shotgun unlock")
	failed += _expect(loadout.slot == 1, "switched to shotgun")
	failed += _expect(loadout.ammo_of(&"shells") == 8, "8 shells")

	var director := root.get_tree().get_first_node_in_group("shift_director")
	failed += _expect(director != null, "shift director")
	if director != null:
		director.enter_room(&"d")
		await process_frame
		failed += _expect(int(director.beat) >= 1, "shift beat 1")
		var game := root.get_node_or_null("/root/Game")
		failed += _expect(game != null and int(game.shifts) >= 1, "Game.shifts 1")
		director.enter_room(&"e")
		await process_frame
		failed += _expect(int(director.beat) >= 2, "shift beat 2")
		failed += _expect(game != null and int(game.shifts) >= 2, "Game.shifts 2")
		var fake := root.get_tree().get_first_node_in_group("shift_beat2")
		failed += _expect(fake == null or not is_instance_valid(fake), "secret 2 wall gone")
		loadout.unlock(2, true)
		failed += _expect(loadout.is_unlocked(2), "nailer unlock after shift")

	var game2 := root.get_node_or_null("/root/Game")
	if game2 != null:
		game2.found_secret()
		game2.found_secret()
		failed += _expect(int(game2.secrets) == 2, "secrets 2/2")
		game2.level_cleared()
		failed += _expect(game2._end_open, "CLEAR overlay")
		game2._hide_menus()
		game2._end_open = false
		root.get_tree().paused = false
		game2.player_died()
		failed += _expect(game2._end_open, "death overlay")

	_finish(failed)


func _expect(cond: bool, label: String) -> int:
	if cond:
		print("OK  ", label)
		return 0
	print("FAIL ", label)
	return 1


func _finish(failed: int) -> void:
	print("SMOKE failed=", failed)
	quit(1 if failed > 0 else 0)
