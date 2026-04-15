extends RefCounted


static func load_scenario(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Scenario file does not exist: %s" % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Unable to open scenario file: %s" % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Scenario file is not a dictionary: %s" % path)
		return {}

	return _normalize_scenario(parsed, path)


static func _normalize_scenario(raw: Dictionary, path: String) -> Dictionary:
	var labels: Dictionary = {}
	var raw_labels: Dictionary = Dictionary(raw.get("labels", {}))
	for label_name in raw_labels.keys():
		var commands: Array = []
		for command in Array(raw_labels[label_name]):
			if typeof(command) == TYPE_DICTIONARY:
				commands.append(_normalize_command(Dictionary(command)))
		labels[String(label_name)] = commands

	var start_label := String(raw.get("start", ""))
	if start_label.is_empty() and not labels.is_empty():
		start_label = String(labels.keys()[0])

	return {
		"id": String(raw.get("id", path.get_file().get_basename())),
		"title": String(raw.get("title", "")),
		"path": path,
		"start": start_label,
		"labels": labels,
	}


static func _normalize_command(command: Dictionary) -> Dictionary:
	var normalized := command.duplicate(true)
	var command_type := String(command.get("type", "")).strip_edges().to_lower()
	normalized["type"] = command_type

	match command_type:
		"say":
			normalized["speaker"] = String(command.get("speaker", ""))
			normalized["speaker_slot"] = String(command.get("speaker_slot", ""))
			normalized["text"] = String(command.get("text", ""))
		"choice":
			var choices: Array = []
			for choice in Array(command.get("choices", [])):
				if typeof(choice) != TYPE_DICTIONARY:
					continue
				choices.append({
					"text": String(choice.get("text", "Continue")),
					"target": String(choice.get("target", "")),
					"set": Dictionary(choice.get("set", {})).duplicate(true),
				})
			normalized["choices"] = choices
		"jump":
			normalized["target"] = String(command.get("target", ""))
		"set":
			normalized["variable"] = String(command.get("variable", ""))
			normalized["value"] = command.get("value")
			normalized["operation"] = String(command.get("operation", "assign"))
		"if":
			normalized["variable"] = String(command.get("variable", ""))
			normalized["equals"] = command.get("equals")
			normalized["not_equals"] = command.get("not_equals")
			normalized["truthy"] = bool(command.get("truthy", false))
			normalized["target"] = String(command.get("target", ""))
			normalized["else_target"] = String(command.get("else_target", ""))
		"bg":
			normalized["asset"] = String(command.get("asset", ""))
			normalized["transition"] = String(command.get("transition", "fade"))
			normalized["blocking"] = bool(command.get("blocking", true))
		"sprite":
			normalized["asset"] = String(command.get("asset", ""))
			normalized["slot"] = String(command.get("slot", "center"))
			normalized["transition"] = String(command.get("transition", "fade"))
			normalized["blocking"] = bool(command.get("blocking", true))
			normalized["action"] = String(command.get("action", "show"))
		"effect":
			normalized["name"] = String(command.get("name", ""))
			normalized["blocking"] = bool(command.get("blocking", true))
			normalized["duration"] = float(command.get("duration", 0.35))
		"music":
			normalized["asset"] = String(command.get("asset", ""))
			normalized["action"] = String(command.get("action", "play"))
		"note":
			normalized["text"] = String(command.get("text", ""))

	return normalized
