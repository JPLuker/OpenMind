class_name Day
extends RefCounted
## A day is a whole number counted from 1970-01-01 in the player's own calendar.
## Everything that cares about "today" uses these numbers, so time zones and
## clock changes only matter at the one place a date is read from the system.

const SECONDS_PER_DAY := 86400


static func from_date(year: int, month: int, day: int) -> int:
	var unix := Time.get_unix_time_from_datetime_dict({
		"year": year, "month": month, "day": day, "hour": 12, "minute": 0, "second": 0,
	})
	return floori(unix / float(SECONDS_PER_DAY))


## The day a local date and time falls on. Only the date counts, so 23:59
## and 00:00 a minute later are different days.
static func from_datetime(local: Dictionary) -> int:
	return from_date(int(local.year), int(local.month), int(local.day))


## Today's date where the player is, from the device clock.
static func today_local() -> int:
	return from_datetime(Time.get_datetime_dict_from_system(false))


static func to_iso(day: int) -> String:
	var d := Time.get_datetime_dict_from_unix_time(day * SECONDS_PER_DAY + SECONDS_PER_DAY / 2)
	return "%04d-%02d-%02d" % [d.year, d.month, d.day]


static func from_iso(text: String) -> int:
	var parts := text.split("-")
	if parts.size() != 3 or not parts[0].is_valid_int() or not parts[1].is_valid_int() or not parts[2].is_valid_int():
		return -1
	return from_date(int(parts[0]), int(parts[1]), int(parts[2]))


## 0 is Sunday.
static func weekday(day: int) -> int:
	return posmod(day + 4, 7)
