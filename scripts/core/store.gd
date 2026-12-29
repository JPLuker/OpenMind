class_name Store
extends RefCounted
## Everything the player has done, saved as one JSON file on the device.
## Writes go to a temporary file first and replace the save only when complete,
## so a crash mid-write never loses the last good save.

const FORMAT := 1

var path: String
var data: Dictionary = {}


func _init(save_path: String = "user://save.json") -> void:
	path = save_path
	data = blank()


static func blank() -> Dictionary:
	return {
		"format": FORMAT,
		"done": [],          # day numbers with a finished workout
		"repaired": [],      # missed days mended with a catch-up
		"results": [],       # {day, area, game, score, max}
		"bests": {},         # game -> best score
		"review": {},        # area -> ReviewEngine state
		"progress": {},      # {day, index, rounds: [results so far]} for resuming
		"settings": {"sound": true, "haptics": true, "streak": true, "text_scale": 1.0},
		"profile": Profile.blank(),  # first-launch answers (ROADMAP.md 1b)
	}


func load_or_blank() -> void:
	data = blank()
	if not FileAccess.file_exists(path):
		return
	var parsed = parse(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		data = parsed


func save() -> bool:
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("Couldn't write the save (%s)" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	var dir := DirAccess.open(path.get_base_dir())
	if dir == null:
		return false
	return dir.rename(tmp.get_file(), path.get_file()) == OK


func export_text() -> String:
	return JSON.stringify(data, "\t")


## Replaces the save with text from export_text(). Returns false and changes
## nothing if the text isn't a save.
func import_text(text: String) -> bool:
	var parsed = parse(text)
	if not parsed is Dictionary:
		return false
	data = parsed
	return save()


## A save from JSON text, with any missing fields filled in, or null.
static func parse(text: String):
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return null
	var raw: Dictionary = json.data
	if int(raw.get("format", -1)) != FORMAT:
		return null
	var out := blank()
	for key in out:
		if raw.has(key) and typeof(raw[key]) == typeof(out[key]):
			out[key] = raw[key]
	for key in blank().settings:
		if not out.settings.has(key):
			out.settings[key] = blank().settings[key]
	for key in Profile.blank():
		if not out.profile.has(key):
			out.profile[key] = Profile.blank()[key]
	out.profile.minutes = int(out.profile.minutes)
	out.profile.level = int(out.profile.level)
	# JSON numbers come back as floats; days are whole numbers.
	out.done = out.done.map(func(d): return int(d))
	out.repaired = out.repaired.map(func(d): return int(d))
	return out
