extends SceneTree
## PART XVI A2/B diagnostic: why the 2D warm pass reports 0 drawings for a `two_d` arena.
## Prints the boot report, the warm flag and the model classes for each fighter.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	FighterRoster.USE_2D_FEEDBACK = true
	var setup = root.get_node_or_null("MatchSetup")
	setup.commit_match(&"feedback", &"lickshot")
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
	arena.fighter_2d = true
	var rounds := arena.get_node_or_null("RoundController")
	if rounds != null:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	for i in 8:
		await physics_frame
	var boot: Dictionary = arena.boot_report()
	print("BOOT %s" % JSON.stringify(boot))
	print("ROSTER_2D %s  arena.fighter_2d %s" % [
		str(FighterRoster.USE_2D_FEEDBACK), str(arena.get("fighter_2d"))])
	var a3d = arena.get("arena3d")
	if a3d == null:
		print("FAIL no arena3d")
		quit(1)
		return
	for key in a3d.models:
		var node = a3d.models[key]
		var drawings: Array = []
		var bb = node as FighterBillboard3D
		if bb != null:
			drawings = bb.drawings()
		print("MODEL %s %s drawings=%d" % [key, node.get_class() if node != null else "null", drawings.size()])
	quit(0)
