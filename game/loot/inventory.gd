class_name Inventory
extends RefCounted

signal staff_changed(peer_id: int, slot: int)

var owner_id: int
var staff := Staff.new()
var copies := {}
var equipped := {}
var revision := 0
var drop := ""
var _serial := 0


func _init(id: int = 0) -> void:
	owner_id = id


func reset() -> void:
	copies.clear()
	equipped.clear()
	drop = ""
	staff = Staff.new()
	for kind in RuneCatalog.get_all_ids():
		if kind != "circle":
			copies[_uid()] = kind
	revision += 1


func _uid() -> String:
	_serial += 1
	return "%d-%d" % [owner_id, _serial]


func offer() -> void:
	if drop.is_empty() and not copies.values().has("circle"):
		drop = _uid()
		revision += 1


func claim(id: String) -> bool:
	if drop.is_empty() or id != drop:
		return false
	copies[id] = "circle"
	drop = ""
	revision += 1
	return true


func slot_key(slot: int, index: int) -> int:
	return (slot - 1) * Staff.SLOT_COUNT + index


func change(kind: String, data: Dictionary) -> bool:
	var slot := staff.active_staff_slot
	if kind == "select":
		if not data.get("slot") is int or not staff.select_staff(data.slot):
			return false
	elif kind == "equip":
		var id: Variant = data.get("uid")
		if not id is String or not copies.has(id) or equipped.values().has(id):
			return false
		var rune := RuneCatalog.get_rune(copies[id])
		if not staff.equip_rune(slot, rune.slot_type, rune):
			return false
		equipped[slot_key(slot, rune.slot_type)] = id
	elif kind == "remove":
		var idx: Variant = data.get("index")
		if not idx is int or idx < 0 or idx >= Staff.SLOT_COUNT:
			return false
		if staff.unequip_rune(slot, idx) == null:
			return false
		equipped.erase(slot_key(slot, idx))
	else:
		return false
	revision += 1
	staff_changed.emit(owner_id, staff.active_staff_slot)
	return true


func appearance() -> Dictionary:
	return {"weapon": staff.get_effective_weapon_type(), "element": staff.get_effective_element_type(),
		"circle": staff.get_effective_behavior() != null, "slot": staff.active_staff_slot}


func private_state() -> Dictionary:
	return {"owner": owner_id, "items": copies.duplicate(), "equipped": equipped.duplicate(),
		"active": staff.active_staff_slot, "drop": drop}


func restore(version: int, data: Dictionary) -> bool:
	if data.owner != owner_id or version <= revision:
		return false
	revision = version
	copies = data.items.duplicate()
	equipped = data.equipped.duplicate()
	drop = data.drop
	staff = Staff.new()
	staff.select_staff(data.active)
	for key in equipped:
		var rune := RuneCatalog.get_rune(copies[equipped[key]])
		staff.equip_rune(1 + floori(float(key) / 5), rune.slot_type, rune)
	return true
