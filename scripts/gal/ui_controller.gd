extends Node

signal advance_requested
signal choice_selected(target: String)
signal save_requested(slot: int)
signal load_requested(slot: int)
signal auto_toggle_requested
signal skip_toggle_requested
signal text_speed_selected(value: float)
signal dialogue_line_revealed(speaker: String, text: String)

var _session
var _slot_mode := "save"
var _current_speaker := ""
var _current_text := ""

@onready var _speaker_label: Label = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/SpeakerLabel"
@onready var _dialogue_text = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/DialogueText"
@onready var _hint_label: Label = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/HintLabel"
@onready var _notification_label: Label = $"../../UiLayer/HudRoot/NotificationLabel"
@onready var _choice_panel: PanelContainer = $"../../UiLayer/HudRoot/ChoicePanel"
@onready var _choice_buttons: Array[Button] = [
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton1",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton2",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton3",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton4",
]
@onready var _backlog_panel: PanelContainer = $"../../UiLayer/HudRoot/BacklogPanel"
@onready var _backlog_text: RichTextLabel = $"../../UiLayer/HudRoot/BacklogPanel/Margin/VBox/BacklogText"
@onready var _system_panel: PanelContainer = $"../../UiLayer/HudRoot/SystemPanel"
@onready var _slots_title: Label = $"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotsTitle"
@onready var _slot_buttons: Array[Button] = [
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot1",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot2",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot3",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot4",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot5",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot6",
]
@onready var _auto_button: Button = $"../../UiLayer/HudRoot/TopBar/AutoButton"
@onready var _skip_button: Button = $"../../UiLayer/HudRoot/TopBar/SkipButton"


func setup(session_ref) -> void:
	_session = session_ref
	_wire_buttons()
	_dialogue_text.reveal_finished.connect(_on_dialogue_reveal_finished)
	_session.preferences_changed.connect(apply_preferences)
	_session.backlog_changed.connect(refresh_backlog)
	apply_preferences(_session.preferences)
	refresh_backlog(_session.backlog)
	_choice_panel.visible = false
	_backlog_panel.visible = false
	_system_panel.visible = false
	show_notification("Demo framework ready.")


func show_dialogue(speaker: String, line: String, instant: bool = false) -> void:
	_current_speaker = speaker
	_current_text = line
	_speaker_label.text = speaker if not speaker.is_empty() else "Narration"
	_dialogue_text.show_line(line, float(_session.preferences.get("text_speed", 0.025)), instant)
	_choice_panel.visible = false


func is_revealing() -> bool:
	return _dialogue_text.is_revealing()


func complete_reveal() -> void:
	_dialogue_text.complete()


func request_advance() -> void:
	if is_modal_open():
		return
	emit_signal("advance_requested")


func should_block_pointer_advance() -> bool:
	var hovered := get_viewport().call("gui_get_hovered_control") as Control
	if hovered == null:
		return false
	return _control_blocks_pointer_advance(hovered)


func show_choices(choices: Array) -> void:
	_choice_panel.visible = true
	_backlog_panel.visible = false
	_system_panel.visible = false
	for index in range(_choice_buttons.size()):
		var button := _choice_buttons[index]
		if index < choices.size():
			var choice: Dictionary = choices[index]
			button.visible = true
			button.text = String(choice.get("text", "Continue"))
			button.set_meta("target", String(choice.get("target", "")))
		else:
			button.visible = false
			button.set_meta("target", "")


func hide_choices() -> void:
	_choice_panel.visible = false


func refresh_backlog(entries: Array) -> void:
	var lines: PackedStringArray = []
	for entry in entries:
		var speaker := String(entry.get("speaker", "Narration"))
		lines.append("%s: %s" % [speaker, String(entry.get("text", ""))])
	_backlog_text.text = "\n\n".join(lines)


func toggle_backlog() -> void:
	if _choice_panel.visible:
		return
	_backlog_panel.visible = not _backlog_panel.visible
	if _backlog_panel.visible:
		_system_panel.visible = false


func close_backlog() -> void:
	_backlog_panel.visible = false


func toggle_system_menu() -> void:
	_system_panel.visible = not _system_panel.visible
	if _system_panel.visible:
		_backlog_panel.visible = false


func close_system_menu() -> void:
	_system_panel.visible = false


func refresh_save_slots(mode: String, slots: Array) -> void:
	_slot_mode = mode
	_slots_title.text = "Slots (%s)" % mode.capitalize()
	for index in range(_slot_buttons.size()):
		var button := _slot_buttons[index]
		if index < slots.size():
			var slot_info: Dictionary = slots[index]
			button.visible = true
			button.text = String(slot_info.get("label", "Slot %d" % (index + 1)))
			button.set_meta("slot", int(slot_info.get("slot", index + 1)))
		else:
			button.visible = false
			button.set_meta("slot", index + 1)


func apply_preferences(preferences: Dictionary) -> void:
	_auto_button.text = "Auto %s" % ("ON" if bool(preferences.get("auto_mode", false)) else "OFF")
	_skip_button.text = "Skip %s" % ("ON" if bool(preferences.get("skip_mode", false)) else "OFF")
	_hint_label.text = "Advance: Enter / Space / Left Click   Backlog: Tab   Menu: Esc   Auto: A   Skip: S"


func set_help_text(text_value: String) -> void:
	_hint_label.text = text_value


func show_notification(text_value: String) -> void:
	_notification_label.text = text_value


func is_modal_open() -> bool:
	return _choice_panel.visible or _backlog_panel.visible or _system_panel.visible


func _control_blocks_pointer_advance(control: Control) -> bool:
	var current: Node = control
	while current != null:
		if current is BaseButton:
			return true
		if current is Range:
			return true
		if current is LineEdit or current is TextEdit:
			return true
		if current is ItemList or current is Tree or current is TabBar:
			return true
		current = current.get_parent()
	return false


func _wire_buttons() -> void:
	if not _auto_button.pressed.is_connected(_on_auto_button_pressed):
		_auto_button.pressed.connect(_on_auto_button_pressed)
		_skip_button.pressed.connect(_on_skip_button_pressed)
		$"../../UiLayer/HudRoot/TopBar/BacklogButton".pressed.connect(toggle_backlog)
		$"../../UiLayer/HudRoot/TopBar/MenuButton".pressed.connect(toggle_system_menu)
		$"../../UiLayer/HudRoot/BacklogPanel/Margin/VBox/CloseBacklogButton".pressed.connect(toggle_backlog)
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/SaveModeButton".pressed.connect(_on_save_mode_pressed)
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/LoadModeButton".pressed.connect(_on_load_mode_pressed)
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/CloseSystemButton".pressed.connect(toggle_system_menu)
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/SlowButton".pressed.connect(_on_speed_selected.bind(0.045))
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/NormalButton".pressed.connect(_on_speed_selected.bind(0.025))
		$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/FastButton".pressed.connect(_on_speed_selected.bind(0.01))
		for button in _choice_buttons:
			button.pressed.connect(_on_choice_button_pressed.bind(button))
		for button in _slot_buttons:
			button.pressed.connect(_on_slot_button_pressed.bind(button))


func _on_dialogue_reveal_finished() -> void:
	emit_signal("dialogue_line_revealed", _current_speaker, _current_text)


func _on_choice_button_pressed(button: Button) -> void:
	emit_signal("choice_selected", String(button.get_meta("target", "")))


func _on_slot_button_pressed(button: Button) -> void:
	var slot := int(button.get_meta("slot", 0))
	if slot <= 0:
		return
	if _slot_mode == "save":
		emit_signal("save_requested", slot)
	else:
		emit_signal("load_requested", slot)


func _on_auto_button_pressed() -> void:
	emit_signal("auto_toggle_requested")


func _on_skip_button_pressed() -> void:
	emit_signal("skip_toggle_requested")


func _on_save_mode_pressed() -> void:
	_slot_mode = "save"
	_slots_title.text = "Slots (Save)"


func _on_load_mode_pressed() -> void:
	_slot_mode = "load"
	_slots_title.text = "Slots (Load)"


func _on_speed_selected(value: float) -> void:
	emit_signal("text_speed_selected", value)
