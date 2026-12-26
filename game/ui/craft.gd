extends Control

signal requested(kind: String, data: Dictionary)

const GOLD := Color("ffcf81")
const MINT := Color("77e4cc")
const PALE := Color("e8edf7")
const DIM := Color("afbad3")
const NAMES := ["Element", "Silah", "Davranış", "Etki", "Devam"]
const CENTERS := [Vector2(250, 165), Vector2(408, 259), Vector2(351, 406), Vector2(149, 406), Vector2(92, 259)]

var inv: Inventory
var selected := ""
var detailed := false
var phase := ""
var ready_sent := false
var ready_text := ""


func _panel(rect: Rect2, fill: Color, line: Color) -> void:
	draw_style_box(_box(fill, line), rect)


func _box(fill: Color, line: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = line
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	return style


func _draw() -> void:
	draw_rect(Rect2(-900, -600, 2800, 1800), Color(0.015, 0.026, 0.06, 0.66))
	_panel(Rect2(Vector2.ZERO, size), Color("101a30"), Color("52617c"))
	_panel(Rect2(500, 20, 460, 445), Color("172641"), Color("2a405d"))
	var hub := Vector2(250, 294)
	for pt in CENTERS:
		draw_line(hub + hub.direction_to(pt) * 63, pt, Color("55718a"), 2, true)
	for radius in [56, 63]:
		draw_arc(hub, radius, 0, TAU, 64, GOLD, 1.2, true)


func _label(value: String, pos: Vector2, w: int, font: int, tint: Color, center := false) -> Label:
	var label := Label.new()
	add_child(label)
	label.text = value
	label.position = pos
	label.size.x = w
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font)
	label.add_theme_color_override("font_color", tint)
	if center:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _button(value: String, rect: Rect2, tint: Color, action: Callable) -> Button:
	var b := Button.new()
	add_child(b)
	b.text = value
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", tint)
	b.add_theme_stylebox_override("normal", _box(Color("20314d"), tint.darkened(0.42)))
	b.add_theme_stylebox_override("hover", _box(Color("31486a"), tint))
	b.add_theme_stylebox_override("disabled", _box(Color("142239"), Color("394659")))
	b.pressed.connect(action)
	return b


func _select(uid: String) -> void:
	selected = uid
	detailed = false
	refresh()


func _detail() -> void:
	detailed = not detailed
	refresh()


func refresh() -> void:
	if inv == null:
		return
	for node in get_children():
		remove_child(node)
		node.queue_free()
	var staff := inv.staff
	var slot := staff.active_staff_slot
	_label("Asa atölyesi", Vector2(28, 20), 300, 29, PALE)
	_button("Kapat   Tab", Rect2(345, 24, 125, 36), DIM, hide)
	for i in [1, 2]:
		var title := ["Sopa", "Kılıç", "Büyü"][staff.get_effective_weapon_type(i)] as String
		_button("%d   %s" % [i, title], Rect2(28 + 225*(i-1), 77, 217, 39), MINT if i == slot else DIM,
			requested.emit.bind("select", {"slot": i}))
	_label("ASA\n%d" % slot, Vector2(201, 265), 98, 21, GOLD, true)
	for i in 5:
		var rune := staff.get_rune(slot, i)
		var text := "Kilitli" if i == 4 else ("Zorunlu" if i < 2 else "Boş")
		var tint := GOLD if i < 2 else DIM
		if rune:
			text = rune.display_name
			tint = MINT
		var b := _button("%s\n%s" % [NAMES[i], text], Rect2(CENTERS[i] - Vector2(72, 33), Vector2(144, 66)), tint,
			requested.emit.bind("remove", {"index": i}))
		b.disabled = i == 4
		b.tooltip_text = "Çıkarmak için tıkla" if rune else "Çantadan uygun rünü seç"
	_label("Kişisel çanta", Vector2(526, 36), 395, 23, PALE)
	var available: Array = []
	for uid in inv.copies:
		if uid not in inv.equipped.values():
			available.append(uid)
	if selected not in available:
		selected = available.front() if not available.is_empty() else ""
	for i in available.size():
		var id: String = available[i]
		var rune := RuneCatalog.get_rune(inv.copies[id])
		_button(rune.display_name, Rect2(526 + (i % 3)*139, 83 + floori(i/3.0)*48, 130, 41),
			GOLD if selected == id else PALE, _select.bind(id))
	if not selected.is_empty():
		var rune := RuneCatalog.get_rune(inv.copies[selected])
		_label("%s   /   %s" % [NAMES[rune.slot_type], rune.display_name], Vector2(526, 241), 410, 21, GOLD)
		var description := rune.short_description
		if detailed:
			description = rune.get_class_description(staff.get_effective_weapon_type())
		_label(description, Vector2(526, 280), 407, 17, PALE)
		_button("Genel bilgi" if detailed else "Silah etkisi", Rect2(526, 392, 163, 47), DIM, _detail)
		_button("Asa %d’e tak" % slot, Rect2(701, 392, 233, 47), MINT, requested.emit.bind("equip", {"uid": selected}))
	var guide := "Çantadan bir element ve silah seç. Dolu yuvaya tıklayarak çıkar."
	if phase == "reward":
		guide = "Çember’i seç ve asana tak. Hazır olunca ikinci dalgaya geç."
	elif phase == "battle":
		guide = "Dövüş sürüyor. Tab ile atölyeyi kapat."
	if ready_sent:
		guide = "Seçimin kaydedildi. Tüm oyuncular hazır olunca dalga başlayacak."
	elif not inv.drop.is_empty():
		guide = "Atölyeyi kapat ve E ile kişisel Çember ödülünü al."
	elif phase == "setup" and not staff.is_basic_staff_only():
		guide = "Asan hazır. Diğer asayı da kurabilir veya dalgayı başlatabilirsin."
	_label(guide, Vector2(30, 484), 640, 18, DIM)
	if phase in ["setup", "reward"]:
		_button(ready_text, Rect2(703, 480, 231, 49), GOLD, requested.emit.bind("ready", {})).disabled = ready_sent or staff.is_basic_staff_only() or not inv.drop.is_empty()
