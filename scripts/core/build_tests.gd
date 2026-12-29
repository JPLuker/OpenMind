class_name BuildTests
extends RefCounted
## The current build's hands-on checks (data/test_list.json), at most 15
## (SOP.md 7.6), and the link that opens a prefilled GitHub issue.

const PATH := "res://data/test_list.json"
const LIMIT := 15


static func load_list() -> Dictionary:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed if parsed is Dictionary else {}


static func issue_url(base: String, version: String, platform: String) -> String:
	var title := "[v%s %s] " % [version, platform]
	return "%s?title=%s" % [base, title.uri_encode()]
