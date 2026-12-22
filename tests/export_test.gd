extends WimiTestCase
## What export_presets.cfg leaves out of the browser build.

var filters: PackedStringArray = []


func before_each() -> void:
	var presets: ConfigFile = ConfigFile.new()
	check_eq(presets.load("res://export_presets.cfg"), OK, "the preset opens")
	filters = str(presets.get_value("preset.0", "exclude_filter", "")).split(",", false)


func test_the_game_uses_nothing_that_is_left_out() -> void:
	var seen: Dictionary[String, bool] = {}
	var next: PackedStringArray = files_in("res://code")
	next.append("res://project.godot")
	next.append("res://default_bus_layout.tres")
	var named: RegEx = RegEx.create_from_string("\"\\*?(res://[^\"]+\\.[a-z]+)\"")
	while !next.is_empty():
		var path: String = next[-1]
		next.remove_at(next.size() - 1)
		if seen.has(path) || !FileAccess.file_exists(path): continue
		seen[path] = true
		check(!left_out(path), "%s is in the build" % path)
		if !(path.get_extension() in ["gd", "tscn", "tres", "godot"]): continue
		for found: RegExMatch in named.search_all(FileAccess.get_file_as_string(path)): next.append(found.get_string(1))
	check_gt(seen.size(), 80, "the whole game was looked at")


func test_tests_and_unused_voices_are_left_out() -> void:
	for path: String in ["res://tests/play.gd", "res://addons/wimi_test/wimi_test_case.gd", "res://addons/wimi_input/tests/x.gd",
			"res://docs/references/n25/menus.png", "res://assets/sfx/RPG Voice Starter Pack/Type 1/tornado.wav"]:
		check(left_out(path), path + " is left out")


func left_out(path: String) -> bool:
	for filter: String in filters:
		if path.trim_prefix("res://").matchn(filter.strip_edges()): return true
	return false


func files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray = []
	for called: String in DirAccess.get_files_at(folder): files.append(folder.path_join(called))
	for called: String in DirAccess.get_directories_at(folder): files.append_array(files_in(folder.path_join(called)))
	return files
