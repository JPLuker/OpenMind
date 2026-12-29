@tool
extends SceneTree
## Points the CI editor at the runner's Android SDK and JDK. Never commit paths or keys.
##   ./godot --headless --editor --path . --script res://tools/configure_android_export.gd


func _initialize() -> void:
	_configure.call_deferred()


func _configure() -> void:
	var sdk := OS.get_environment("ANDROID_SDK_ROOT")
	var java := OS.get_environment("JAVA_HOME")
	if sdk.is_empty() or java.is_empty():
		push_error("Set ANDROID_SDK_ROOT and JAVA_HOME first.")
		quit(1)
		return
	var settings := EditorInterface.get_editor_settings()
	if settings == null:
		push_error("Run this with --editor.")
		quit(1)
		return
	settings.set_setting("export/android/android_sdk_path", sdk)
	settings.set_setting("export/android/java_sdk_path", java)
	print("Android SDK: ", sdk, "  JDK: ", java)
	await process_frame
	quit(0)
