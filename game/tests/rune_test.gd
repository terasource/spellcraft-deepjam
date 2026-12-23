extends SceneTree

var _failures: int = 0


func _init() -> void:
	_test_catalog_runes()
	_test_staff_slots_and_rules()

	if _failures == 0:
		print("[PASS] rune_test.gd: all assertions passed.")
		quit(0)
	else:
		printerr("[FAIL] rune_test.gd: %d assertion(s) failed." % _failures)
		quit(1)


func _test_catalog_runes() -> void:
	var expected: Array[String] = ["fire", "water", "earth", "air", "sword", "mage", "circle"]
	var ids: PackedStringArray = RuneCatalog.get_all_ids()
	_check("catalog contains 7 initial runes", ids.size() == 7, str(ids))

	for rune_id in expected:
		var rune: RuneData = RuneCatalog.get_rune(rune_id)
		_check("catalog loads rune '%s'" % rune_id, rune != null, rune_id)
		if rune != null:
			_check("rune '%s' has display_name & short_description" % rune_id, not rune.display_name.is_empty() and not rune.short_description.is_empty(), rune.display_name)

	var circle: RuneData = RuneCatalog.get_rune("circle")
	_check("circle sword desc differs from mage desc", circle.get_class_description(RuneData.WeaponType.SWORD) != circle.get_class_description(RuneData.WeaponType.MAGE), "%s | %s" % [circle.get_class_description(RuneData.WeaponType.SWORD), circle.get_class_description(RuneData.WeaponType.MAGE)])
	_check("circle sword desc matches spec", circle.get_class_description(RuneData.WeaponType.SWORD) == "360° kesik", circle.get_class_description(RuneData.WeaponType.SWORD))
	_check("circle mage desc matches spec", circle.get_class_description(RuneData.WeaponType.MAGE) == "Yavaş, büyük, delici top", circle.get_class_description(RuneData.WeaponType.MAGE))


func _test_staff_slots_and_rules() -> void:
	var staff := Staff.new()
	var fire: RuneData = RuneCatalog.get_rune("fire")
	var water: RuneData = RuneCatalog.get_rune("water")
	var sword: RuneData = RuneCatalog.get_rune("sword")
	var mage: RuneData = RuneCatalog.get_rune("mage")
	var circle: RuneData = RuneCatalog.get_rune("circle")

	# Both staffs start basic-staff-only
	_check("staff 1 starts basic-only", staff.is_basic_staff_only(1), staff.describe_staff(1))
	_check("staff 2 starts basic-only", staff.is_basic_staff_only(2), staff.describe_staff(2))
	_check("invalid staff slot 0 rejected", not staff.select_staff(0), "slot=0")
	_check("invalid staff slot 3 rejected", not staff.select_staff(3), "slot=3")

	# Wrong-tier equip rejection
	_check("reject circle in ELEMENT slot", not staff.equip_rune(1, RuneData.SlotType.ELEMENT, circle), "tier mismatch")
	_check("reject circle in WEAPON_TYPE slot", not staff.equip_rune(1, RuneData.SlotType.WEAPON_TYPE, circle), "tier mismatch")
	_check("reject circle in IMPACT slot", not staff.equip_rune(1, RuneData.SlotType.IMPACT, circle), "tier mismatch")
	_check("reject fire in BEHAVIOR slot", not staff.equip_rune(1, RuneData.SlotType.BEHAVIOR, fire), "tier mismatch")

	# Single mandatory slot still falls back to basic staff
	_check("equip fire on staff 1 element slot", staff.equip_rune(1, RuneData.SlotType.ELEMENT, fire), "fire")
	_check("staff 1 with only element is basic-only", staff.is_basic_staff_only(1), staff.describe_staff(1))
	_check("effective weapon is NONE without weapon rune", staff.get_effective_weapon_type(1) == RuneData.WeaponType.NONE, str(staff.get_effective_weapon_type(1)))

	# Behavior rune alone with element still doesn't activate without weapon type
	_check("equip circle on staff 1 behavior slot", staff.equip_rune(1, RuneData.SlotType.BEHAVIOR, circle), "circle")
	_check("effective behavior null when weapon slot missing", staff.get_effective_behavior(1) == null, "missing weapon")

	# Completing mandatory slots activates staff 1 while staff 2 stays separate & basic-only
	_check("equip sword on staff 1 weapon slot", staff.equip_rune(1, RuneData.SlotType.WEAPON_TYPE, sword), "sword")
	_check("staff 1 is now active-capable", staff.is_staff_active_capable(1), staff.describe_staff(1))
	_check("staff 1 effective weapon is SWORD", staff.get_effective_weapon_type(1) == RuneData.WeaponType.SWORD, str(staff.get_effective_weapon_type(1)))
	_check("staff 1 effective element is FIRE", staff.get_effective_element_type(1) == RuneData.ElementType.FIRE, str(staff.get_effective_element_type(1)))
	_check("staff 1 effective behavior is circle", staff.get_effective_behavior(1) == circle, "circle")
	_check("staff 2 remains basic-only", staff.is_basic_staff_only(2), staff.describe_staff(2))

	# Independent second staff
	staff.equip_rune(2, RuneData.SlotType.ELEMENT, water)
	staff.equip_rune(2, RuneData.SlotType.WEAPON_TYPE, mage)
	_check("select staff 2", staff.select_staff(2), "slot=2")
	_check("active staff is 2 with MAGE", staff.get_effective_weapon_type() == RuneData.WeaponType.MAGE, staff.describe_staff())
	_check("staff 1 unchanged as SWORD", staff.get_effective_weapon_type(1) == RuneData.WeaponType.SWORD, staff.describe_staff(1))

	# Locked FOLLOWUP slot rejects until unlocked
	var followup_dummy := RuneData.new()
	followup_dummy.id = "test_echo"
	followup_dummy.display_name = "Yankı"
	followup_dummy.slot_type = RuneData.SlotType.FOLLOWUP
	_check("reject followup while locked", not staff.equip_rune(1, RuneData.SlotType.FOLLOWUP, followup_dummy), "locked")
	staff.followup_slot_unlocked = true
	_check("accept followup once unlocked", staff.equip_rune(1, RuneData.SlotType.FOLLOWUP, followup_dummy), "unlocked")
	_check("effective followup present when unlocked", staff.get_effective_followup(1) == followup_dummy, "unlocked")

	# Removing mandatory rune reverts to basic staff
	var removed: RuneData = staff.unequip_rune(1, RuneData.SlotType.WEAPON_TYPE)
	_check("unequip returns removed sword rune", removed == sword, "removed")
	_check("staff 1 reverts to basic-only", staff.is_basic_staff_only(1), staff.describe_staff(1))


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
