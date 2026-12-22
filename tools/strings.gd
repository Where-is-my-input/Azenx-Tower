extends SceneTree
## Writes translations/azenx.pot, the list of every text the player can read.
## tests/strings_test.gd fails when it is out of date. Run it with:
##   godot --headless --path . --script res://tools/strings.gd --log-file build/strings.log

const POT: String = "res://translations/azenx.pot"
const HEADER: String = """# Every text of Azenx Tower. Made by tools/strings.gd: don't edit it.
# To translate: copy it to <language>.po, fill in each msgstr, and add the file
# to Project Settings > Localization. The words of the options menu are in
# addons/wimi_settings.
msgid ""
msgstr ""
"Content-Type: text/plain; charset=UTF-8\\n"
"Content-Transfer-Encoding: 8bit\\n"
"""

## Text handed to tr(), text of a scene, and names shown through tr().
const IN_CODE: String = "\\btr\\(\"((?:[^\"\\\\]|\\\\.)*)\"\\)"
const IN_SCENES: String = "(?m)^(?:text|placeholder_text|tooltip_text) = \"((?:[^\"\\\\]|\\\\.)*)\""
const NAMES: String = "(?m)\\b(?:weaponName|enemyName|spellName)(?:: String)? = \"([^\"]*)\""


func _initialize() -> void:
	var file: FileAccess = FileAccess.open(POT, FileAccess.WRITE)
	file.store_string(pot())
	file.close()
	print("%d texts in %s" % [collect().size(), POT])
	quit()


static func collect(folder: String = "res://code") -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if !file.ends_with(".gd") && !file.ends_with(".tscn"): continue
		var text: String = FileAccess.get_file_as_string(folder.path_join(file)).replace("\r", "")
		var kinds: Array[String] = [NAMES, IN_CODE if file.ends_with(".gd") else IN_SCENES]
		for kind: String in kinds:
			for hit: RegExMatch in RegEx.create_from_string(kind).search_all(text):
				var line: String = hit.get_string(1).c_unescape()
				# Numbers and blanks are only there until the game fills them in.
				if RegEx.create_from_string("[A-Za-z]").search(line) != null && !found.has(line):
					found.append(line)
	for inner: String in DirAccess.get_directories_at(folder):
		for line: String in collect(folder.path_join(inner)):
			if !found.has(line): found.append(line)
	found.sort()
	return found


static func pot() -> String:
	var out: String = HEADER
	for line: String in collect():
		out += "\nmsgid \"%s\"\nmsgstr \"\"\n" % line.c_escape().replace("\\'", "'")
	return out
