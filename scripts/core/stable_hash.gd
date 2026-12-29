class_name StableHash
extends RefCounted
## FNV-1a, 32 bit. The same text gives the same number on every device and every
## Godot version, unlike String.hash(), so daily picks never drift between phones.


static func of(text: String) -> int:
	var h := 2166136261
	for b in text.to_utf8_buffer():
		h = h ^ b
		h = (h * 16777619) & 0xFFFFFFFF
	return h
