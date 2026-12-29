class_name SeededRandom
extends RefCounted
## Mulberry32. Small, fast and identical everywhere, so a seed always gives the
## same sequence. Use it for anything that must match across devices.

var _state: int


func _init(seed_value: int) -> void:
	_state = seed_value & 0xFFFFFFFF


## A whole number from 0 to 2^32 - 1.
func next_u32() -> int:
	_state = (_state + 0x6D2B79F5) & 0xFFFFFFFF
	var t := _state
	t = _imul(t ^ (t >> 15), t | 1)
	t ^= (t + _imul(t ^ (t >> 7), t | 61)) & 0xFFFFFFFF
	return (t ^ (t >> 14)) & 0xFFFFFFFF


## 0 to n - 1.
func below(n: int) -> int:
	if n <= 1:
		return 0
	return next_u32() % n


func shuffle(items: Array) -> Array:
	var out := items.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := below(i + 1)
		var keep = out[i]
		out[i] = out[j]
		out[j] = keep
	return out


func pick(items: Array):
	return items[below(items.size())] if not items.is_empty() else null


static func _imul(a: int, b: int) -> int:
	return (a * b) & 0xFFFFFFFF
