extends SceneTree

var errors := 0
var hits := []


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		printerr("[FAIL] ", label)


func _run() -> void:
	var inv := Inventory.new(12)
	var other := Inventory.new(34)
	for bag in [inv, other]:
		bag.reset()
		bag.offer()
	check(not inv.claim(other.drop), "cannot steal")
	var uid := inv.drop
	check(inv.claim(uid) and not inv.claim(uid), "claim once")
	for item in ["fire", "sword", "circle"]:
		check(inv.change("equip", {"uid": inv.copies.find_key(item)}), "attach " + item)
	inv.change("select", {"slot": 2})
	check(not inv.change("equip", {"uid": uid}), "cannot duplicate")
	check(inv.staff.is_basic_staff_only(), "empty hand")
	inv.change("select", {"slot": 1})
	var replica := Inventory.new(12)
	check(not replica.restore(other.revision, other.private_state()), "wrong owner")
	check(replica.restore(inv.revision, inv.private_state()) and replica.appearance() == inv.appearance(), "copy")
	check(not replica.restore(inv.revision, inv.private_state()), "stale")
	var stats := RuneAttack.new()
	for amount in [12, 12, 20]:
		check(stats.spend(inv.appearance()).damage == amount, "three-hit combo")
	check(stats.mana == 91, "sword mana")
	stats.tick(1.0)
	check(stats.mana == 99, "regen")
	var targets := []
	for z in [-1, -2, 1]:
		var unit := preload("res://enemies/infantry.tscn").instantiate()
		root.add_child(unit)
		unit.position.z = z
		unit.health.entity_id = 50 + z
		targets.append(unit)
	for clip in ["walk", "prepare", "hit", "fall"]:
		check(targets[0].clips.has_animation(clip), "infantry " + clip)
	check(targets[0].get_node("Model/HeroRig/Skeleton3D").find_bone("hand_r") >= 0, "shared rig")
	var runner := AttackRunner.new()
	root.add_child(runner)
	for with_circle in [false, true]:
		if with_circle:
			inv.change("equip", {"uid": uid})
		else:
			inv.change("remove", {"index": 2})
		for unit in targets:
			unit.health.reset_health()
		var profile := RuneAttack.new().spend(inv.appearance())
		runner.try_start_staff_attack(Vector3.ZERO, Vector3.FORWARD, null, profile)
		runner.step(0.5, targets)
		check(targets[0].health.current_health == 18, "front")
		check(targets[2].health.current_health == (18 if with_circle else 30), "rear with circle")
	inv.change("equip", {"uid": inv.copies.find_key("mage")})
	check(inv.appearance().weapon == 2 and inv.appearance().circle, "swap weapon, keep circle")
	for pierce in [false, true]:
		hits.clear()
		var profile := stats.spend(inv.appearance())
		check(profile.damage == 25 and profile.clip == "cast", "spell")
		var ball := preload("res://combat/orb.gd").new()
		root.add_child(ball)
		ball.launch({"forward": Vector3.FORWARD, "origin": Vector3.ZERO, "player": 12,
			"circle": pierce, "attack": 1}, Color.CYAN)
		for i in 40:
			if not ball.advance(0.016, targets, _hit):
				break
		check(hits == ([49, 48] if pierce else [49]), "each enemy once")
		ball.free()
	check(stats.mana == 69, "spell mana")
	stats.mana = 1
	var fallback := stats.spend(inv.appearance())
	check(fallback.low and fallback.damage == 10 and not fallback.circle and stats.mana == 1, "free fallback")
	var view := preload("res://art/hero/hero_view.tscn").instantiate()
	root.add_child(view)
	for kind in [1, 2, 1, 2, 0]:
		view.equip(kind, 1)
		check(view.tip.get_child_count() == mini(1, kind), "no stacked heads")
		if kind != 0:
			var tint := false
			for part in view.tip.find_children("*", "MeshInstance3D", true, false):
				tint = tint or (part.material_override != null and part.material_override.albedo_color.is_equal_approx(HeroView.COLORS[1]))
			check(tint, "element tint")
	for clip in ["slash_1", "slash_2", "slash_3", "cast"]:
		check(view.clips.has_animation(clip), "clip " + clip)
	if errors == 0:
		print("[PASS] T23-T28 inventory, attacks, comparison and visuals")
	quit(0 if errors == 0 else 1)


func _hit(unit: Node, _source: int, _serial: int) -> void:
	hits.append(unit.health.entity_id)
