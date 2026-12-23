class_name RuneData
extends Resource

enum SlotType {
	ELEMENT = 0,
	WEAPON_TYPE = 1,
	BEHAVIOR = 2,
	IMPACT = 3,
	FOLLOWUP = 4,
}

enum ElementType {
	NONE = 0,
	FIRE = 1,
	WATER = 2,
	EARTH = 3,
	AIR = 4,
}

enum WeaponType {
	NONE = 0,
	SWORD = 1,
	MAGE = 2,
}

@export var id: String = ""
@export var display_name: String = ""
@export var slot_type: SlotType = SlotType.ELEMENT
@export var element_type: ElementType = ElementType.NONE
@export var weapon_type: WeaponType = WeaponType.NONE
@export_multiline var short_description: String = ""
@export_multiline var sword_description: String = ""
@export_multiline var mage_description: String = ""


func is_valid_for_slot(target_slot: SlotType) -> bool:
	return slot_type == target_slot


func get_class_description(active_weapon: WeaponType) -> String:
	match active_weapon:
		WeaponType.SWORD:
			return sword_description if not sword_description.is_empty() else short_description
		WeaponType.MAGE:
			return mage_description if not mage_description.is_empty() else short_description
		_:
			return short_description
