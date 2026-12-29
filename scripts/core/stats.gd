class_name Stats
extends RefCounted
## Numbers for the Progress screen, worked out from the saved results.


## Average share right per area over the last `days` days (workout rounds only).
static func area_trend(results: Array, area: String, today: int, days: int = 30) -> Dictionary:
	var total := 0.0
	var rounds := 0
	for r in results:
		if r.area != area or r.get("kind", "daily") == "practice" or int(r.max) <= 0:
			continue
		var d := int(r.day)
		if d <= today and d > today - days:
			total += float(r.score) / float(r.max)
			rounds += 1
	return {"percent": total / rounds if rounds > 0 else -1.0, "rounds": rounds}


## {year, month, first_day, length, first_weekday} for the month containing `day`.
static func month_of(day: int) -> Dictionary:
	var d := Time.get_datetime_dict_from_unix_time(day * Day.SECONDS_PER_DAY + Day.SECONDS_PER_DAY / 2)
	var first := Day.from_date(d.year, d.month, 1)
	var next_month := Day.from_date(d.year + (1 if d.month == 12 else 0), 1 if d.month == 12 else d.month + 1, 1)
	return {"year": d.year, "month": d.month, "first_day": first, "length": next_month - first, "first_weekday": Day.weekday(first)}


static func month_name(month: int) -> String:
	return ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][month - 1]
