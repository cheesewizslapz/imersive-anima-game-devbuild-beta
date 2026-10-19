extends Node
## Starts tests/audit_run.bat for the tests named in tests/audit_queue.txt (one file name per line), one after the other,
## from inside a normal (non-headless) run so a person without a shell can run the headless tests. Skills audit, Oct 13.
func _ready() -> void:
	var q := FileAccess.get_file_as_string("res://tests/audit_queue.txt").split("\n", false)
	var bat := ProjectSettings.globalize_path("res://tests/audit_run.bat")
	for name_v: String in q:
		var n := name_v.strip_edges()
		if n == "":
			continue
		var out: Array = []
		if n.begins_with("KILL:"):
			# stop a stuck headless test: any godot whose command line holds the text after KILL:
			OS.execute("powershell", ["-NoProfile", "-Command", "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*%s*' -and $_.ProcessId -ne $PID } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" % n.substr(5)], out, true)
			print("AUDIT killed ", n.substr(5))
			continue
		var code := OS.execute("cmd", ["/c", bat, OS.get_executable_path(), n], out, true)
		print("AUDIT ran ", n, " exit ", code)
	print("AUDIT ALL DONE")
	get_tree().quit()
