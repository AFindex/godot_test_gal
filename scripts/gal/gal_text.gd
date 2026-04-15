extends RefCounted

const APP_TITLE := "星穹回响"
const APP_SUBTITLE := "一个用于演示中文视觉小说界面的 Godot GAL 原型。"

const START_NEW_GAME := "开始新章节"
const START_CONTINUE := "继续上次阅读"
const START_ARCHIVE := "打开存档页"
const START_SETTINGS := "阅读设置"

const SAVE_LOAD_TITLE := "存档 / 读档"
const SAVE_MODE_SAVE := "存档模式"
const SAVE_MODE_LOAD := "读档模式"
const SAVE_LOAD_BACK_TO_STORY := "返回剧情"
const SAVE_LOAD_BACK_TO_TITLE := "返回首页"
const SAVE_LOAD_RETURN_TITLE := "返回主界面"
const SAVE_LOAD_TO_SETTINGS := "前往设置"
const SAVE_LOAD_EMPTY_HINT := "当前没有可读取的存档。"

const SETTINGS_TITLE := "阅读设置"
const SETTINGS_DESCRIPTION := "这些设置会单独保存在本地，不会跟随单个存档覆盖。"
const SETTINGS_SPEED_LABEL := "文字速度"
const SETTINGS_SPEED_SLOW := "慢速"
const SETTINGS_SPEED_NORMAL := "标准"
const SETTINGS_SPEED_FAST := "快速"
const SETTINGS_AUTO_LABEL := "默认开启自动播放"
const SETTINGS_SKIP_LABEL := "默认开启跳过"
const SETTINGS_BACK_TO_STORY := "回到剧情"
const SETTINGS_BACK_TO_TITLE := "回到首页"

const STORY_MENU_LABEL := "存读"
const HUD_BACKLOG := "回顾"
const DEFAULT_SPEAKER := "旁白"
const DIALOG_CONTINUE := "继续"
const DIALOG_HISTORY := "历史"
const DIALOG_SAVE := "存档"
const DIALOG_LOAD := "读档"
const DIALOG_QUICK_SAVE := "快存"
const DIALOG_QUICK_LOAD := "快读"
const DIALOG_MENU := "菜单"


static func speaker_name(name: String) -> String:
	return name if not name.is_empty() else DEFAULT_SPEAKER


static func auto_button(enabled: bool) -> String:
	return "自动：%s" % ("开" if enabled else "关")


static func skip_button(enabled: bool) -> String:
	return "跳过：%s" % ("开" if enabled else "关")


static func help_text() -> String:
	return "快捷键：Enter / Space 继续，Tab 历史，Esc 菜单，A 自动，S 跳过。"


static func notification_ready() -> String:
	return "中文演示框架已准备完成。"


static func save_success(slot: int) -> String:
	return "已保存到档位 %d。" % slot


static func load_success(slot: int) -> String:
	return "已读取档位 %d。" % slot


static func quick_save_success() -> String:
	return "已完成快速保存。"


static func quick_load_success() -> String:
	return "已读取快速存档。"


static func quick_load_missing() -> String:
	return "当前还没有快速存档。"


static func slot_empty(slot: int) -> String:
	return "档位 %d  暂无存档" % slot


static func auto_status(enabled: bool) -> String:
	return "自动播放已%s。" % ("开启" if enabled else "关闭")


static func skip_status(enabled: bool) -> String:
	return "跳过模式已%s。" % ("开启" if enabled else "关闭")


static func text_speed_status(value: float) -> String:
	var label := "标准"
	if value >= 0.04:
		label = "慢速"
	elif value <= 0.012:
		label = "快速"
	return "文字速度已调整为%s。" % label


static func story_finished() -> String:
	return "序章演示到此结束。你可以打开存档页，或者从首页重新开始。"


static func continue_unavailable() -> String:
	return "还没有可继续的进度，先开始新章节吧。"


static func continue_live_hint() -> String:
	return "当前阅读进度仍保留在内存中，可以直接继续。"


static func save_load_hint(context: String) -> String:
	if context == "story":
		return "剧情会保留在当前状态，除非你明确读取其他存档。"
	return "先从已有存档进入剧情，或返回首页开始新章节。"


static func settings_hint(context: String) -> String:
	if context == "story":
		return "设置会立刻作用于当前阅读流程。"
	return "设置会在你进入剧情后自动生效。"


static func slot_mode_title(mode: String) -> String:
	return "档位列表（%s）" % ("存档" if mode == "save" else "读档")


static func slot_label(slot: int, speaker: String, preview_text: String, saved_at_unix: int = 0) -> String:
	var timestamp := ""
	if saved_at_unix > 0:
		timestamp = "  [%s]" % _format_saved_at(saved_at_unix)

	var prefix := "档位 %d" % slot
	var preview := preview_text.strip_edges()
	if preview.length() > 26:
		preview = "%s..." % preview.substr(0, 26)
	var speaker_prefix := "%s：" % speaker_name(speaker) if not speaker.strip_edges().is_empty() else ""
	return "%s%s  %s%s" % [prefix, timestamp, speaker_prefix, preview]


static func speed_button_label(speed: float) -> String:
	if speed >= 0.04:
		return SETTINGS_SPEED_SLOW
	if speed <= 0.012:
		return SETTINGS_SPEED_FAST
	return SETTINGS_SPEED_NORMAL


static func _format_saved_at(saved_at_unix: int) -> String:
	var parts := Time.get_datetime_dict_from_unix_time(saved_at_unix)
	return "%02d-%02d %02d:%02d" % [
		int(parts.get("month", 0)),
		int(parts.get("day", 0)),
		int(parts.get("hour", 0)),
		int(parts.get("minute", 0)),
	]
