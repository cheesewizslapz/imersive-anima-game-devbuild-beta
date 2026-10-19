extends Node
## Re-imports the project's changed assets (build lead, Oct 15, 2026): runs this Godot in headless editor mode with
## --import on the project, waits for it to finish, writes the log to the backup folder and quits. Used after a
## model file is replaced from outside the editor (the game itself never imports).
func _ready() -> void:
	var out: Array = []
	var proj := ProjectSettings.globalize_path("res://")
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--import", "--path", proj], out, true)
	var f := FileAccess.open("C:/LocalStudio/GameEngine/_checkpoints_v41/reimport_log.txt", FileAccess.WRITE)
	f.store_string("exit %d\n%s" % [code, "\n".join(out)])
	f.close()
	print("REIMPORT DONE ", code)
	get_tree().quit()
