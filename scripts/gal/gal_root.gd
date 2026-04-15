extends Control

const START_SCENARIO_PATH := "res://data/gal/scenarios/prologue.json"

@onready var _scenario_runner = $Controllers/ScenarioRunner
@onready var _presentation_director = $Controllers/PresentationDirector
@onready var _ui_controller = $Controllers/UiController
@onready var _save_manager = $Controllers/SaveManager


func _ready() -> void:
	_presentation_director.setup()
	_save_manager.setup()
	_ui_controller.setup(GalSession)
	_scenario_runner.setup(GalSession, _ui_controller, _presentation_director)
	_connect_signals()
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.set_help_text("Advance: Enter / Space / Left Click   Backlog: Tab   Menu: Esc   Auto: A   Skip: S")
	await _scenario_runner.start_scenario(START_SCENARIO_PATH)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _ui_controller.should_block_pointer_advance():
			return
		_ui_controller.request_advance()
		get_viewport().set_input_as_handled()
		return


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_ui_controller.request_advance()
		KEY_TAB:
			_ui_controller.toggle_backlog()
		KEY_ESCAPE:
			_ui_controller.toggle_system_menu()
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
	_ui_controller.save_requested.connect(_on_save_requested)
	_ui_controller.load_requested.connect(_on_load_requested)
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
	var snapshot: Dictionary = _scenario_runner.build_save_snapshot()
	snapshot["save_meta"] = {
		"last_slot": slot,
	}
	_save_manager.save_slot(slot, snapshot)
	GalSession.save_meta["last_slot"] = slot
	_ui_controller.refresh_save_slots("save", _save_manager.list_slots())
	_ui_controller.show_notification("Saved to slot %d." % slot)


func _on_load_requested(slot: int) -> void:
	var snapshot: Dictionary = _save_manager.load_slot(slot)
	if snapshot.is_empty():
		_ui_controller.show_notification("Slot %d is empty." % slot)
		return

	GalSession.apply_snapshot(snapshot)
	_ui_controller.refresh_save_slots("load", _save_manager.list_slots())
	_ui_controller.show_notification("Loaded slot %d." % slot)
	_ui_controller.close_system_menu()
	await _scenario_runner.restore_snapshot(snapshot)


func _on_auto_toggle_requested() -> void:
	var next_value := not bool(GalSession.preferences.get("auto_mode", false))
	GalSession.set_preference("auto_mode", next_value)
	_ui_controller.show_notification("Auto %s." % ("enabled" if next_value else "disabled"))


func _on_skip_toggle_requested() -> void:
	var next_value := not bool(GalSession.preferences.get("skip_mode", false))
	GalSession.set_preference("skip_mode", next_value)
	_ui_controller.show_notification("Skip %s." % ("enabled" if next_value else "disabled"))


func _on_text_speed_selected(value: float) -> void:
	GalSession.set_text_speed(value)
	_ui_controller.show_notification("Text speed set to %.3fs." % value)


func _on_dialogue_line_revealed(speaker: String, text: String) -> void:
	GalSession.record_backlog_entry(_scenario_runner.get_cursor_key(), speaker, text)


func _on_scenario_finished() -> void:
	_ui_controller.show_notification("End of starter scenario. Open the menu to save/load or replay by restarting.")
