extends Control

const GalText = preload("res://scripts/gal/gal_text.gd")

var _page := "start"
var _save_context := "startup"
var _settings_context := "startup"
var _save_mode := "load"

@onready var _story_root: Control = $StoryRoot
@onready var _overlay_shade: ColorRect = $OverlayShade
@onready var _front_end_layer: Control = $FrontEndLayer

@onready var _start_page: Control = $FrontEndLayer/StartPage
@onready var _start_card: PanelContainer = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card
@onready var _start_title: Label = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/TitleLabel
@onready var _start_subtitle: Label = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/SubtitleLabel
@onready var _continue_button: Button = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/ContinueButton
@onready var _new_game_button: Button = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/NewGameButton
@onready var _archive_button: Button = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/ArchiveButton
@onready var _start_settings_button: Button = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/SettingsButton
@onready var _start_status_label: Label = $FrontEndLayer/StartPage/Scroll/Margin/Center/Card/Margin/VBox/StatusLabel

@onready var _save_load_page: Control = $FrontEndLayer/SaveLoadPage
@onready var _save_load_card: PanelContainer = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card
@onready var _save_load_title: Label = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/TitleLabel
@onready var _save_load_hint: Label = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/HintLabel
@onready var _save_mode_button: Button = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/ModeRow/SaveModeButton
@onready var _load_mode_button: Button = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/ModeRow/LoadModeButton
@onready var _save_load_settings_button: Button = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/ActionRow/SettingsButton
@onready var _save_load_title_button: Button = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/ActionRow/TitleButton
@onready var _save_load_back_button: Button = $FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/ActionRow/BackButton
@onready var _slot_buttons: Array[Button] = [
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot1,
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot2,
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot3,
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot4,
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot5,
	$FrontEndLayer/SaveLoadPage/Scroll/Margin/Center/Card/Margin/VBox/Slots/Slot6,
]

@onready var _settings_page: Control = $FrontEndLayer/SettingsPage
@onready var _settings_card: PanelContainer = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card
@onready var _settings_title: Label = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/TitleLabel
@onready var _settings_description: Label = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/DescriptionLabel
@onready var _settings_hint: Label = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/HintLabel
@onready var _speed_label: Label = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/SpeedLabel
@onready var _speed_buttons: Array[Button] = [
	$FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/SpeedRow/SlowButton,
	$FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/SpeedRow/NormalButton,
	$FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/SpeedRow/FastButton,
]
@onready var _auto_checkbox: CheckBox = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/AutoToggle
@onready var _skip_checkbox: CheckBox = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/SkipToggle
@onready var _settings_back_button: Button = $FrontEndLayer/SettingsPage/Scroll/Margin/Center/Card/Margin/VBox/ActionRow/BackButton


func _ready() -> void:
	_wire_buttons()
	_apply_copy()
	_story_root.save_load_requested.connect(_on_story_save_load_requested)
	_story_root.settings_requested.connect(_on_story_settings_requested)
	GalSession.preferences_changed.connect(_on_preferences_changed)
	_update_layout(get_viewport().get_visible_rect().size)
	_refresh_start_page()
	_show_start_page()
	_on_preferences_changed(GalSession.preferences)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_update_layout(get_viewport().get_visible_rect().size)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode != KEY_ESCAPE:
		return

	match _page:
		"save_load":
			_handle_save_load_back()
		"settings":
			_handle_settings_back()
		_:
			return

	get_viewport().set_input_as_handled()


func _wire_buttons() -> void:
	_continue_button.pressed.connect(_on_continue_pressed)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	_archive_button.pressed.connect(_on_archive_pressed)
	_start_settings_button.pressed.connect(_on_start_settings_pressed)
	_save_mode_button.pressed.connect(_on_save_mode_pressed)
	_load_mode_button.pressed.connect(_on_load_mode_pressed)
	_save_load_settings_button.pressed.connect(_on_save_load_settings_pressed)
	_save_load_title_button.pressed.connect(_on_save_load_title_pressed)
	_save_load_back_button.pressed.connect(_handle_save_load_back)
	_settings_back_button.pressed.connect(_handle_settings_back)
	_auto_checkbox.toggled.connect(_on_auto_toggled)
	_skip_checkbox.toggled.connect(_on_skip_toggled)
	_speed_buttons[0].pressed.connect(_on_speed_selected.bind(0.045))
	_speed_buttons[1].pressed.connect(_on_speed_selected.bind(0.025))
	_speed_buttons[2].pressed.connect(_on_speed_selected.bind(0.01))
	for index in range(_slot_buttons.size()):
		_slot_buttons[index].pressed.connect(_on_slot_pressed.bind(index + 1))


func _apply_copy() -> void:
	_start_title.text = GalText.APP_TITLE
	_start_subtitle.text = GalText.APP_SUBTITLE
	_continue_button.text = GalText.START_CONTINUE
	_new_game_button.text = GalText.START_NEW_GAME
	_archive_button.text = GalText.START_ARCHIVE
	_start_settings_button.text = GalText.START_SETTINGS

	_save_load_title.text = GalText.SAVE_LOAD_TITLE
	_save_mode_button.text = GalText.SAVE_MODE_SAVE
	_load_mode_button.text = GalText.SAVE_MODE_LOAD
	_save_load_settings_button.text = GalText.SAVE_LOAD_TO_SETTINGS
	_save_load_title_button.text = GalText.SAVE_LOAD_RETURN_TITLE

	_settings_title.text = GalText.SETTINGS_TITLE
	_settings_description.text = GalText.SETTINGS_DESCRIPTION
	_speed_label.text = GalText.SETTINGS_SPEED_LABEL
	_speed_buttons[0].text = GalText.SETTINGS_SPEED_SLOW
	_speed_buttons[1].text = GalText.SETTINGS_SPEED_NORMAL
	_speed_buttons[2].text = GalText.SETTINGS_SPEED_FAST
	_auto_checkbox.text = GalText.SETTINGS_AUTO_LABEL
	_skip_checkbox.text = GalText.SETTINGS_SKIP_LABEL


func _update_layout(viewport_size: Vector2) -> void:
	var width := maxf(viewport_size.x, 640.0)
	var card_width := clampf(width - 88.0, 320.0, 760.0)
	var slot_height := 58.0 if width < 900.0 else 50.0

	for card in [_start_card, _save_load_card, _settings_card]:
		card.custom_minimum_size = Vector2(card_width, 0.0)

	for button in [_continue_button, _new_game_button, _archive_button, _start_settings_button]:
		button.custom_minimum_size = Vector2(0.0, 50.0)

	for button in _slot_buttons:
		button.custom_minimum_size = Vector2(0.0, slot_height)

	for button in [_save_mode_button, _load_mode_button, _save_load_settings_button, _save_load_title_button, _save_load_back_button, _settings_back_button]:
		button.custom_minimum_size = Vector2(0.0, 46.0)


func _set_visible_page(page_name: String) -> void:
	_page = page_name
	_start_page.visible = page_name == "start"
	_save_load_page.visible = page_name == "save_load"
	_settings_page.visible = page_name == "settings"
	_front_end_layer.visible = page_name != "story"


func _show_start_page() -> void:
	_story_root.visible = false
	_overlay_shade.visible = false
	_story_root.set_story_active(false)
	_set_visible_page("start")
	_refresh_start_page()


func _show_story_page() -> void:
	_story_root.visible = true
	_overlay_shade.visible = false
	_set_visible_page("story")
	_story_root.set_story_active(true)


func _open_save_load_page(context: String, preferred_mode: String = "") -> void:
	_save_context = context
	if preferred_mode in ["save", "load"]:
		_save_mode = preferred_mode
	else:
		_save_mode = "save" if context == "story" else "load"
	_story_root.visible = context == "story"
	_overlay_shade.visible = context == "story"
	_story_root.set_story_active(false)
	_set_visible_page("save_load")
	_refresh_save_load_page()


func _open_settings_page(context: String) -> void:
	_settings_context = context
	_story_root.visible = context == "story"
	_overlay_shade.visible = context == "story"
	_story_root.set_story_active(false)
	_set_visible_page("settings")
	_refresh_settings_page()


func _refresh_start_page() -> void:
	if _story_root.has_active_story():
		_continue_button.disabled = false
		_start_status_label.text = GalText.continue_live_hint()
		return

	var continue_snapshot: Dictionary = _story_root.get_continue_snapshot()
	var has_continue: bool = not continue_snapshot.is_empty()
	_continue_button.disabled = not has_continue
	_start_status_label.text = GalText.save_load_hint("startup") if has_continue else GalText.continue_unavailable()


func _refresh_save_load_page() -> void:
	_save_load_hint.text = GalText.save_load_hint(_save_context)
	_save_mode_button.disabled = _save_context != "story" or not _story_root.has_active_story()
	_save_mode_button.set_pressed_no_signal(_save_mode == "save")
	_load_mode_button.set_pressed_no_signal(_save_mode == "load")
	_save_load_title_button.visible = _save_context == "story"
	_save_load_back_button.text = GalText.SAVE_LOAD_BACK_TO_STORY if _save_context == "story" else GalText.SAVE_LOAD_BACK_TO_TITLE
	_save_load_settings_button.visible = true
	var slots: Array = _story_root.list_slots()
	for index in range(_slot_buttons.size()):
		var button := _slot_buttons[index]
		var slot_info: Dictionary = slots[index] if index < slots.size() else {}
		button.text = String(slot_info.get("label", GalText.slot_empty(index + 1)))
		button.disabled = _save_mode == "load" and bool(slot_info.get("empty", true))


func _refresh_settings_page() -> void:
	_settings_hint.text = GalText.settings_hint(_settings_context)
	_settings_back_button.text = GalText.SETTINGS_BACK_TO_STORY if _settings_context == "story" else GalText.SETTINGS_BACK_TO_TITLE
	_on_preferences_changed(GalSession.preferences)


func _handle_save_load_back() -> void:
	if _save_context == "story":
		_show_story_page()
	else:
		_show_start_page()


func _handle_settings_back() -> void:
	if _settings_context == "story":
		_show_story_page()
	else:
		_show_start_page()


func _on_continue_pressed() -> void:
	if _story_root.has_active_story():
		_show_story_page()
		return

	var snapshot: Dictionary = _story_root.get_continue_snapshot()
	if snapshot.is_empty():
		_refresh_start_page()
		return
	_story_root.visible = true
	await _story_root.load_snapshot(snapshot)
	_show_story_page()


func _on_new_game_pressed() -> void:
	_story_root.visible = true
	_show_story_page()
	await _story_root.start_new_game()
	_refresh_start_page()
	_refresh_save_load_page()


func _on_archive_pressed() -> void:
	_open_save_load_page("startup")


func _on_start_settings_pressed() -> void:
	_open_settings_page("startup")


func _on_story_save_load_requested(mode: String) -> void:
	_open_save_load_page("story", mode)


func _on_story_settings_requested() -> void:
	_open_settings_page("story")


func _on_save_mode_pressed() -> void:
	if _save_context != "story" or not _story_root.has_active_story():
		return
	_save_mode = "save"
	_refresh_save_load_page()


func _on_load_mode_pressed() -> void:
	_save_mode = "load"
	_refresh_save_load_page()


func _on_save_load_settings_pressed() -> void:
	_open_settings_page(_save_context)


func _on_save_load_title_pressed() -> void:
	_show_start_page()


func _on_slot_pressed(slot: int) -> void:
	if _save_mode == "save":
		if _story_root.save_to_slot(slot):
			_refresh_start_page()
			_refresh_save_load_page()
		return

	var loaded: bool = await _story_root.load_from_slot(slot)
	if loaded:
		_refresh_start_page()
		_show_story_page()


func _on_auto_toggled(enabled: bool) -> void:
	GalSession.set_preference("auto_mode", enabled)


func _on_skip_toggled(enabled: bool) -> void:
	GalSession.set_preference("skip_mode", enabled)


func _on_speed_selected(value: float) -> void:
	GalSession.set_text_speed(value)


func _on_preferences_changed(preferences: Dictionary) -> void:
	_auto_checkbox.set_pressed_no_signal(bool(preferences.get("auto_mode", false)))
	_skip_checkbox.set_pressed_no_signal(bool(preferences.get("skip_mode", false)))
	var text_speed := float(preferences.get("text_speed", 0.025))
	_speed_buttons[0].set_pressed_no_signal(text_speed >= 0.04)
	_speed_buttons[1].set_pressed_no_signal(text_speed < 0.04 and text_speed > 0.012)
	_speed_buttons[2].set_pressed_no_signal(text_speed <= 0.012)
