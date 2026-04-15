extends Node

const ASSET_MANIFEST_PATH := "res://data/gal/manifests/assets.json"
const PORTRAIT_SLOTS := ["left", "center", "right"]

var _manifest: Dictionary = {}
var _portrait_defaults: Dictionary = {}
var _active_background := ""
var _active_portraits := {}
var _focus_slot := ""
var _active_music := ""

@onready var _stage_root: Control = $"../../StageRoot"
@onready var _background_current: TextureRect = $"../../StageRoot/BackgroundLayer/BackgroundCurrent"
@onready var _background_next: TextureRect = $"../../StageRoot/BackgroundLayer/BackgroundNext"
@onready var _left_portrait: TextureRect = $"../../StageRoot/CharacterLayer/LeftPortrait"
@onready var _center_portrait: TextureRect = $"../../StageRoot/CharacterLayer/CenterPortrait"
@onready var _right_portrait: TextureRect = $"../../StageRoot/CharacterLayer/RightPortrait"
@onready var _flash_overlay: ColorRect = $"../../StageRoot/FxLayer/FlashOverlay"
@onready var _fade_overlay: ColorRect = $"../../StageRoot/FxLayer/FadeOverlay"
@onready var _music_player: AudioStreamPlayer = $"../../StageRoot/AudioLayer/MusicPlayer"
@onready var _sfx_player: AudioStreamPlayer = $"../../StageRoot/AudioLayer/SfxPlayer"


func setup() -> void:
	_manifest = _load_manifest()
	_portrait_defaults = {
		"left": _left_portrait.position,
		"center": _center_portrait.position,
		"right": _right_portrait.position,
	}
	for slot in PORTRAIT_SLOTS:
		var portrait := _portrait_node(slot)
		portrait.modulate.a = 0.0
		portrait.scale = Vector2.ONE
	_active_portraits.clear()


func execute_command(command: Dictionary) -> void:
	match String(command.get("type", "")):
		"bg":
			await set_background(String(command.get("asset", "")), String(command.get("transition", "fade")))
		"sprite":
			await set_portrait(
				String(command.get("slot", "center")),
				String(command.get("asset", "")),
				String(command.get("transition", "fade")),
				String(command.get("action", "show"))
			)
		"effect":
			await play_effect(String(command.get("name", "")), float(command.get("duration", 0.35)))
		"music":
			_play_music(String(command.get("asset", "")), String(command.get("action", "play")))


func set_background(asset_key: String, transition: String = "fade") -> void:
	var texture := _resolve_texture("backgrounds", asset_key)
	if texture == null:
		return

	if _background_current.texture == null or transition == "instant":
		_background_current.texture = texture
		_background_current.modulate.a = 1.0
		_background_next.visible = false
		_active_background = asset_key
		return

	_background_next.texture = texture
	_background_next.visible = true
	_background_next.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_background_next, "modulate:a", 1.0, 0.35)
	tween.parallel().tween_property(_background_current, "modulate:a", 0.0, 0.35)
	await tween.finished
	_background_current.texture = texture
	_background_current.modulate.a = 1.0
	_background_next.visible = false
	_background_next.modulate.a = 0.0
	_active_background = asset_key


func set_portrait(slot: String, asset_key: String, transition: String = "fade", action: String = "show") -> void:
	var portrait := _portrait_node(slot)
	if portrait == null:
		return

	if action == "hide" or asset_key.is_empty():
		var fade_out := create_tween()
		fade_out.tween_property(portrait, "modulate:a", 0.0, 0.18)
		await fade_out.finished
		portrait.texture = null
		portrait.position = _portrait_defaults.get(slot, portrait.position)
		_active_portraits.erase(slot)
		return

	var texture := _resolve_texture("portraits", asset_key)
	if texture == null:
		return

	portrait.texture = texture
	portrait.position = _portrait_defaults.get(slot, portrait.position)
	portrait.scale = Vector2.ONE
	match transition:
		"slide":
			var offset := 70.0 if slot != "right" else -70.0
			portrait.position.x += offset
			portrait.modulate.a = 0.0
			var slide_tween := create_tween()
			slide_tween.tween_property(portrait, "position", _portrait_defaults[slot], 0.35)
			slide_tween.parallel().tween_property(portrait, "modulate:a", 1.0, 0.28)
			await slide_tween.finished
		"fade_up":
			portrait.position.y += 36.0
			portrait.modulate.a = 0.0
			var fade_up := create_tween()
			fade_up.tween_property(portrait, "position", _portrait_defaults[slot], 0.3)
			fade_up.parallel().tween_property(portrait, "modulate:a", 1.0, 0.24)
			await fade_up.finished
		"swap":
			var swap_out := create_tween()
			swap_out.tween_property(portrait, "modulate:a", 0.0, 0.14)
			await swap_out.finished
			portrait.texture = texture
			var swap_in := create_tween()
			swap_in.tween_property(portrait, "modulate:a", 1.0, 0.18)
			await swap_in.finished
		_:
			portrait.modulate.a = 0.0
			var fade_in := create_tween()
			fade_in.tween_property(portrait, "modulate:a", 1.0, 0.22)
			await fade_in.finished

	_active_portraits[slot] = asset_key


func set_speaker_focus(slot: String) -> void:
	_focus_slot = slot
	for current_slot in PORTRAIT_SLOTS:
		var portrait := _portrait_node(current_slot)
		if portrait.texture == null:
			continue
		var active: bool = current_slot == slot
		var focus_tween := create_tween()
		focus_tween.tween_property(portrait, "scale", Vector2.ONE * (1.04 if active else 0.94), 0.18)
		focus_tween.parallel().tween_property(
			portrait,
			"modulate",
			Color(1.0, 1.0, 1.0, 1.0) if active else Color(0.72, 0.74, 0.82, portrait.modulate.a),
			0.18
		)


func play_effect(name: String, duration: float = 0.35) -> void:
	match name:
		"fade_from_black":
			_fade_overlay.visible = true
			_fade_overlay.color.a = 1.0
			var from_black := create_tween()
			from_black.tween_property(_fade_overlay, "color:a", 0.0, maxf(duration, 0.01))
			await from_black.finished
		"fade_to_black":
			_fade_overlay.visible = true
			_fade_overlay.color.a = 0.0
			var to_black := create_tween()
			to_black.tween_property(_fade_overlay, "color:a", 1.0, maxf(duration, 0.01))
			await to_black.finished
		"flash":
			_flash_overlay.color.a = 0.9
			var flash := create_tween()
			flash.tween_property(_flash_overlay, "color:a", 0.0, maxf(duration, 0.01))
			await flash.finished
		"shake":
			var original := _stage_root.position
			var shake := create_tween()
			for offset in [Vector2(18, 0), Vector2(-14, 0), Vector2(10, 0), Vector2(-6, 0), Vector2.ZERO]:
				shake.tween_property(_stage_root, "position", original + offset, maxf(duration / 5.0, 0.02))
			await shake.finished


func get_visual_state() -> Dictionary:
	return {
		"background": _active_background,
		"portraits": _active_portraits.duplicate(true),
		"focus_slot": _focus_slot,
		"music": _active_music,
	}


func restore_visual_state(state: Dictionary) -> void:
	_active_background = String(state.get("background", ""))
	if not _active_background.is_empty():
		_background_current.texture = _resolve_texture("backgrounds", _active_background)
		_background_current.modulate.a = 1.0

	_active_portraits = Dictionary(state.get("portraits", {})).duplicate(true)
	for slot in PORTRAIT_SLOTS:
		var portrait := _portrait_node(slot)
		var asset_key := String(_active_portraits.get(slot, ""))
		if asset_key.is_empty():
			portrait.texture = null
			portrait.modulate.a = 0.0
			continue
		portrait.texture = _resolve_texture("portraits", asset_key)
		portrait.position = _portrait_defaults.get(slot, portrait.position)
		portrait.modulate = Color.WHITE
	_focus_slot = String(state.get("focus_slot", ""))
	if not _focus_slot.is_empty():
		set_speaker_focus(_focus_slot)
	_active_music = String(state.get("music", ""))


func _play_music(asset_key: String, action: String) -> void:
	if action == "stop":
		_music_player.stop()
		_active_music = ""
		return

	_active_music = asset_key
	var stream_path := String(Dictionary(_manifest.get("music", {})).get(asset_key, ""))
	if stream_path.is_empty() or not ResourceLoader.exists(stream_path):
		return

	_music_player.stream = load(stream_path)
	_music_player.play()


func _resolve_texture(category: String, asset_key: String) -> Texture2D:
	var category_manifest := Dictionary(_manifest.get(category, {}))
	var path := String(category_manifest.get(asset_key, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path)


func _portrait_node(slot: String) -> TextureRect:
	match slot:
		"left":
			return _left_portrait
		"right":
			return _right_portrait
		_:
			return _center_portrait


func _load_manifest() -> Dictionary:
	if not FileAccess.file_exists(ASSET_MANIFEST_PATH):
		return {}
	var file := FileAccess.open(ASSET_MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return Dictionary(parsed) if typeof(parsed) == TYPE_DICTIONARY else {}
