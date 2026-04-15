extends Control

const START_SCENARIO_PATH := "res://data/gal/scenarios/prologue.json"
const GalText = preload("res://scripts/gal/gal_text.gd")

signal save_load_requested(mode: String)
signal settings_requested

@onready var _scenario_runner = $Controllers/ScenarioRunner
@onready var _presentation_director = $Controllers/PresentationDirector
@onready var _ui_controller = $Controllers/UiController
@onready var _save_manager = $Controllers/SaveManager

var _initialized := false
var _story_active := false
var _story_started := false


func _ready() -> void:
	_initialize_runtime()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _initialized:
		_ui_controller.update_layout(get_viewport().get_visible_rect().size)


func start_new_game() -> void:
	_initialize_runtime()
	_story_started = true
	set_story_active(true)
	_ui_controller.close_backlog()
	_ui_controller.hide_choices()
	_ui_controller.show_notification(GalText.notification_ready())
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.refresh_quick_actions(_save_manager.has_quick_save())
	await _scenario_runner.start_scenario(START_SCENARIO_PATH)


func has_active_story() -> bool:
	return _story_started


func set_story_active(active: bool) -> void:
	_story_active = active
	_scenario_runner.set_runtime_active(active)
	_ui_controller.set_runtime_active(active)


func has_any_saves() -> bool:
	return _save_manager.has_any_slots()


func list_slots() -> Array:
	return _save_manager.list_slots()


func get_continue_snapshot() -> Dictionary:
	return _save_manager.get_continue_slot_data(int(GalSession.save_meta.get("last_slot", 0)))


func save_to_slot(slot: int) -> bool:
	if not _story_started:
		return false
	var snapshot: Dictionary = _scenario_runner.build_save_snapshot()
	snapshot["save_meta"] = {
		"last_slot": slot,
	}
	var payload: Dictionary = _save_manager.save_slot(slot, snapshot)
	if payload.is_empty():
		return false
	GalSession.save_meta["last_slot"] = slot
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.refresh_quick_actions(_save_manager.has_quick_save())
	_ui_controller.show_notification(GalText.save_success(slot))
	return true


func load_from_slot(slot: int) -> bool:
	var snapshot: Dictionary = _save_manager.load_slot(slot)
	if snapshot.is_empty():
		_ui_controller.show_notification(GalText.slot_empty(slot))
		return false
	await load_snapshot(snapshot)
	_ui_controller.show_notification(GalText.load_success(slot))
	return true


func quick_save() -> bool:
	if not _story_started:
		return false
	var snapshot: Dictionary = _scenario_runner.build_save_snapshot()
	var payload: Dictionary = _save_manager.save_quick(snapshot)
	if payload.is_empty():
		return false
	_ui_controller.refresh_quick_actions(true)
	_ui_controller.show_notification(GalText.quick_save_success())
	return true


func quick_load() -> bool:
	var snapshot: Dictionary = _save_manager.load_quick()
	if snapshot.is_empty():
		_ui_controller.show_notification(GalText.quick_load_missing())
		return false
	await load_snapshot(snapshot)
	_ui_controller.refresh_quick_actions(true)
	_ui_controller.show_notification(GalText.quick_load_success())
	return true


func load_snapshot(snapshot: Dictionary) -> void:
	if snapshot.is_empty():
		return
	_initialize_runtime()
	_story_started = true
	set_story_active(true)
	GalSession.apply_snapshot(snapshot)
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.refresh_quick_actions(_save_manager.has_quick_save())
	_ui_controller.close_backlog()
	_ui_controller.hide_choices()
	await _scenario_runner.restore_snapshot(snapshot)


func _initialize_runtime() -> void:
	if _initialized:
		return
	_presentation_director.setup()
	_save_manager.setup()
	_ui_controller.setup(GalSession)
	_scenario_runner.setup(GalSession, _ui_controller, _presentation_director)
	_connect_signals()
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.refresh_quick_actions(_save_manager.has_quick_save())
	_ui_controller.set_help_text(GalText.help_text())
	_ui_controller.update_layout(get_viewport().get_visible_rect().size)
	set_story_active(false)
	_initialized = true


func _input(event: InputEvent) -> void:
	if not _story_active or not visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _ui_controller.should_block_pointer_advance():
			return
		_ui_controller.request_advance()
		get_viewport().set_input_as_handled()
		return


func _unhandled_input(event: InputEvent) -> void:
	if not _story_active or not visible:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_ui_controller.request_advance()
		KEY_TAB:
			_ui_controller.toggle_backlog()
		KEY_ESCAPE:
			_on_settings_requested()
		KEY_A:
			_on_auto_toggle_requested()
		KEY_S:
			_on_skip_toggle_requested()
		_:
			return

	get_viewport().set_input_as_handled()


func _connect_signals() -> void:
	_ui_controller.advance_requested.connect(_on_advance_requested)
	_ui_controller.choice_selected.connect(_on_choice_selected)
	_ui_controller.save_load_page_requested.connect(_on_save_load_requested)
	_ui_controller.save_requested.connect(_on_save_requested)
	_ui_controller.load_requested.connect(_on_load_requested)
	_ui_controller.quick_save_requested.connect(_on_quick_save_requested)
	_ui_controller.quick_load_requested.connect(_on_quick_load_requested)
	_ui_controller.auto_toggle_requested.connect(_on_auto_toggle_requested)
	_ui_controller.skip_toggle_requested.connect(_on_skip_toggle_requested)
	_ui_controller.text_speed_selected.connect(_on_text_speed_selected)
	_ui_controller.dialogue_line_revealed.connect(_on_dialogue_line_revealed)
	_scenario_runner.scenario_finished.connect(_on_scenario_finished)


func _on_advance_requested() -> void:
	await _scenario_runner.handle_advance()


func _on_choice_selected(target: String) -> void:
	await _scenario_runner.select_choice(target)


func _on_save_requested(slot: int) -> void:
	save_to_slot(slot)


func _on_load_requested(slot: int) -> void:
	await load_from_slot(slot)


func _on_auto_toggle_requested() -> void:
	var next_value := not bool(GalSession.preferences.get("auto_mode", false))
	GalSession.set_preference("auto_mode", next_value)
	_ui_controller.show_notification(GalText.auto_status(next_value))


func _on_skip_toggle_requested() -> void:
	var next_value := not bool(GalSession.preferences.get("skip_mode", false))
	GalSession.set_preference("skip_mode", next_value)
	_ui_controller.show_notification(GalText.skip_status(next_value))


func _on_text_speed_selected(value: float) -> void:
	GalSession.set_text_speed(value)
	_ui_controller.show_notification(GalText.text_speed_status(value))


func _on_dialogue_line_revealed(speaker: String, text: String) -> void:
	GalSession.record_backlog_entry(_scenario_runner.get_cursor_key(), speaker, text)


func _on_scenario_finished() -> void:
	_ui_controller.show_notification(GalText.story_finished())


func _on_save_load_requested(mode: String) -> void:
	emit_signal("save_load_requested", mode)


func _on_quick_save_requested() -> void:
	quick_save()


func _on_quick_load_requested() -> void:
	await quick_load()


func _on_settings_requested() -> void:
	emit_signal("settings_requested")
