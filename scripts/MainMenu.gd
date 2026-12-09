extends Control

var status_label: Label
var dialog: PanelContainer


func _ready() -> void:
	_build_menu()


func _build_menu() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.035, 0.075, 0.09)
	add_child(background)
	var mountains := Polygon2D.new()
	mountains.polygon = PackedVector2Array([
		Vector2(0, 520), Vector2(170, 350), Vector2(330, 490), Vector2(540, 270),
		Vector2(780, 500), Vector2(1000, 320), Vector2(1280, 510), Vector2(1280, 720), Vector2(0, 720),
	])
	mountains.color = Color(0.08, 0.16, 0.17)
	add_child(mountains)
	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_CENTER)
	center.offset_left = -210
	center.offset_top = -190
	center.offset_right = 210
	center.offset_bottom = 190
	center.add_theme_constant_override("separation", 12)
	add_child(center)
	var title := Label.new()
	title.text = "SURVIVAL 2D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.96, 0.78, 0.39))
	center.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Przetrwaj. Eksploruj. Znajdź drogę do domu."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.76, 0.85, 0.82))
	center.add_child(subtitle)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color(0.68, 0.77, 0.76))
	center.add_child(status_label)
	_menu_button(center, "Kontynuuj", _continue_game)
	_menu_button(center, "Nowa gra", _show_new_game_confirmation)
	_menu_button(center, "Wyjdź", func() -> void: get_tree().quit())
	status_label.text = "Zapis: %s · poziom %d" % [Game.last_saved_at if Game.last_saved_at != "" else "brak", Game.level]
	var continue_button := center.get_child(3) as Button
	continue_button.disabled = not Game.loaded_save


func _menu_button(parent: Container, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 44)
	button.add_theme_font_size_override("font_size", 17)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.18, 0.18, 0.95)
	style.border_color = Color(0.47, 0.59, 0.49)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.16, 0.27, 0.24)
	hover.border_color = Color(0.96, 0.75, 0.38)
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(action)
	parent.add_child(button)


func _show_new_game_confirmation() -> void:
	dialog = PanelContainer.new()
	dialog.set_anchors_preset(Control.PRESET_CENTER)
	dialog.offset_left = -210
	dialog.offset_top = -85
	dialog.offset_right = 210
	dialog.offset_bottom = 85
	dialog.add_theme_stylebox_override("panel", _dialog_style())
	add_child(dialog)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	dialog.add_child(layout)
	var prompt := Label.new()
	prompt.text = "Nowa gra zastąpi bieżący zapis. Kontynuować?"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(prompt)
	var actions := HBoxContainer.new()
	layout.add_child(actions)
	_menu_button(actions, "Rozpocznij", _start_new_game)
	_menu_button(actions, "Anuluj", func() -> void: dialog.queue_free())


func _dialog_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.09, 0.98)
	style.border_color = Color(0.65, 0.47, 0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	return style


func _start_new_game() -> void:
	if not Game.new_game():
		return
	var error := get_tree().change_scene_to_file("res://World.tscn")
	if error != OK:
		push_error("Nie można rozpocząć nowej gry: %s" % error_string(error))


func _continue_game() -> void:
	if not Game.load_game():
		status_label.text = "Nie można wczytać zapisu."
		return
	var error := get_tree().change_scene_to_file("res://World.tscn")
	if error != OK:
		push_error("Nie można wczytać świata gry: %s" % error_string(error))
