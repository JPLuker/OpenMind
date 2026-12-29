extends Round
## [Placeholder] Stands in for a Maps, Words or Lessons game until M2 builds the
## real one, so the workout can be played end to end. Five quick taps.

const QUESTIONS := 5

var asked := 0
var score := 0
var target := 0
var prompt: Label
var choices: VBoxContainer


func _start() -> void:
	var resume: Dictionary = context.get("resume", {})
	asked = int(resume.get("asked", 0))
	score = int(resume.get("score", 0))
	add_child(Kit.small("[Placeholder] The real game for this area comes in M2.", "Note"))
	prompt = Kit.label("", "Prompt")
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(prompt)
	choices = VBoxContainer.new()
	choices.name = "Choices"
	add_child(choices)
	_next()


func state() -> Dictionary:
	return {"asked": asked, "score": score}


func _next() -> void:
	if asked >= QUESTIONS:
		end(score, QUESTIONS)
		return
	var r := SeededRandom.new(int(context.get("seed", 1)) + asked * 7919)
	var options := r.shuffle([1, 2, 3, 4, 5, 6, 7, 8, 9]).slice(0, 4)
	target = options[r.below(4)]
	prompt.text = "Tap %d" % target
	for c in choices.get_children():
		c.queue_free()
	for n in options:
		choices.add_child(Kit.button(str(n), "Choice%d" % n, choose.bind(n)))


func choose(n: int) -> void:
	if done:
		return
	var right := n == target
	if right:
		score += 1
	asked += 1
	note_answer("q%d" % asked, right)
	_next()
