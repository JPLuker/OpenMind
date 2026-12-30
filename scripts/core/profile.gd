class_name Profile
extends RefCounted
## What the player said they want from OpenMind at first launch (ROADMAP.md
## section 1b). Every answer changes something: round length, workout length,
## and where games start. Skipping leaves the defaults.

const MINUTES := [3, 5, 10]
const DEFAULT := {"set": false, "areas": [], "minutes": 5, "level": 1}


static func blank() -> Dictionary:
	return DEFAULT.duplicate(true)


## How many questions a round asks, as a multiple of the standard round.
## Areas the player picked get a full round; the rest get half (all four always
## appear). Practice is always a standard round.
static func scale(p: Dictionary, area: String, kind: String) -> float:
	if kind == "practice":
		return 1.0
	var s := {3: 0.6, 5: 1.0, 10: 2.0}.get(int(p.get("minutes", 5)), 1.0) as float
	var picked: Array = p.get("areas", [])
	if not picked.is_empty() and not picked.has(area):
		s *= 0.5
	return s


## Where games start. Joseph dropped the "How much do you know?" question
## (2026-12-30: "You don't need the level selector"), so every game starts at
## the same default and adapts from play. An old saved answer is ignored.
static func level(_p: Dictionary) -> int:
	return 1


## Areas in the order the Practice list shows them: picked ones first.
static func area_order(p: Dictionary, all_areas: Array) -> Array:
	var picked: Array = p.get("areas", [])
	var first := all_areas.filter(func(a): return picked.has(a))
	var rest := all_areas.filter(func(a): return not picked.has(a))
	return first + rest
