extends SceneTree
## Tiny test base: check(), finish(). Exit code 1 on any failure.

var failures := 0
var checks := 0


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + message)


func finish(test_name: String) -> void:
	print("%s: %d checks, %d failed" % [test_name, checks, failures])
	quit(1 if failures > 0 else 0)
