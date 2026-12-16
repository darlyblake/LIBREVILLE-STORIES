extends CanvasLayer
## Menu de pause et réglages rapides accessibles pendant l'exploration.
const SETTINGS_PATH := "user://graphics_settings.cfg"

var _panel: PanelContainer
var _shade: ColorRect
var _main_page: VBoxContainer
var _graphics_page: VBoxContainer
var _quality: OptionButton
var _shadows: CheckButton
var _vegetation: CheckButton
var _fullscreen: CheckButton
var _status: Label
var _is_open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	_build_ui()
	_load_settings()
	_panel.visible = false
	_shade.visible = false

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode != KEY_ESCAPE:
		return
	if _is_open:
		if _graphics_page.visible:
			_show_main()
		else:
			_close_menu()
	else:
		_open_menu()
	get_viewport().set_input_as_handled()

func _open_menu() -> void:
	_is_open = true
	_panel.visible = true
	_shade.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_main()

func _close_menu() -> void:
	_is_open = false
	_panel.visible = false
	_shade.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_ui() -> void:
	_shade = ColorRect.new()
	_shade.color = Color(0.015, 0.025, 0.04, 0.82)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	_panel.add_child(margin)
	var pages := VBoxContainer.new()
	pages.add_theme_constant_override("separation", 14)
	margin.add_child(pages)
	var title := Label.new()
	title.text = "LIBREVILLE STORIES"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.35, 0.72, 1.0))
	pages.add_child(title)
	_main_page = VBoxContainer.new()
	_main_page.add_theme_constant_override("separation", 10)
	pages.add_child(_main_page)
	_add_button(_main_page, "REPRENDRE LA PARTIE", _close_menu)
	_add_button(_main_page, "PARAMÈTRES GRAPHIQUES", _show_graphics)
	_add_button(_main_page, "RELANCER LE JEU", _restart_game)
	_add_button(_main_page, "RETOUR AU MENU PRINCIPAL", _return_to_title)
	_graphics_page = VBoxContainer.new()
	_graphics_page.add_theme_constant_override("separation", 10)
	pages.add_child(_graphics_page)
	var heading := Label.new()
	heading.text = "PARAMÈTRES GRAPHIQUES"
	heading.add_theme_font_size_override("font_size", 18)
	_graphics_page.add_child(heading)
	var quality_label := Label.new()
	quality_label.text = "Profil de qualité"
	_graphics_page.add_child(quality_label)
	_quality = OptionButton.new()
	_quality.add_item("Performance")
	_quality.add_item("Équilibrée")
	_quality.add_item("Élevée")
	_quality.item_selected.connect(_on_quality_selected)
	_graphics_page.add_child(_quality)
	_shadows = CheckButton.new()
	_shadows.text = "Ombres dynamiques"
	_graphics_page.add_child(_shadows)
	_vegetation = CheckButton.new()
	_vegetation.text = "Herbe 3D"
	_graphics_page.add_child(_vegetation)
	_fullscreen = CheckButton.new()
	_fullscreen.text = "Plein écran"
	_graphics_page.add_child(_fullscreen)
	_add_button(_graphics_page, "ENREGISTRER ET APPLIQUER", _save_settings)
	_add_button(_graphics_page, "RETOUR", _show_main)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_color_override("font_color", Color(0.75, 0.82, 0.9))
	pages.add_child(_status)

func _add_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(action)
	parent.add_child(button)

func _show_main() -> void:
	_main_page.visible = true
	_graphics_page.visible = false
	_status.text = "Échap : reprendre ou revenir à ce menu."
	if _main_page.get_child_count() > 0:
		(_main_page.get_child(0) as Control).grab_focus()

func _show_graphics() -> void:
	_main_page.visible = false
	_graphics_page.visible = true
	_quality.grab_focus()

func _on_quality_selected(index: int) -> void:
	if index == 0:
		_shadows.button_pressed = false
		_vegetation.button_pressed = false
	elif index == 1:
		_shadows.button_pressed = false
		_vegetation.button_pressed = true
	else:
		_shadows.button_pressed = true
		_vegetation.button_pressed = true

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		_quality.select(clampi(int(config.get_value("graphics", "quality", 1)), 0, 2))
		_shadows.button_pressed = bool(config.get_value("graphics", "shadows", false))
		_vegetation.button_pressed = bool(config.get_value("graphics", "vegetation", true))
		_fullscreen.button_pressed = bool(config.get_value("display", "fullscreen", false))
	else:
		_quality.select(1)
		_shadows.button_pressed = false
		_vegetation.button_pressed = true
		_fullscreen.button_pressed = false

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("graphics", "quality", _quality.selected)
	config.set_value("graphics", "shadows", _shadows.button_pressed)
	config.set_value("graphics", "vegetation", _vegetation.button_pressed)
	config.set_value("display", "fullscreen", _fullscreen.button_pressed)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		_status.text = "Erreur d'enregistrement : %d" % error
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if _fullscreen.button_pressed else DisplayServer.WINDOW_MODE_WINDOWED)
	_apply_live_settings()
	_status.text = "Réglages enregistrés. Les changements de qualité restants seront complets après relance."

func _apply_live_settings() -> void:
	var stack: Array[Node] = [get_tree().root]
	while not stack.is_empty():
		var node: Node = stack.pop_back() as Node
		for child in node.get_children():
			stack.append(child)
		if node is Light3D:
			(node as Light3D).shadow_enabled = _shadows.button_pressed
		if node is Node3D and node.is_in_group("interactive_grass"):
			(node as Node3D).visible = _vegetation.button_pressed

func _restart_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().reload_current_scene()

func _return_to_title() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://game/scenes/menu.tscn")
