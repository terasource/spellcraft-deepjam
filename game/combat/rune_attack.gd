class_name RuneAttack
extends RefCounted

var mana := 100.0
var combo := 0
var chain_left := 0.0


func tick(delta: float) -> void:
	mana = minf(100, mana + delta * 8)
	chain_left -= delta
	if chain_left <= 0:
		combo = 0


func spend(loadout: Dictionary) -> Dictionary:
	var weapon: int = loadout.weapon
	var cost: int = [0, 3, 15][weapon]
	var low := mana < cost
	if low:
		weapon = 0
	else:
		mana -= cost
	var damage := 10
	var clip := "staff_hit"
	if weapon == RuneData.WeaponType.SWORD:
		damage = [12, 12, 20][combo]
		clip = "slash_%d" % (combo + 1)
		combo = (combo + 1) % 3
		chain_left = 1.1
	else:
		combo = 0
		if weapon == RuneData.WeaponType.MAGE:
			damage = 25
			clip = "cast"
	return {"weapon": weapon, "damage": damage, "clip": clip, "low": low,
		"element": loadout.element, "circle": weapon != 0 and loadout.circle}
