class_name Staff
extends RefCounted

const STAFF_COUNT: int = 2
const SLOT_COUNT: int = 5

var active_staff_slot: int = 1
var followup_slot_unlocked: bool = false

var _staff_slots: Array = []


func _init() -> void:
	_staff_slots = []
	for _i in range(STAFF_COUNT):
		var slots: Array[RuneData] = []
		slots.resize(SLOT_COUNT)
		_staff_slots.append(slots)


func is_valid_staff_slot(staff_slot: int) -> bool:
	return staff_slot >= 1 and staff_slot <= STAFF_COUNT


func select_staff(staff_slot: int) -> bool:
	if not is_valid_staff_slot(staff_slot):
		return false
	active_staff_slot = staff_slot
	return true


func get_active_staff_slot() -> int:
	return active_staff_slot


func can_equip(staff_slot: int, target_slot: RuneData.SlotType, rune: RuneData) -> bool:
	if not is_valid_staff_slot(staff_slot):
		return false
	if rune == null:
		return false
	if target_slot < 0 or target_slot >= SLOT_COUNT:
		return false
	if target_slot == RuneData.SlotType.FOLLOWUP and not followup_slot_unlocked:
		return false
	return rune.is_valid_for_slot(target_slot)


func equip_rune(staff_slot: int, target_slot: RuneData.SlotType, rune: RuneData) -> bool:
	if not can_equip(staff_slot, target_slot, rune):
		return false
	var slots: Array[RuneData] = _staff_slots[staff_slot - 1]
	slots[target_slot] = rune
	return true


func unequip_rune(staff_slot: int, target_slot: RuneData.SlotType) -> RuneData:
	if not is_valid_staff_slot(staff_slot):
		return null
	if target_slot < 0 or target_slot >= SLOT_COUNT:
		return null
	var slots: Array[RuneData] = _staff_slots[staff_slot - 1]
	var removed: RuneData = slots[target_slot]
	slots[target_slot] = null
	return removed


func get_rune(staff_slot: int, target_slot: RuneData.SlotType) -> RuneData:
	if not is_valid_staff_slot(staff_slot):
		return null
	if target_slot < 0 or target_slot >= SLOT_COUNT:
		return null
	var slots: Array[RuneData] = _staff_slots[staff_slot - 1]
	return slots[target_slot]


func get_staff_slots(staff_slot: int) -> Array[RuneData]:
	var result: Array[RuneData] = []
	if not is_valid_staff_slot(staff_slot):
		return result
	var slots: Array[RuneData] = _staff_slots[staff_slot - 1]
	for rune in slots:
		result.append(rune)
	return result


func is_staff_active_capable(staff_slot: int = -1) -> bool:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_valid_staff_slot(slot):
		return false
	var element_rune: RuneData = get_rune(slot, RuneData.SlotType.ELEMENT)
	var weapon_rune: RuneData = get_rune(slot, RuneData.SlotType.WEAPON_TYPE)
	return element_rune != null and weapon_rune != null


func is_basic_staff_only(staff_slot: int = -1) -> bool:
	return not is_staff_active_capable(staff_slot)


func get_effective_weapon_type(staff_slot: int = -1) -> RuneData.WeaponType:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_staff_active_capable(slot):
		return RuneData.WeaponType.NONE
	var weapon_rune: RuneData = get_rune(slot, RuneData.SlotType.WEAPON_TYPE)
	return weapon_rune.weapon_type


func get_effective_element_type(staff_slot: int = -1) -> RuneData.ElementType:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_staff_active_capable(slot):
		return RuneData.ElementType.NONE
	var element_rune: RuneData = get_rune(slot, RuneData.SlotType.ELEMENT)
	return element_rune.element_type


func get_effective_behavior(staff_slot: int = -1) -> RuneData:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_staff_active_capable(slot):
		return null
	return get_rune(slot, RuneData.SlotType.BEHAVIOR)


func get_effective_impact(staff_slot: int = -1) -> RuneData:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_staff_active_capable(slot):
		return null
	return get_rune(slot, RuneData.SlotType.IMPACT)


func get_effective_followup(staff_slot: int = -1) -> RuneData:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_staff_active_capable(slot) or not followup_slot_unlocked:
		return null
	return get_rune(slot, RuneData.SlotType.FOLLOWUP)


func describe_staff(staff_slot: int = -1) -> String:
	var slot: int = _resolve_staff_slot(staff_slot)
	if not is_valid_staff_slot(slot):
		return "Geçersiz asa"
	if is_basic_staff_only(slot):
		return "Asa %d: Temel Sopa" % slot
	var element_rune: RuneData = get_rune(slot, RuneData.SlotType.ELEMENT)
	var weapon_rune: RuneData = get_rune(slot, RuneData.SlotType.WEAPON_TYPE)
	var parts: PackedStringArray = PackedStringArray([element_rune.display_name, weapon_rune.display_name])
	var behavior_rune: RuneData = get_effective_behavior(slot)
	if behavior_rune != null:
		parts.append(behavior_rune.display_name)
	var impact_rune: RuneData = get_effective_impact(slot)
	if impact_rune != null:
		parts.append(impact_rune.display_name)
	var followup_rune: RuneData = get_effective_followup(slot)
	if followup_rune != null:
		parts.append(followup_rune.display_name)
	return "Asa %d: %s" % [slot, " + ".join(parts)]


func _resolve_staff_slot(staff_slot: int) -> int:
	return active_staff_slot if staff_slot == -1 else staff_slot
