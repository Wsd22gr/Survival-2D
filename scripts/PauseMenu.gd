extends CanvasLayer

var dim: ColorRect
var panel: Panel
var overlay_root: Control
var title: Label
var info: Label
var content: VBoxContainer
var page := "pause"
var confirm_action := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_ui()
	visible = false


func _build_ui() -> void:
	overlay_root = Control.new()
	overlay_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)

	dim = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.02, 0.03, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.add_child(dim)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -230
	panel.offset_top = -255
	panel.offset_right = 230
	panel.offset_bottom = 255
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.09, 0.98)
	style.border_color = Color(0.65, 0.47, 0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(24)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 18
	panel.add_theme_stylebox_override("panel", style)
	overlay_root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 22
	layout.offset_top = 18
	layout.offset_right = -22
	layout.offset_bottom = -18
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)
	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", Color(0.96, 0.81, 0.48))
	layout.add_child(title)
	info = Label.new()
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 12)
	info.add_theme_color_override("font_color", Color(0.72, 0.79, 0.79))
	layout.add_child(info)
	var separator := HSeparator.new()
	layout.add_child(separator)
	content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	layout.add_child(content)
	_show_page("pause")


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		return
	get_viewport().set_input_as_handled()
	if not visible:
		open_menu()
	elif page != "pause":
		_show_page("pause")
	else:
		resume_game()


func open_menu() -> void:
	visible = true
	page = "pause"
	get_tree().paused = true
	_show_page("pause")
	overlay_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(overlay_root, "modulate:a", 1.0, 0.2)


func resume_game() -> void:
	get_tree().paused = false
	visible = false


func _show_page(next_page: String) -> void:
	page = next_page
	title.text = "PAUZA" if page == "pause" else "USTAWIENIA" if page == "settings" else "STEROWANIE" if page == "controls" else "POTWIERDŹ"
	info.text = "Poziom %d  ·  zapis: %s" % [Game.level, Game.last_saved_at if Game.last_saved_at != "" else "brak"] if page == "pause" else ""
	for child in content.get_children():
		child.queue_free()
	match page:
		"pause":
			_add_button("Wznów grę", resume_game)
			_add_button("Zapisz grę", _save_game)
			_add_button("Wczytaj zapis", _confirm_load)
			_add_button("Ustawienia", func() -> void: _show_page("settings"))
			_add_button("Sterowanie", func() -> void: _show_page("controls"))
			_add_button("Powrót do menu głównego", func() -> void: _ask_leave("menu"))
			_add_button("Wyjdź z gry", func() -> void: _ask_leave("quit"))
		"settings":
			_add_volume_slider("Główna głośność", "Master")
			_add_volume_slider("Muzyka", "Music")
			_add_volume_slider("Efekty dźwiękowe", "SFX")
			_add_button("Wróć", func() -> void: _show_page("pause"))
		"controls":
			var controls := Label.new()
			controls.text = "A / D lub strzałki  —  ruch\nSpacja  —  skok\nJ / lewy przycisk myszy  —  atak\nF  —  strzał z łuku\nE  —  interakcja / checkpoint / drabina\nW / S lub ↑ / ↓  —  wspinaczka\nQ  —  użyj przedmiotu lub załóż zbroję\n1–8  —  wybór paska · I  —  ekwipunek\nC  —  rzemiosło · G  —  budowanie\nESC  —  pauza / powrót"
			controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			controls.add_theme_font_size_override("font_size", 14)
			content.add_child(controls)
			_add_button("Wróć", func() -> void: _show_page("pause"))
		"confirm":
			var prompt := Label.new()
			prompt.text = "Wczytanie lub opuszczenie gry może utracić postęp od ostatniego zapisu."
			prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(prompt)
			_add_button("Zapisz i kontynuuj", func() -> void: _leave_game(true))
			_add_button("Kontynuuj bez zapisu", func() -> void: _leave_game(false))
			_add_button("Anuluj", func() -> void: _show_page("pause"))
		"confirm_load":
			var prompt := Label.new()
			prompt.text = "Bieżąca rozgrywka zostanie zastąpiona ostatnim zapisem."
			prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(prompt)
			_add_button("Wczytaj zapis", _load_game)
			_add_button("Anuluj", func() -> void: _show_page("pause"))


func _add_button(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 38)
	button.add_theme_font_size_override("font_size", 15)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.17, 0.18)
	style.border_color = Color(0.34, 0.48, 0.43)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.19, 0.26, 0.24)
	hover.border_color = Color(0.93, 0.72, 0.36)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(action)
	content.add_child(button)


func _add_volume_slider(label_text: String, bus_name: String) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(160, 24)
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index >= 0:
		slider.value = Game.audio_volume(bus_name)
		slider.value_changed.connect(func(value: float) -> void:
			Game.set_audio_volume(bus_name, value)
		)
	else:
		slider.value = 1.0
		slider.editable = false
	row.add_child(slider)
	content.add_child(row)


func _save_game() -> bool:
	var saved := Game.save_current_game(true)
	_show_page("pause")
	if not saved:
		info.text = "Nie udało się zapisać gry."
	return saved


func _confirm_load() -> void:
	if not FileAccess.file_exists(Game.SAVE_PATH) and not FileAccess.file_exists(Game.SAVE_BACKUP_PATH):
		Game.log_message.emit("Nie znaleziono zapisu gry.")
		return
	_show_page("confirm_load")


func _load_game() -> void:
	if not Game.load_game():
		Game.log_message.emit("Nie udało się wczytać zapisu.")
		_show_page("pause")
		return
	var world := get_parent()
	if world.has_method("restore_saved_world"):
		world.restore_saved_world()
	_show_page("pause")
	Game.log_message.emit("Wczytano zapis · %s · poziom %d" % [Game.last_saved_at, Game.level])


func _ask_leave(action: String) -> void:
	confirm_action = action
	_show_page("confirm")


func _leave_game(save_first: bool) -> void:
	if save_first and not Game.save_current_game(true):
		_show_page("pause")
		info.text = "Nie udało się zapisać — pozostajesz w grze."
		return
	get_tree().paused = false
	visible = false
	if confirm_action == "quit":
		get_tree().quit()
	else:
		var error := get_tree().change_scene_to_file("res://MainMenu.tscn")
		if error != OK:
			push_error("Nie można wrócić do menu głównego: %s" % error_string(error))
