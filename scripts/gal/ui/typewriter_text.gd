extends RichTextLabel

signal reveal_finished

var _character_delay := 0.025
var _elapsed := 0.0
var _revealing := false


func show_line(line: String, character_delay: float, instant: bool = false) -> void:
	text = line
	_character_delay = maxf(character_delay, 0.001)
	_elapsed = 0.0
	_revealing = not instant and not line.is_empty()

	if line.is_empty():
		visible_characters = 0
		call_deferred("_emit_finished")
		return

	if instant:
		visible_characters = get_total_character_count()
		call_deferred("_emit_finished")
		return

	visible_characters = 0


func _process(delta: float) -> void:
	if not _revealing:
		return

	_elapsed += delta
	var target_characters := int(floor(_elapsed / _character_delay))
	visible_characters = mini(target_characters, get_total_character_count())
	if visible_characters >= get_total_character_count():
		complete()


func complete() -> void:
	visible_characters = get_total_character_count()
	if not _revealing and get_total_character_count() > 0:
		return
	_revealing = false
	emit_signal("reveal_finished")


func is_revealing() -> bool:
	return _revealing


func _emit_finished() -> void:
	_revealing = false
	emit_signal("reveal_finished")
