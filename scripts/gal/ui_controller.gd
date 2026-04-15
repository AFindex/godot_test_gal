extends Node

signal advance_requested
signal choice_selected(target: String)
signal save_load_page_requested(mode: String)
signal save_requested(slot: int)
signal load_requested(slot: int)
signal quick_save_requested
signal quick_load_requested
signal auto_toggle_requested
signal skip_toggle_requested
signal text_speed_selected(value: float)
signal dialogue_line_revealed(speaker: String, text: String)

const GalText = preload("res://scripts/gal/gal_text.gd")

var _session
var _slot_mode := "save"
var _current_speaker := ""
var _current_text := ""

@onready var _speaker_label: Label = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/SpeakerLabel"
@onready var _dialogue_text = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/DialogueText"
@onready var _hint_label: Label = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/HintLabel"
@onready var _action_buttons: HFlowContainer = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons"
@onready var _notification_label: Label = $"../../UiLayer/HudRoot/NotificationLabel"
@onready var _top_bar: HBoxContainer = $"../../UiLayer/HudRoot/TopBar"
@onready var _dialogue_panel: PanelContainer = $"../../UiLayer/HudRoot/DialoguePanel"
@onready var _choice_panel: PanelContainer = $"../../UiLayer/HudRoot/ChoicePanel"
@onready var _choice_buttons: Array[Button] = [
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton1",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton2",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton3",
	$"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceButtons/ChoiceButton4",
]
@onready var _backlog_panel: PanelContainer = $"../../UiLayer/HudRoot/BacklogPanel"
@onready var _backlog_text: RichTextLabel = $"../../UiLayer/HudRoot/BacklogPanel/Margin/VBox/BacklogText"
@onready var _backlog_title: Label = $"../../UiLayer/HudRoot/BacklogPanel/Margin/VBox/BacklogTitle"
@onready var _close_backlog_button: Button = $"../../UiLayer/HudRoot/BacklogPanel/Margin/VBox/CloseBacklogButton"
@onready var _system_panel: PanelContainer = $"../../UiLayer/HudRoot/SystemPanel"
@onready var _choice_title: Label = $"../../UiLayer/HudRoot/ChoicePanel/Margin/VBox/ChoiceTitle"
@onready var _slots_title: Label = $"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotsTitle"
@onready var _slot_buttons: Array[Button] = [
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot1",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot2",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot3",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot4",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot5",
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SlotButtons/Slot6",
]
@onready var _continue_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/ContinueActionButton"
@onready var _history_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/HistoryActionButton"
@onready var _save_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/SaveActionButton"
@onready var _load_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/LoadActionButton"
@onready var _quick_save_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/QuickSaveActionButton"
@onready var _quick_load_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/QuickLoadActionButton"
@onready var _auto_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/AutoActionButton"
@onready var _skip_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/SkipActionButton"
@onready var _menu_action_button: Button = $"../../UiLayer/HudRoot/DialoguePanel/Margin/VBox/ActionButtons/MenuActionButton"
@onready var _auto_button: Button = $"../../UiLayer/HudRoot/TopBar/AutoButton"
@onready var _skip_button: Button = $"../../UiLayer/HudRoot/TopBar/SkipButton"
@onready var _backlog_button: Button = $"../../UiLayer/HudRoot/TopBar/BacklogButton"
@onready var _menu_button: Button = $"../../UiLayer/HudRoot/TopBar/MenuButton"


func setup(session_ref) -> void:
	_session = session_ref
	_wire_buttons()
	_dialogue_text.reveal_finished.connect(_on_dialogue_reveal_finished)
	_session.preferences_changed.connect(apply_preferences)
	_session.backlog_changed.connect(refresh_backlog)
	_apply_static_copy()
	update_layout(get_viewport().get_visible_rect().size)
	apply_preferences(_session.preferences)
	refresh_backlog(_session.backlog)
	_choice_panel.visible = false
	_backlog_panel.visible = false
	_system_panel.visible = false
	refresh_quick_actions(false)
	show_notification(GalText.notification_ready())


func show_dialogue(speaker: String, line: String, instant: bool = false) -> void:
	_current_speaker = GalText.speaker_name(speaker)
	_current_text = line
	_speaker_label.text = _current_speaker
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
			button.text = String(choice.get("text", "继续"))
			button.set_meta("target", String(choice.get("target", "")))
		else:
			button.visible = false
			button.set_meta("target", "")


func hide_choices() -> void:
	_choice_panel.visible = false


func refresh_backlog(entries: Array) -> void:
	var lines: PackedStringArray = []
	for entry in entries:
		var speaker := GalText.speaker_name(String(entry.get("speaker", "")))
		lines.append("%s：%s" % [speaker, String(entry.get("text", ""))])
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
	_slots_title.text = GalText.slot_mode_title(mode)
	for index in range(_slot_buttons.size()):
		var button := _slot_buttons[index]
		if index < slots.size():
			var slot_info: Dictionary = slots[index]
			button.visible = true
			button.text = String(slot_info.get("label", GalText.slot_empty(index + 1)))
			button.set_meta("slot", int(slot_info.get("slot", index + 1)))
		else:
			button.visible = false
			button.set_meta("slot", index + 1)


func apply_preferences(preferences: Dictionary) -> void:
	_auto_button.text = GalText.auto_button(bool(preferences.get("auto_mode", false)))
	_skip_button.text = GalText.skip_button(bool(preferences.get("skip_mode", false)))
	_auto_action_button.text = GalText.auto_button(bool(preferences.get("auto_mode", false)))
	_skip_action_button.text = GalText.skip_button(bool(preferences.get("skip_mode", false)))
	_hint_label.text = GalText.help_text()


func set_help_text(text_value: String) -> void:
	_hint_label.text = text_value


func show_notification(text_value: String) -> void:
	_notification_label.text = text_value


func is_modal_open() -> bool:
	return _choice_panel.visible or _backlog_panel.visible or _system_panel.visible


func set_runtime_active(active: bool) -> void:
	_dialogue_text.set_process(active)


func refresh_quick_actions(has_quick_save: bool) -> void:
	_quick_load_action_button.disabled = not has_quick_save


func update_layout(viewport_size: Vector2) -> void:
	var width := maxf(viewport_size.x, 640.0)
	var height := maxf(viewport_size.y, 480.0)
	var side_margin := clampf(width * 0.04, 18.0, 54.0)
	var top_margin := clampf(height * 0.03, 14.0, 34.0)
	var bottom_margin := clampf(height * 0.04, 20.0, 42.0)
	var dialogue_height := clampf(height * 0.35, 220.0, 332.0)
	var panel_width := minf(width - side_margin * 2.0, 680.0)
	var backlog_width := minf(width - side_margin * 2.0, 920.0)
	var backlog_height := clampf(height * 0.70, 260.0, 620.0)

	_top_bar.anchor_left = 0.0
	_top_bar.anchor_right = 1.0
	_top_bar.offset_left = side_margin
	_top_bar.offset_right = -side_margin
	_top_bar.offset_top = top_margin
	_top_bar.offset_bottom = top_margin + 48.0
	_top_bar.add_theme_constant_override("separation", 8 if width < 900.0 else 10)

	for button in [_auto_button, _skip_button, _backlog_button, _menu_button]:
		button.custom_minimum_size = Vector2(86.0 if width < 900.0 else 102.0, 42.0)

	_action_buttons.add_theme_constant_override("h_separation", 8 if width < 920.0 else 10)
	_action_buttons.add_theme_constant_override("v_separation", 8)
	var action_button_width := 86.0 if width < 900.0 else 92.0
	for button in [
		_continue_action_button,
		_history_action_button,
		_save_action_button,
		_load_action_button,
		_quick_save_action_button,
		_quick_load_action_button,
		_auto_action_button,
		_skip_action_button,
		_menu_action_button,
	]:
		button.custom_minimum_size = Vector2(action_button_width, 34.0)

	_notification_label.anchor_left = 0.14 if width < 960.0 else 0.24
	_notification_label.anchor_right = 0.86 if width < 960.0 else 0.76
	_notification_label.offset_top = top_margin + 56.0
	_notification_label.offset_bottom = top_margin + 92.0

	_dialogue_panel.anchor_left = 0.0
	_dialogue_panel.anchor_right = 1.0
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = side_margin
	_dialogue_panel.offset_right = -side_margin
	_dialogue_panel.offset_top = -(dialogue_height + bottom_margin)
	_dialogue_panel.offset_bottom = -bottom_margin

	_choice_panel.anchor_left = 0.5
	_choice_panel.anchor_right = 0.5
	_choice_panel.anchor_top = 0.18
	_choice_panel.anchor_bottom = 0.18
	_choice_panel.offset_left = -panel_width * 0.5
	_choice_panel.offset_right = panel_width * 0.5
	_choice_panel.offset_bottom = clampf(height * 0.40, 220.0, 340.0)

	_backlog_panel.anchor_left = 0.5
	_backlog_panel.anchor_right = 0.5
	_backlog_panel.anchor_top = 0.08
	_backlog_panel.anchor_bottom = 0.08
	_backlog_panel.offset_left = -backlog_width * 0.5
	_backlog_panel.offset_right = backlog_width * 0.5
	_backlog_panel.offset_bottom = backlog_height

	_system_panel.anchor_left = 0.5
	_system_panel.anchor_right = 0.5
	_system_panel.anchor_top = 0.12
	_system_panel.anchor_bottom = 0.12
	_system_panel.offset_left = -panel_width * 0.54
	_system_panel.offset_right = panel_width * 0.54
	_system_panel.offset_bottom = clampf(height * 0.56, 320.0, 520.0)


func _apply_static_copy() -> void:
	_speaker_label.text = GalText.DEFAULT_SPEAKER
	_backlog_button.text = GalText.HUD_BACKLOG
	_menu_button.text = GalText.STORY_MENU_LABEL
	_continue_action_button.text = GalText.DIALOG_CONTINUE
	_history_action_button.text = GalText.DIALOG_HISTORY
	_save_action_button.text = GalText.DIALOG_SAVE
	_load_action_button.text = GalText.DIALOG_LOAD
	_quick_save_action_button.text = GalText.DIALOG_QUICK_SAVE
	_quick_load_action_button.text = GalText.DIALOG_QUICK_LOAD
	_menu_action_button.text = GalText.DIALOG_MENU
	_choice_title.text = "请选择接下来的回应"
	_backlog_title.text = "对话回顾"
	_close_backlog_button.text = "关闭回顾"
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemTitle".text = GalText.SAVE_LOAD_TITLE
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/SaveModeButton".text = GalText.SAVE_MODE_SAVE
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/LoadModeButton".text = GalText.SAVE_MODE_LOAD
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SystemButtons/CloseSystemButton".text = "关闭"
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/SlowButton".text = GalText.SETTINGS_SPEED_SLOW
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/NormalButton".text = GalText.SETTINGS_SPEED_NORMAL
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/SpeedRow/FastButton".text = GalText.SETTINGS_SPEED_FAST
	$"../../UiLayer/HudRoot/SystemPanel/Margin/VBox/MenuHintLabel".text = "这是旧系统面板入口，当前演示以独立页面为主。"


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
		_continue_action_button.pressed.connect(request_advance)
		_history_action_button.pressed.connect(toggle_backlog)
		_save_action_button.pressed.connect(_on_open_save_page_pressed)
		_load_action_button.pressed.connect(_on_open_load_page_pressed)
		_quick_save_action_button.pressed.connect(_on_quick_save_pressed)
		_quick_load_action_button.pressed.connect(_on_quick_load_pressed)
		_auto_action_button.pressed.connect(_on_auto_button_pressed)
		_skip_action_button.pressed.connect(_on_skip_button_pressed)
		_menu_action_button.pressed.connect(_on_open_menu_pressed)
		_auto_button.pressed.connect(_on_auto_button_pressed)
		_skip_button.pressed.connect(_on_skip_button_pressed)
		_backlog_button.pressed.connect(toggle_backlog)
		_menu_button.pressed.connect(_on_open_menu_pressed)
		_close_backlog_button.pressed.connect(toggle_backlog)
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


func _on_open_save_page_pressed() -> void:
	emit_signal("save_load_page_requested", "save")


func _on_open_load_page_pressed() -> void:
	emit_signal("save_load_page_requested", "load")


func _on_open_menu_pressed() -> void:
	emit_signal("save_load_page_requested", "")


func _on_quick_save_pressed() -> void:
	emit_signal("quick_save_requested")


func _on_quick_load_pressed() -> void:
	emit_signal("quick_load_requested")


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
	_slots_title.text = GalText.slot_mode_title("save")


func _on_load_mode_pressed() -> void:
	_slot_mode = "load"
	_slots_title.text = GalText.slot_mode_title("load")


func _on_speed_selected(value: float) -> void:
	emit_signal("text_speed_selected", value)
