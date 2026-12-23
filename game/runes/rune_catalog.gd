class_name RuneCatalog
extends RefCounted

const RUNE_PATHS: Dictionary = {
	"fire": "res://runes/data/fire.tres",
	"water": "res://runes/data/water.tres",
	"earth": "res://runes/data/earth.tres",
	"air": "res://runes/data/air.tres",
	"sword": "res://runes/data/sword.tres",
	"mage": "res://runes/data/mage.tres",
	"circle": "res://runes/data/circle.tres",
}


static func get_rune(rune_id: String) -> RuneData:
	if not RUNE_PATHS.has(rune_id):
		return null
	var path: String = RUNE_PATHS[rune_id]
	return load(path) as RuneData


static func get_all_ids() -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	for key in RUNE_PATHS.keys():
		ids.append(str(key))
	return ids


static func get_all_runes() -> Array[RuneData]:
	var runes: Array[RuneData] = []
	for key in RUNE_PATHS.keys():
		var rune: RuneData = get_rune(str(key))
		if rune != null:
			runes.append(rune)
	return runes
