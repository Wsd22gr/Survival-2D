extends CanvasLayer

const ItemIconScript := preload("res://scripts/ItemIcon.gd")

var last_log := ""
var log_time := 0.0
var panel_targets := {"inventory": false, "craft": false}
var panel_tweens: Dictionary = {}
var position_refresh_time := 0.0
var last_displayed_tile := 2147483647
var last_displayed_depth := -1

@onready var hp_bar: ColorRect = $Root/Bars/HpFill
@onready var hunger_bar: ColorRect = $Root/Bars/HungerFill
@onready var thirst_bar: ColorRect = $Root/Bars/ThirstFill
@onready var xp_bar: ColorRect = $Root/Bars/XpFill
@onready var hp_bg: ColorRect = $Root/Bars/HpBg
@onready var hunger_bg: ColorRect = $Root/Bars/HungerBg
@onready var thirst_bg: ColorRect = $Root/Bars/ThirstBg
@onready var xp_bg: ColorRect = $Root/Bars/XpBg
@onready var stats_label: Label = $Root/Stats
@onready var log_label: Label = $Root/Log
@onready var hotbar: HBoxContainer = $Root/Hotbar
@onready var inv_panel: Panel = $Root/InvPanel
@onready var craft_panel: Panel = $Root/CraftPanel
@onready var inv_grid: GridContainer = $Root/InvPanel/Grid
@onready var craft_list: VBoxContainer = $Root/CraftPanel/Scroll/List


func _ready() -> void:
	Game.stats_changed.connect(_refresh_stats)
	Game.inventory_changed.connect(_refresh_inv)
	Game.log_message.connect(_on_log)
	_style_panel(inv_panel)
	_style_panel(craft_panel)
	$Root/InvPanel/Title.add_theme_font_size_override("font_size", 18)
	$Root/CraftPanel/Title.add_theme_font_size_override("font_size", 18)
	_refresh_stats()
	_refresh_inv()
	inv_panel.visible = false
	craft_panel.visible = false


func _process(delta: float) -> void:
	log_time = maxf(0.0, log_time - delta)
	log_label.modulate.a = clampf(log_time, 0.0, 1.0)
	_sync_panel(inv_panel, "inventory", Game.ui_inventory_open)
	_sync_panel(craft_panel, "craft", Game.ui_craft_open)
	position_refresh_time -= delta
	if position_refresh_time <= 0.0:
		position_refresh_time = 0.25
		var player := get_tree().get_first_node_in_group("player")
		if player:
			var tile := int(floor(player.global_position.x / Game.TILE))
			var depth := _depth_index(tile, player.global_position.y)
			if tile != last_displayed_tile or depth != last_displayed_depth:
				_refresh_stats()


func _set_fill(fill: ColorRect, bg: ColorRect, t: float) -> void:
	fill.size.x = bg.size.x * clampf(t, 0.0, 1.0)


func _refresh_stats() -> void:
	var player := get_tree().get_first_node_in_group("player")
	var tiles := 0
	var world_y := 0.0
	if player:
		tiles = int(player.global_position.x / Game.TILE)
		world_y = player.global_position.y
	var wname := "pięści"
	if Game.equipped_weapon != "":
		wname = Game.item_def(Game.equipped_weapon).name
	var aname := "brak"
	if Game.equipped_armor != "":
		aname = Game.item_def(Game.equipped_armor).name
	var biome_name: String = {
		"plains": "Łąki", "forest": "Las", "desert": "Pustynia",
		"swamp": "Bagna", "snow": "Śnieżne pustkowia",
		"cherry_samurai": "Sakura", "volcanic": "Wulkan",
	}.get(Game.biome_at(tiles), "Nieznany teren")
	var depth_name := "Powierzchnia"
	var depth := _depth_index(tiles, world_y)
	if depth >= 0:
		depth_name = "Jaskinia %d" % (depth + 1)
	last_displayed_tile = tiles
	last_displayed_depth = depth
	stats_label.text = "POZ %d   MOC %d   HP %d/%d\nJedzenie %d   Woda %d   Kratka %d   %s · %s\nBroń: %s   Zbroja: %s\nNastępny boss za ~%d kratek · eksploruj LEWO/PRAWO" % [
		Game.level, Game.player_power(), int(Game.hp), int(Game.max_hp),
		int(Game.hunger), int(Game.thirst), tiles, biome_name, depth_name,
		wname, aname, Game.next_boss_tiles(tiles)
	]
	_set_fill(hp_bar, hp_bg, Game.hp / Game.max_hp)
	_set_fill(hunger_bar, hunger_bg, Game.hunger / 100.0)
	_set_fill(thirst_bar, thirst_bg, Game.thirst / 100.0)
	_set_fill(xp_bar, xp_bg, float(Game.xp) / float(Game.xp_to_level()))


func _depth_index(tile: int, world_y: float) -> int:
	for layer in range(2):
		if world_y >= Game.cave_roof(tile, layer) and world_y <= Game.cave_floor(tile, layer) + 20.0:
			return layer
	return -1


func _on_log(text: String) -> void:
	last_log = text
	log_label.text = text
	log_time = 4.0


func _style_panel(panel: Panel) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.09, 0.97)
	style.border_color = Color(0.35, 0.58, 0.55, 0.95)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	style.shadow_size = 12
	panel.add_theme_stylebox_override("panel", style)


func _sync_panel(panel: Panel, key: String, should_show: bool) -> void:
	if bool(panel_targets[key]) == should_show:
		return
	panel_targets[key] = should_show
	var previous: Tween = panel_tweens.get(key)
	if previous and previous.is_valid():
		previous.kill()
	if should_show:
		panel.visible = true
		panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0 if should_show else 0.0, 0.16)
	panel_tweens[key] = tween
	if not should_show:
		tween.finished.connect(func() -> void:
			if not bool(panel_targets[key]):
				panel.visible = false
		)


func _refresh_inv() -> void:
	_clear_children(hotbar)
	for i in Game.HOTBAR:
		hotbar.add_child(_slot_button(i, true))
	_clear_children(inv_grid)
	for i in Game.INV_SIZE:
		inv_grid.add_child(_slot_button(i, false))
	_clear_children(craft_list)
	for recipe in Game.RECIPES:
		var b := Button.new()
		var def: Dictionary = Game.item_def(recipe.id)
		var rarity: String = str(def.get("rarity", "uncommon" if str(def.get("type", "")) == "weapon" else "common"))
		var need_txt := ""
		for k in recipe.need.keys():
			var required := int(recipe.need[k])
			var available := Game.count_item(str(k))
			need_txt += "%s %d/%d%s   " % [
				Game.item_def(k).name,
				available,
				required,
				"" if available >= required else " (brak)",
			]
		var can_make := Game.can_craft(recipe)
		b.text = "%s · %s\nSkładniki: %s" % [def.name, _rarity_label(rarity), need_txt]
		b.custom_minimum_size = Vector2(0, 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 12)
		b.disabled = not can_make
		b.tooltip_text = "Wytwórz: %s" % def.name
		b.set_meta("item_icon", true)
		b.set_meta("rarity_color", _rarity_color(rarity))
		b.tooltip_text = "%s — %s%s" % [
			def.name,
			_rarity_label(rarity),
			" · efekt: %s" % str(def.get("element", "")) if str(def.get("element", "")) != "" else "",
		]
		_style_card(b, can_make, def.color)
		_add_item_icon(b, str(recipe.id), Vector2(7, 18))
		var recipe_data: Dictionary = recipe
		b.pressed.connect(func() -> void: Game.craft(recipe_data))
		craft_list.add_child(b)


func _slot_button(i: int, is_hot: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(72, 52) if is_hot else Vector2(78, 58)
	b.add_theme_font_size_override("font_size", 10 if is_hot else 11)
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var s = Game.inventory[i]
	var equipped := false
	var accent := Color(0.38, 0.55, 0.62)
	if s == null:
		b.text = "%d\nPusty" % (i + 1) if is_hot else "Pusty"
	else:
		var def: Dictionary = Game.item_def(str(s.id))
		equipped = Game.is_item_equipped(str(s.id))
		accent = def.color
		var rarity: String = str(def.get("rarity", "uncommon" if str(def.get("type", "")) == "weapon" else "common"))
		b.set_meta("rarity_color", _rarity_color(rarity))
		var mark := " ★" if equipped else ""
		b.text = "%d  %s\n×%d" % [i + 1, mark, int(s.count)] if is_hot else "%s%s\n×%d" % [def.name, mark, int(s.count)]
		var bonus_text := ""
		if str(def.get("type", "")) == "weapon":
			bonus_text = " · %d obrażeń · zasięg %d · %s" % [
				int(def.get("damage", 8)),
				int(def.get("attack_range", 38)),
				"%d%% szybkości" % int(round(0.38 / float(def.get("cooldown", 0.38)) * 100.0)),
			]
			if str(def.get("element", "")) != "":
				bonus_text += " · efekt: %s" % str(def.element)
		b.tooltip_text = "%s ×%d%s%s" % [
			def.name, int(s.count), bonus_text,
			" — założony" if equipped else "",
		]
		b.set_meta("item_icon", true)
		_add_item_icon(b, str(s.id), Vector2(5, 14))
	var selected := i == Game.selected_hotbar
	_style_card(b, selected or equipped, accent, selected)
	b.pressed.connect(func() -> void: Game.click_item_at(i))
	return b


func _add_item_icon(parent: Control, item_id: String, icon_position: Vector2) -> void:
	var icon: Control = ItemIconScript.new()
	icon.setup(item_id)
	icon.position = icon_position
	icon.z_index = 2
	parent.add_child(icon)


func _clear_children(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _style_card(button: Button, highlighted: bool, accent: Color, selected := false) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.09, 0.12, 0.14, 0.98).lerp(accent, 0.12)
	var rarity_color: Color = button.get_meta("rarity_color", Color(0.5, 0.55, 0.6))
	normal.border_color = Color(0.96, 0.75, 0.34) if selected else rarity_color
	var border := 3 if selected else 2 if highlighted else 1
	normal.border_width_left = border
	normal.border_width_top = border
	normal.border_width_right = border
	normal.border_width_bottom = border
	normal.corner_radius_top_left = 7
	normal.corner_radius_top_right = 7
	normal.corner_radius_bottom_left = 7
	normal.corner_radius_bottom_right = 7
	normal.content_margin_left = 31 if button.has_meta("item_icon") else 6
	normal.content_margin_right = 6
	normal.content_margin_top = 4
	normal.content_margin_bottom = 4
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = normal.bg_color.lightened(0.12)
	hover.border_color = Color(0.98, 0.86, 0.55)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.94, 0.96, 0.92))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(0.55, 0.57, 0.56))


func _rarity_color(rarity: String) -> Color:
	match rarity:
		"uncommon":
			return Color(0.35, 0.82, 0.45)
		"rare":
			return Color(0.35, 0.68, 1.0)
		"epic":
			return Color(0.72, 0.42, 0.96)
		"legendary":
			return Color(1.0, 0.75, 0.24)
		"mythic":
			return Color(1.0, 0.32, 0.28)
	return Color(0.58, 0.62, 0.67)


func _rarity_label(rarity: String) -> String:
	match rarity:
		"uncommon":
			return "Niezwykły"
		"rare":
			return "Rzadki"
		"epic":
			return "Epicki"
		"legendary":
			return "Legendarny"
		"mythic":
			return "Mityczny"
	return "Zwykły"
