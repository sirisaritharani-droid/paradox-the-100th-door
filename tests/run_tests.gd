extends Node
## Test runner. One suite per area, so building one world never pays for the others.
##   godot --headless res://tests/run_tests.tscn                          everything, before a release
##   godot --headless res://tests/run_tests.tscn -- world=1               World 1 only
##   godot --headless res://tests/run_tests.tscn -- world=1 only=14       one door, from the flags that lead to it
##   godot --headless res://tests/run_tests.tscn -- world=2 [only=27]     World 2 only
##   godot --headless res://tests/run_tests.tscn -- world=3               World 3 only
##   godot --headless res://tests/run_tests.tscn -- world=4 [only=63]     World 4 only
##   godot --headless res://tests/run_tests.tscn -- world=5 [only=83]     World 5 only
##   godot --headless res://tests/run_tests.tscn -- shared                data lint, save format, menus and keys
##   godot --headless res://tests/run_tests.tscn -- help [only=23]        every door played by the next-step helper alone
##   godot --headless res://tests/run_tests.tscn -- bridge                the worlds meeting: replay, the end card, the Doors tabs
## `only=N` alone works too: 1 to 20 means World 1, 21 to 40 World 2, 41 to 60 World 3, 61 to 80 World 4, 81 to 100 World 5. Bare `only=99` is the replay test; Door 099 is `world=5 only=99`.

const SUITES := {
	"shared": "res://tests/suites/shared.gd",
	"world_01": "res://tests/suites/world_01.gd",
	"world_02": "res://tests/suites/world_02.gd",
	"world_03": "res://tests/suites/world_03.gd",
	"world_04": "res://tests/suites/world_04.gd",
	"world_05": "res://tests/suites/world_05.gd",
	"bridge": "res://tests/suites/bridge.gd",
	"help": "res://tests/suites/help.gd",
}
const ORDER := ["shared", "world_01", "world_02", "world_03", "world_04", "world_05", "bridge", "help"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.root = "user://tests/"      # never touch a real save or the real list of players
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	SaveManager.slot = 99
	DirAccess.remove_absolute(SaveManager.path())   # a killed run can leave slot 99 behind
	var only := 0
	var wanted: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = int(a.get_slice("=", 1))
		elif a.begins_with("world="):
			wanted.append("world_%02d" % int(a.get_slice("=", 1)))
		elif SUITES.has(a):
			wanted.append(a)
	if only == 99 and not "world_05" in wanted and not "help" in wanted:
		wanted = ["bridge"]
	elif only > 0 and wanted.is_empty():
		wanted = ["world_%02d" % (1 + (only - 1) / 20)]
	if wanted.is_empty():
		wanted = ORDER.duplicate()
	var passed := 0
	var failed := 0
	for name in ORDER:
		if not name in wanted:
			continue
		if not ResourceLoader.exists(SUITES[name]):
			printerr("no suite called %s" % name)
			failed += 1
			continue
		var suite: TestBase = load(SUITES[name]).new()
		add_child(suite)
		var t := Time.get_ticks_msec()
		await suite.run(only if only != 99 or name in ["world_05", "help"] else 0)      # 99 is also a door of World 5
		print("suite %-9s %5d passed, %d failed, %d s" % [name, suite._passed, suite._failed, (Time.get_ticks_msec() - t) / 1000])
		passed += suite._passed
		failed += suite._failed
		suite.free()
	DirAccess.remove_absolute(SaveManager.path())
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)
