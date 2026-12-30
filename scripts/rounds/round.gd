class_name Round
extends VBoxContainer
## One game, played once. The workout, Practice and the catch-up all host rounds
## the same way: begin(context), then wait for finished.
##
## context: {day, seed, difficulty, resume (from state()), instant (tests: no waits)}
## finished result: {score, max, answers: [{id, correct, sure}]}

signal answered(id: String, correct: bool, sure: bool)
signal progressed(state: Dictionary)
signal finished(result: Dictionary)

var game := ""
var context: Dictionary = {}
var answers: Array = []
var done := false


func begin(ctx: Dictionary) -> void:
	context = ctx
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_start()


## Override: build the round and start it, honoring context.resume if present.
func _start() -> void:
	pass


## Override: everything needed to pick up mid-round after the app closes.
func state() -> Dictionary:
	return {}


func rng() -> SeededRandom:
	return SeededRandom.new(int(context.get("seed", 1)))


func note_answer(id: String, correct: bool, sure: bool = false) -> void:
	answers.append({"id": id, "correct": correct, "sure": sure})
	answered.emit(id, correct, sure)
	progressed.emit(state())


func end(score: int, max_score: int) -> void:
	if done:
		return
	done = true
	finished.emit({"score": score, "max": max_score, "answers": answers})


## Override: how far through the round (0 to 1), for the top bar.
func fraction() -> float:
	return 0.0


## A short pause that tests can skip.
func pause(seconds: float) -> void:
	if context.get("instant", false) or not is_inside_tree():
		return
	await get_tree().create_timer(seconds).timeout
